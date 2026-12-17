import SwiftUI
import WebKit

/// The hosted VM Manager page. Requires GitHub Pages to be enabled on the
/// repository (Settings -> Pages -> Deploy from branch -> main).
private let appURL = URL(
    string: "https://ahmedamribrahim54-sudo.github.io/Vm-for-mobile/vm.html"
)!

struct ContentView: View {
    @State private var failed = false
    @State private var loaded = false

    var body: some View {
        ZStack {
            WebViewScreen(onLoaded: {
                loaded = true
                failed = false
            }, onFailed: {
                failed = true
            })
            .ignoresSafeArea(edges: .bottom)

            if !loaded && !failed {
                ProgressView("Loading VM Manager…")
            }

            if failed {
                VStack(spacing: 12) {
                    Image(systemName: "cloud")
                        .font(.system(size: 44))
                    Text("Could not load the VM Manager page.\nCheck your internet connection and that GitHub Pages is enabled.")
                        .multilineTextAlignment(.center)
                        .font(.footnote)
                    Button("Retry") {
                        loaded = false
                        failed = false
                        NotificationCenter.default.post(name: .reloadVMPage, object: nil)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(24)
            }
        }
    }
}

extension Notification.Name {
    static let reloadVMPage = Notification.Name("reloadVMPage")
}

struct WebViewScreen: UIViewRepresentable {
    let onLoaded: () -> Void
    let onFailed: () -> Void

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.preferences.isElementFullscreenEnabled = true

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.contentInsetAdjustmentBehavior = .never

        context.coordinator.onLoaded = onLoaded
        context.coordinator.onFailed = onFailed

        let request = URLRequest(url: appURL)
        webView.load(request)

        context.coordinator.reloadObserver = NotificationCenter.default.addObserver(
            forName: .reloadVMPage, object: nil, queue: .main
        ) { _ in
            webView.load(request)
        }

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        var onLoaded: (() -> Void)?
        var onFailed: (() -> Void)?
        var reloadObserver: NSObjectProtocol?
        var mainFrameFailed = false

        deinit {
            if let observer = reloadObserver {
                NotificationCenter.default.removeObserver(observer)
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            if !mainFrameFailed { onFailed?() }
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            mainFrameFailed = true
            onFailed?()
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            mainFrameFailed = false
            onLoaded?()
        }

        /// ISO file picking for the page's <input type="file">.
        func webView(
            _ webView: WKWebView,
            runOpenPanelWith parameters: WKOpenPanelParameters,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping ([URL]?) -> Void
        ) {
            let picker = UIDocumentPickerViewController(
                forOpeningContentTypes: [.data],
                asCopy: true
            )
            picker.allowsMultipleSelection = parameters.allowsMultipleSelection
            picker.completionHandler = { urls in
                completionHandler(urls.isEmpty ? nil : urls)
            }
            topViewController(from: webView)?.present(picker, animated: true)
        }

        private func topViewController(from view: UIView) -> UIViewController? {
            var responder: UIResponder? = view
            while responder != nil {
                if let vc = responder as? UIViewController { return vc }
                responder = responder?.next
            }
            return nil
        }
    }
}
