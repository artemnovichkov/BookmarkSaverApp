import Foundation
import WebKit

final class WebArchiveService: NSObject {
    static let shared = WebArchiveService()

    private var webView: WKWebView?
    private var continuation: CheckedContinuation<Data?, Never>?

    func createWebArchive(from urlString: String) async -> Data? {
        guard let url = URL(string: urlString) else { return nil }

        return await withCheckedContinuation { continuation in
            self.continuation = continuation

            let config = WKWebViewConfiguration()
            let webView = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 844), configuration: config)
            webView.navigationDelegate = self
            self.webView = webView

            var request = URLRequest(url: url)
            request.timeoutInterval = 30
            webView.load(request)
        }
    }

    private func archiveAndReturn() {
        guard let webView = self.webView else {
            finishWith(nil)
            return
        }

        webView.createWebArchiveData { [weak self] result in
            switch result {
            case .success(let data):
                self?.finishWith(data)
            case .failure:
                self?.finishWith(nil)
            }
        }
    }

    private func finishWith(_ data: Data?) {
        let cont = continuation
        continuation = nil
        webView = nil
        cont?.resume(returning: data)
    }
}

extension WebArchiveService: WKNavigationDelegate {
    nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.5))
            self.archiveAndReturn()
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        Task { @MainActor in
            self.finishWith(nil)
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        Task { @MainActor in
            self.finishWith(nil)
        }
    }
}
