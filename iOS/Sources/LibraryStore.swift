import Foundation
import SwiftUI

@MainActor
final class LibraryStore: ObservableObject {
    @Published private(set) var books: [Book] = []
    @Published private(set) var importing = false
    @Published var error: String?

    let root: URL
    private var loaded = false

    init() {
        root = URL.applicationSupportDirectory.appending(path: "Kanyomi", directoryHint: .isDirectory)
        do {
            try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
            if FileManager.default.fileExists(atPath: index.path) {
                books = try JSONDecoder().decode([Book].self, from: Data(contentsOf: index)).map { book in
                    var restored = book
                    let saved = UserDefaults.standard.array(forKey: progressKey(book.id)) as? [Int]
                    if let saved, saved.count == 2, book.chapters.indices.contains(saved[0]) {
                        restored.chapter = saved[0]
                        restored.offset = max(0, min(saved[1], book.chapters[saved[0]].count))
                    }
                    return restored
                }
            }
            loaded = true
        } catch {
            self.error = "无法读取书库。\(error.localizedDescription)"
        }
    }

    private var index: URL { root.appending(path: "library.json") }

    func content(for book: Book) -> URL {
        root.appending(path: "Books/\(book.id)/Content", directoryHint: .isDirectory)
    }

    func importBooks(_ urls: [URL]) async -> [UUID] {
        guard loaded, !importing else { return [] }
        importing = true
        defer { importing = false }
        var imported: [UUID] = []
        var failures: [String] = []
        let root = self.root
        for url in urls {
            do {
                let book = try await Task.detached(priority: .userInitiated) {
                    let access = url.startAccessingSecurityScopedResource()
                    defer { if access { url.stopAccessingSecurityScopedResource() } }
                    return try EPUBImporter.load(url, root: root)
                }.value
                do {
                    try persist(books + [book])
                    imported.append(book.id)
                } catch {
                    try? FileManager.default.removeItem(at: content(for: book).deletingLastPathComponent())
                    throw error
                }
            } catch {
                failures.append("\(url.lastPathComponent) · \(error.localizedDescription)")
            }
        }
        if !failures.isEmpty { error = failures.joined(separator: "\n") }
        return imported
    }

    func position(_ id: UUID, chapter: Int, offset: Int) {
        guard let i = books.firstIndex(where: { $0.id == id }),
              books[i].chapters.indices.contains(chapter),
              books[i].chapter != chapter || books[i].offset != offset else { return }
        let position = max(0, min(offset, books[i].chapters[chapter].count))
        UserDefaults.standard.set([chapter, position], forKey: progressKey(id))
        var book = books[i]
        book.chapter = chapter
        book.offset = position
        books[i] = book
    }

    func remove(_ book: Book) {
        do {
            try persist(books.filter { $0.id != book.id })
            UserDefaults.standard.removeObject(forKey: progressKey(book.id))
            try FileManager.default.removeItem(at: content(for: book).deletingLastPathComponent())
        } catch { self.error = error.localizedDescription }
    }

    private func progressKey(_ id: UUID) -> String { "reader.progress.\(id)" }

    private func persist(_ updated: [Book]) throws {
        try JSONEncoder().encode(updated).write(to: index, options: .atomic)
        books = updated
    }
}
