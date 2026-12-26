import SwiftUI
import UIKit
import UniformTypeIdentifiers

@main
struct KanyomiApp: App {
    @StateObject private var library = LibraryStore()
    private let accent = BookDesign.vermilion

    var body: some Scene {
        WindowGroup {
            LibraryView()
                .environmentObject(library)
                .preferredColorScheme(.dark)
                .tint(accent)
        }
    }
}

struct LibraryView: View {
    @EnvironmentObject private var library: LibraryStore
    @State private var importing = false
    @State private var path: [UUID] = []
    @State private var pendingRemoval: Book?

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if library.books.isEmpty {
                    ContentUnavailableView {
                        RiverHills().frame(width: 176)
                        Text("书架").font(.system(.title2, design: .serif))
                    } description: {
                        Text("从「文件」导入 EPUB，在手机上离线阅读。")
                    } actions: {
                        Button("导入 EPUB") { importing = true }
                            .buttonStyle(.borderedProminent)
                        Button("打开示例") { openSample() }
                    }
                } else {
                    List(library.books) { book in
                        NavigationLink(value: book.id) {
                            HStack(spacing: 14) {
                                cover(book)
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(book.title).font(.system(.headline, design: .serif)).foregroundStyle(BookDesign.paper)
                                    Text(book.author).font(.subheadline).foregroundStyle(.secondary)
                                    Text(book.progress, format: .percent.precision(.fractionLength(0)))
                                        .font(.caption).monospacedDigit().foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 9)
                        }
                        .listRowBackground(Color.clear)
                        .swipeActions {
                            Button("移除", role: .destructive) { pendingRemoval = book }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(BookDesign.ink.ignoresSafeArea())
            .disabled(library.importing)
            .overlay { if library.importing { ProgressView("正在导入…").padding().background(.regularMaterial, in: .rect(cornerRadius: 12)) } }
            .navigationTitle("书架")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        Text("簡").font(.system(.body, design: .serif)).padding(3)
                            .background(BookDesign.seal, in: .rect(cornerRadius: 3)).accessibilityHidden(true)
                        Text("Kanyomi").font(.system(.headline, design: .serif))
                    }.foregroundStyle(BookDesign.paper)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { importing = true } label: { Label("导入 EPUB", systemImage: "plus") }
                        .disabled(library.importing)
                }
            }
            .navigationDestination(for: UUID.self) { id in
                ReadingView(bookID: id)
            }
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.epub], allowsMultipleSelection: true) { result in
            switch result {
            case .success(let urls): importBooks(urls)
            case .failure(let error): library.error = error.localizedDescription
            }
        }
        .alert("无法完成操作", isPresented: Binding(get: { library.error != nil }, set: { if !$0 { library.error = nil } })) {
            Button("好") { library.error = nil }
        } message: { Text(library.error ?? "") }
        .confirmationDialog("从书架移除这本书？", isPresented: Binding(get: { pendingRemoval != nil }, set: { if !$0 { pendingRemoval = nil } }), presenting: pendingRemoval) { book in
            Button("移除本地副本", role: .destructive) { library.remove(book) }
        }
    }

    @ViewBuilder private func cover(_ book: Book) -> some View {
        Group {
            if let path = book.cover, let image = UIImage(contentsOfFile: library.content(for: book).appending(path: path).path) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ClothCover(title: book.title, miniature: true)
            }
        }
        .frame(width: 56, height: 80)
        .clipShape(.rect(cornerRadius: 2))
        .accessibilityHidden(true)
    }

    private func importBooks(_ urls: [URL]) {
        Task {
            let imported = await library.importBooks(urls)
            if imported.count == 1 { path.append(imported[0]) }
        }
    }

    private func openSample() {
        if let sample = Bundle.main.url(forResource: "Sample", withExtension: "epub") { importBooks([sample]) }
    }
}
