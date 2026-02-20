import SwiftUI
import WebKit

struct WebArchiveWebView: UIViewRepresentable {
    let data: Data
    let baseURL: URL?

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        webView.load(
            data,
            mimeType: "application/x-webarchive",
            characterEncodingName: "utf-8",
            baseURL: baseURL ?? URL(string: "about:blank")!
        )
    }
}

struct ReaderView: View {
    let bookmark: Bookmark
    @Environment(\.dismiss) private var dismiss

    private var hasWebArchive: Bool {
        guard let data = bookmark.webArchiveData else { return false }
        return !data.isEmpty
    }

    private var hasOfflineContent: Bool {
        guard let content = bookmark.offlineContent else { return false }
        return !content.isEmpty
    }

    var body: some View {
        NavigationStack {
            Group {
                if hasWebArchive {
                    webArchiveContent
                } else if hasOfflineContent {
                    plainTextContent
                } else {
                    noContentView
                }
            }
            .navigationTitle(bookmark.siteName.isEmpty ? "Reader" : bookmark.siteName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var webArchiveContent: some View {
        WebArchiveWebView(
            data: bookmark.webArchiveData!,
            baseURL: URL(string: bookmark.url)
        )
        .ignoresSafeArea(edges: .bottom)
    }

    @State private var fontSize: CGFloat = 17
    @State private var isSerifFont: Bool = false

    private var plainTextContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(bookmark.title)
                    .font(isSerifFont ? .system(.title2, design: .serif).bold() : .title2.bold())

                if !bookmark.siteName.isEmpty {
                    Text(bookmark.siteName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Divider()

                Text(bookmark.offlineContent ?? "")
                    .font(isSerifFont ? .system(size: fontSize, design: .serif) : .system(size: fontSize))
                    .lineSpacing(6)
                    .textSelection(.enabled)
            }
            .padding()
        }
    }

    private var noContentView: some View {
        VStack(spacing: 16) {
            Image(systemName: "text.book.closed")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)

            Text("No Offline Content")
                .font(.title3.bold())

            Text("Content couldn't be fetched for offline reading. Try opening in Safari instead.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if let url = URL(string: bookmark.url) {
                Link(destination: url) {
                    Label("Open in Safari", systemImage: "safari")
                        .font(.headline)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
    }
}
