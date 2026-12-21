import SwiftUI
import WebKit

@main
struct QuietFrameApp: App {
    var body: some Scene {
        WindowGroup { Dashboard() }
    }
}

@MainActor
final class Session: NSObject, ObservableObject, WKNavigationDelegate {
    @Published var notice: String?
    @Published var loading = false
    let web: WKWebView
    private let ready: Bool

    override init() {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        if let file = Bundle.main.url(forResource: "Filter", withExtension: "js"),
           let script = try? String(contentsOf: file, encoding: .utf8) {
            config.userContentController.addUserScript(WKUserScript(
                source: script, injectionTime: .atDocumentStart, forMainFrameOnly: true))
            ready = true
        } else {
            ready = false
        }
        web = WKWebView(frame: .zero, configuration: config)
        super.init()
        web.navigationDelegate = self
        web.allowsBackForwardNavigationGestures = true
        open("/")
    }

    func open(_ path: String) {
        guard ready else { notice = "Filter missing. Please rebuild QuietFrame."; return }
        if let url = URL(string: "https://www.instagram.com" + path) {
            web.load(URLRequest(url: url))
        }
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if action.targetFrame?.isMainFrame == false {
            decisionHandler(.allow)
            return
        }
        guard let url = action.request.url, url.scheme == "https",
              let host = url.host?.lowercased(),
              ["instagram.com", "www.instagram.com", "m.instagram.com"].contains(host) else {
            decisionHandler(.cancel)
            if action.navigationType == .linkActivated {
                notice = "QuietFrame only opens Instagram pages. External links and some sign-in options are unavailable."
            }
            return
        }
        let parts = url.path.lowercased().split(separator: "/").map { String($0) }
        let first = parts.first ?? ""
        let tab = parts.count == 2 && parts.last == "reels" && !["stories","direct","p"].contains(first)
        let share = first == "share" && parts.count > 1 && ["reel","reels"].contains(parts[1])
        if ["reel","reels","explore"].contains(first) || tab || share {
            decisionHandler(.cancel)
        } else if action.targetFrame == nil {
            decisionHandler(.cancel)
            webView.load(action.request)
        } else {
            decisionHandler(.allow)
        }
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        loading = true
    }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        loading = false
    }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        failed(error)
    }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        failed(error)
    }
    private func failed(_ error: Error) {
        loading = false
        let issue = error as NSError
        if issue.domain == NSURLErrorDomain && issue.code == NSURLErrorCancelled { return }
        notice = error.localizedDescription
    }
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { open("/") }
}

struct Browser: UIViewRepresentable {
    let session: Session
    func makeUIView(context: Context) -> WKWebView { session.web }
    func updateUIView(_ view: WKWebView, context: Context) {}
}

struct Dashboard: View {
    @StateObject private var session = Session()
    @State private var info = false
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "viewfinder.circle.fill").foregroundStyle(.teal)
                Text("QuietFrame").font(.system(.headline, design: .rounded))
                Spacer()
                if session.loading { ProgressView() }
                Button { info = true } label: {
                    Image(systemName: "info.circle").frame(width: 44, height: 44)
                }.accessibilityLabel("About QuietFrame")
            }.padding(.horizontal, 16)
            Divider()
            Browser(session: session)
            Divider()
            HStack {
                control("Back", "chevron.left") {
                    if session.web.canGoBack { session.web.goBack() } else { session.open("/") }
                }
                control("Home", "house") { session.open("/") }
                control("Inbox", "paperplane") { session.open("/direct/inbox/") }
                control("Reload", "arrow.clockwise") {
                    if session.web.url == nil { session.open("/") } else { session.web.reload() }
                }
            }.padding(.vertical, 6).background(.thinMaterial)
        }
        .tint(.teal)
        .sheet(isPresented: $info) {
            VStack(alignment: .leading, spacing: 18) {
                Text("QuietFrame").font(.title.bold())
                Text("Open Home for Stories and posts. Inbox takes you to messages. Reels and Explore links are filtered, but some videos may still appear.")
                Text("Independent app using instagram.com. Your web session stays on this device until you log out or clear app data.").foregroundStyle(.secondary)
                Button("Done") { info = false }.buttonStyle(.borderedProminent)
            }.padding(24).presentationDetents([.medium, .large])
        }
        .alert("QuietFrame", isPresented: Binding(get: { session.notice != nil },
            set: { if !$0 { session.notice = nil } })) {
            Button("OK", role: .cancel) {}
        } message: { Text(session.notice ?? "") }
    }
    func control(_ title: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: symbol).font(.system(size: 18, weight: .medium))
                Text(title).font(.caption2)
            }.frame(maxWidth: .infinity, minHeight: 44)
        }
    }
}
