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
            Menu {
                Button {
                    if session.web.canGoBack { session.web.goBack() } else { session.open("/") }
                } label: { Label("Back", systemImage: "chevron.left") }
                Button {
                    if session.web.url == nil { session.open("/") } else { session.web.reload() }
                } label: { Label("Reload", systemImage: "arrow.clockwise") }
                Divider()
                Button { session.open("/") } label: { Label("Home", systemImage: "house") }
                Button { session.open("/direct/inbox/") } label: {
                    Label("Inbox", systemImage: "paperplane")
                }
                Button { info = true } label: { Label("About QuietFrame", systemImage: "info.circle") }
            } label: {
                HStack(spacing: 6) {
                    Text("QuietFrame")
                        .font(.system(.subheadline, design: .serif).weight(.semibold))
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .bold))
                }
                .foregroundStyle(Color(red: 0.04, green: 0.26, blue: 0.18))
                .padding(.horizontal, 14)
                .padding(.vertical, 5)
                .background(Color(red: 0.87, green: 0.94, blue: 0.89), in: Capsule())
                .frame(minWidth: 150, minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityLabel("QuietFrame menu")
            .frame(maxWidth: .infinity)
            .overlay(alignment: .bottom) {
                if session.loading {
                    Color(red: 0.19, green: 0.50, blue: 0.36)
                        .frame(height: 2).allowsHitTesting(false).accessibilityLabel("Loading")
                }
            }
            Browser(session: session)
        }
        .background(Color(uiColor: .systemBackground).ignoresSafeArea())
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
}
