import SwiftUI
import UIKit
import WebKit

struct MobileChapterView: UIViewRepresentable {
    let path: String
    let root: URL
    let offset: Int
    let fragment: String?
    let vertical: Bool
    let fontSize: Double
    let onPosition: (Int) -> Void
    let onLink: (URL) -> Void
    let onError: (String) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        config.defaultWebpagePreferences.allowsContentJavaScript = false
        let controller = config.userContentController
        controller.add(context.coordinator, contentWorld: Coordinator.world, name: "reader")
        let web = WKWebView(frame: .zero, configuration: config)
        web.navigationDelegate = context.coordinator
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.underPageBackgroundColor = UIColor(white: 0.145, alpha: 1)
        context.coordinator.web = web

        do {
            guard let source = Bundle.main.url(forResource: "reader", withExtension: "js") else {
                throw ReaderError.message("找不到阅读组件。")
            }
            let script = try String(contentsOf: source, encoding: .utf8)
            controller.addUserScript(WKUserScript(source: script, injectionTime: .atDocumentEnd, forMainFrameOnly: true, in: Coordinator.world))
            let chapter = root.appending(path: path)
            let html = ReaderHTML.prepare(try String(contentsOf: chapter, encoding: .utf8), mobileViewport: true)
            let rendered = chapter.deletingLastPathComponent().appending(path: ".kanyomi-\(UUID()).html")
            try html.write(to: rendered, atomically: true, encoding: .utf8)
            context.coordinator.rendered = rendered
            web.loadFileURL(rendered, allowingReadAccessTo: root)
        } catch {
            let message = error.localizedDescription
            DispatchQueue.main.async { onError(message) }
        }
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {
        context.coordinator.view = self
        context.coordinator.configure()
    }

    static func dismantleUIView(_ web: WKWebView, coordinator: Coordinator) {
        coordinator.ready = false
        web.stopLoading()
        web.configuration.userContentController.removeScriptMessageHandler(forName: "reader", contentWorld: Coordinator.world)
        if let rendered = coordinator.rendered { try? FileManager.default.removeItem(at: rendered) }
    }

    @MainActor
    final class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate {
        static let world = WKContentWorld.world(name: "KanyomiReader")

        var view: MobileChapterView
        weak var web: WKWebView?
        var rendered: URL?
        var ready = false
        private var appearance = ""

        init(_ view: MobileChapterView) { self.view = view }

        func configure() {
            let key = "\(view.vertical):\(view.fontSize)"
            guard ready, key != appearance else { return }
            let fragment = appearance.isEmpty ? view.fragment : nil
            appearance = key
            let options: [String: Any] = [
                "vertical": view.vertical, "font": "Hiragino Mincho ProN", "fontSize": view.fontSize,
                "lineHeight": 1.9, "background": "#252525", "foreground": "#e8e5e2", "showRuby": true,
                "padding": 22, "tapLookup": false
            ]
            let anchor: Any = fragment.map { $0 as Any } ?? NSNull()
            web?.evaluateJavaScript(
                "window.sr.configure(\(jsonString(options))); window.sr.restore(\(view.offset), \(jsonString([anchor]))[0]);",
                in: nil, in: Self.world, completionHandler: nil
            )
        }

        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let data = message.body as? [String: Any], let type = data["type"] as? String else { return }
            switch type {
            case "ready": ready = true; configure()
            case "position": if ready, let offset = data["offset"] as? Int { view.onPosition(offset) }
            case "link":
                guard let href = data["href"] as? String, let url = URL(string: href), url.isFileURL else { return }
                if url.path == rendered?.path, let fragment = url.fragment {
                    web?.evaluateJavaScript("window.sr.restore(0, \(jsonString([fragment.removingPercentEncoding ?? fragment]))[0]);", in: nil, in: Self.world, completionHandler: nil)
                } else {
                    view.onLink(url)
                }
            default: break
            }
        }

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            let isChapter = action.targetFrame?.isMainFrame == true && action.request.url == rendered
            decisionHandler(isChapter ? .allow : .cancel)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            view.onError(error.localizedDescription)
        }
    }
}
