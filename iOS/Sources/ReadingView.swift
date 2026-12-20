import SwiftUI

struct ReadingView: View {
    @EnvironmentObject private var library: LibraryStore
    @AppStorage("verticalReading") private var vertical = false
    @AppStorage("readerFontSize") private var fontSize = 22.0
    @State private var contents = false
    @State private var destination = Destination()

    let bookID: UUID

    private var book: Book? { library.books.first { $0.id == bookID } }

    private struct Destination {
        var revision = UUID()
        var fragment: String?
    }

    var body: some View {
        if let book, book.chapters.indices.contains(book.chapter) {
            let chapter = book.chapters[book.chapter]
            let revision = destination.revision
            MobileChapterView(
                path: chapter.path,
                root: library.content(for: book),
                offset: book.offset,
                fragment: destination.fragment,
                vertical: vertical,
                fontSize: fontSize,
                onPosition: { offset in
                    guard destination.revision == revision else { return }
                    library.position(book.id, chapter: book.chapter, offset: offset)
                },
                onLink: navigate,
                onError: { library.error = $0 }
            )
            .id(revision)
            .navigationTitle(chapter.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button { contents = true } label: { Label("目录", systemImage: "list.bullet") }
                    Menu {
                        Toggle("竖排", isOn: $vertical)
                        Button("增大字号") { fontSize += 2 }.disabled(fontSize >= 34)
                        Button("减小字号") { fontSize -= 2 }.disabled(fontSize <= 14)
                    } label: { Label("阅读排版", systemImage: "textformat.size") }
                }
                ToolbarItemGroup(placement: .bottomBar) {
                    Button { open(book.chapter - 1) } label: { Label("上一章", systemImage: "chevron.left") }
                        .disabled(book.chapter == 0)
                    Spacer()
                    Text("\(book.chapter + 1) / \(book.chapters.count)")
                        .font(.footnote).monospacedDigit().foregroundStyle(.secondary)
                    Spacer()
                    Button { open(book.chapter + 1) } label: { Label("下一章", systemImage: "chevron.right") }
                        .disabled(book.chapter + 1 == book.chapters.count)
                }
            }
            .toolbar(.visible, for: .bottomBar)
            .sheet(isPresented: $contents) { tableOfContents(book) }
        }
    }

    private func tableOfContents(_ book: Book) -> some View {
        NavigationStack {
            List {
                if book.contents.isEmpty {
                    ForEach(Array(book.chapters.enumerated()), id: \.offset) { index, chapter in
                        Button(chapter.title) { open(index); contents = false }
                    }
                } else {
                    ForEach(Array(book.contents.enumerated()), id: \.offset) { _, entry in
                        Button(entry.title) {
                            let parts = entry.path.split(separator: "#", maxSplits: 1)
                            if let path = parts.first,
                               let index = book.chapters.firstIndex(where: { $0.path == String(path) }) {
                                open(index, fragment: parts.dropFirst().first.flatMap { $0.removingPercentEncoding })
                            }
                            contents = false
                        }
                        .padding(.leading, CGFloat(min(entry.depth, 5)) * 12)
                    }
                }
            }
            .navigationTitle("目录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("完成") { contents = false } }
        }
    }

    private func navigate(_ url: URL) {
        guard url.isFileURL, let book else { return }
        let root = library.content(for: book)
        let file = url.standardizedFileURL
        guard let index = book.chapters.firstIndex(where: { root.appending(path: $0.path).standardizedFileURL.path == file.path }) else { return }
        open(index, fragment: url.fragment?.removingPercentEncoding)
    }

    private func open(_ index: Int, fragment: String? = nil) {
        guard let book, book.chapters.indices.contains(index) else { return }
        destination = Destination(fragment: fragment)
        library.position(book.id, chapter: index, offset: 0)
    }
}
