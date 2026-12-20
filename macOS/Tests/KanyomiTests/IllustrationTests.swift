import Testing
import AppKit
import WebKit
@testable import Kanyomi

@MainActor
struct IllustrationTests {
    @Test func mobileReaderRunsInItsOwnContentWorld() async throws {
        let config = WKWebViewConfiguration()
        config.defaultWebpagePreferences.allowsContentJavaScript = false
        let controller = config.userContentController
        let world = WKContentWorld.world(name: "MobileReaderTest")
        let handler = IllustrationMessageHandler()
        controller.add(handler, contentWorld: world, name: "reader")
        let scriptURL = try #require(Bundle.module.url(forResource: "reader", withExtension: "js", subdirectory: "Resources"))
        let script = try String(contentsOf: scriptURL, encoding: .utf8)
        controller.addUserScript(WKUserScript(source: script, injectionTime: .atDocumentEnd, forMainFrameOnly: true, in: world))
        let web = WKWebView(frame: NSRect(x: 0, y: 0, width: 390, height: 680), configuration: config)
        defer { controller.removeScriptMessageHandler(forName: "reader", contentWorld: world); web.stopLoading() }
        let text = (0..<70).map { "<p>\($0) 日本語の読書を楽しみましょう。</p>" }.joined()
        let html = ReaderHTML.prepare("<html><head></head><body>\(text)</body></html>", mobileViewport: true)
        web.loadHTMLString(html, baseURL: nil)
        for _ in 0..<100 {
            if handler.ready { break }
            try await Task.sleep(for: .milliseconds(25))
        }
        try #require(handler.ready)
        for vertical in [false, true] {
            handler.offset = nil
            let metrics = try await web.callAsyncJavaScript("""
            window.sr.configure({vertical, padding:22, tapLookup:false, font:'serif',
              fontSize:22,lineHeight:1.9,background:'#252525',foreground:'#fff',showRuby:true});
            window.sr.restore(600,null);
            return [getComputedStyle(document.body).paddingLeft, getComputedStyle(document.body).writingMode,
              document.querySelector('meta[name="viewport"]').content];
            """, arguments: ["vertical": vertical], in: nil, contentWorld: world) as? [String]
            #expect(metrics == ["22px", vertical ? "vertical-rl" : "horizontal-tb", "width=device-width, initial-scale=1"])
            for _ in 0..<100 {
                if handler.offset != nil { break }
                try await Task.sleep(for: .milliseconds(25))
            }
            let offset = try #require(handler.offset)
            #expect((550...660).contains(offset))
        }
    }

    @Test func imageOnlyXHTMLRendersInBothWritingModes() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("KanyomiIllustration-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let picture = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"600\"><rect width=\"400\" height=\"600\" fill=\"red\"/></svg>"
        try picture.write(to: root.appendingPathComponent("picture.svg"), atomically: true, encoding: .utf8)
        let document = ReaderHTML.prepare("""
        <html><head><script src="kobo.js"/><style>body{width:1443px;height:2048px}.main{width:100%;height:100%}</style></head>
        <body><div class="main"><svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="100%" height="100%" viewBox="0 0 400 600"><image width="400" height="600" xlink:href="picture.svg"/></svg></div></body></html>
        """)
        let page = root.appendingPathComponent("page.html")
        try document.write(to: page, atomically: true, encoding: .utf8)
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        let handler = IllustrationMessageHandler()
        config.userContentController.add(handler, name: "reader")
        let script = try String(contentsOf: Bundle.module.url(forResource: "reader", withExtension: "js", subdirectory: "Resources")!)
        config.userContentController.addUserScript(WKUserScript(source: script, injectionTime: .atDocumentEnd, forMainFrameOnly: true))
        let web = WKWebView(frame: NSRect(x: 0, y: 0, width: 800, height: 650), configuration: config)
        defer { config.userContentController.removeScriptMessageHandler(forName: "reader"); web.stopLoading() }
        web.loadFileURL(page, allowingReadAccessTo: root)
        for _ in 0..<100 {
            if handler.ready { break }
            try await Task.sleep(for: .milliseconds(50))
        }
        #expect(handler.ready)
        guard handler.ready else { return }
        for vertical in [true, false] {
            _ = try await web.evaluateJavaScript("window.sr.configure({vertical:\(vertical),font:'serif',fontSize:22,lineHeight:1.8,background:'#fff',foreground:'#000',showRuby:true,customCSS:''});window.sr.restore(0,null)")
            try await Task.sleep(for: .milliseconds(400))
            let values = try await web.evaluateJavaScript("""
            (()=>{const s=document.querySelector('svg'),r=s.getBoundingClientRect();return [document.body.classList.contains('sr-illustration'),getComputedStyle(document.body).writingMode,r.width,r.height,r.left,r.top,document.querySelector('image').href.baseVal]})()
            """) as! [Any]
            #expect(values[0] as? Bool == true)
            #expect(values[1] as? String == "horizontal-tb")
            #expect((values[2] as! Double) > 300 && (values[2] as! Double) <= 800)
            #expect((values[3] as! Double) > 300 && (values[3] as! Double) <= 650)
            #expect((values[4] as! Double) >= 0 && (values[5] as! Double) >= 0)
            #expect(values[6] as? String == "picture.svg")
            let imageLoaded = try await web.callAsyncJavaScript("""
            return await new Promise(resolve=>{const i=new Image();i.onload=()=>resolve(i.naturalWidth>0);i.onerror=()=>resolve(false);i.src=document.querySelector('image').href.baseVal;});
            """, arguments: [:], in: nil, contentWorld: .page) as? Bool
            #expect(imageLoaded == true)
        }
    }
}
@MainActor private final class IllustrationMessageHandler: NSObject, WKScriptMessageHandler {
    var ready = false
    var offset: Int?
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let data = message.body as? [String: Any] else { return }
        if data["type"] as? String == "ready" { ready = true }
        if data["type"] as? String == "position" { offset = data["offset"] as? Int }
    }
}
