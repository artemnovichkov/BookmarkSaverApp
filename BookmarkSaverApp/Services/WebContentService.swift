import Foundation

nonisolated struct PageMetadata: Sendable {
    let title: String
    let description: String
    let siteName: String
    let imageURL: String
    let faviconURL: String
}

nonisolated class WebContentService: @unchecked Sendable {
    static let shared = WebContentService()

    func fetchMetadata(from urlString: String) async -> PageMetadata {
        guard let url = URL(string: urlString) else {
            return PageMetadata(title: urlString, description: "", siteName: "", imageURL: "", faviconURL: "")
        }

        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 10
            request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X)", forHTTPHeaderField: "User-Agent")

            let (data, _) = try await URLSession.shared.data(for: request)
            guard let html = String(data: data, encoding: .utf8) else {
                return fallbackMetadata(url: url)
            }

            let title = extractMeta(html: html, property: "og:title")
                ?? extractMeta(html: html, name: "title")
                ?? extractTitle(html: html)
                ?? url.host ?? urlString

            let description = extractMeta(html: html, property: "og:description")
                ?? extractMeta(html: html, name: "description")
                ?? ""

            let siteName = extractMeta(html: html, property: "og:site_name")
                ?? url.host?.replacingOccurrences(of: "www.", with: "") ?? ""

            let imageURL = extractMeta(html: html, property: "og:image") ?? ""
            let resolvedImage = resolveURL(imageURL, base: url)

            let faviconURL = extractFaviconURL(html: html, baseURL: url)

            return PageMetadata(
                title: title,
                description: description,
                siteName: siteName,
                imageURL: resolvedImage,
                faviconURL: faviconURL
            )
        } catch {
            return fallbackMetadata(url: url)
        }
    }

    func fetchOfflineContent(from urlString: String) async -> String? {
        guard let url = URL(string: urlString) else { return nil }

        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 15
            request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X)", forHTTPHeaderField: "User-Agent")

            let (data, _) = try await URLSession.shared.data(for: request)
            guard let html = String(data: data, encoding: .utf8) else { return nil }

            return extractReadableContent(html: html)
        } catch {
            return nil
        }
    }

    private func fallbackMetadata(url: URL) -> PageMetadata {
        PageMetadata(
            title: url.host ?? url.absoluteString,
            description: "",
            siteName: url.host?.replacingOccurrences(of: "www.", with: "") ?? "",
            imageURL: "",
            faviconURL: "https://www.google.com/s2/favicons?domain=\(url.host ?? "")&sz=128"
        )
    }

    private func extractMeta(html: String, property: String) -> String? {
        let pattern = "<meta[^>]+property=[\"']\(property)[\"'][^>]+content=[\"']([^\"']*)[\"']"
        let altPattern = "<meta[^>]+content=[\"']([^\"']*)[\"'][^>]+property=[\"']\(property)[\"']"

        if let match = html.range(of: pattern, options: .regularExpression) {
            let substring = String(html[match])
            return extractContentValue(from: substring)
        }
        if let match = html.range(of: altPattern, options: .regularExpression) {
            let substring = String(html[match])
            return extractContentValue(from: substring)
        }
        return nil
    }

    private func extractMeta(html: String, name: String) -> String? {
        let pattern = "<meta[^>]+name=[\"']\(name)[\"'][^>]+content=[\"']([^\"']*)[\"']"
        let altPattern = "<meta[^>]+content=[\"']([^\"']*)[\"'][^>]+name=[\"']\(name)[\"']"

        if let match = html.range(of: pattern, options: .regularExpression) {
            let substring = String(html[match])
            return extractContentValue(from: substring)
        }
        if let match = html.range(of: altPattern, options: .regularExpression) {
            let substring = String(html[match])
            return extractContentValue(from: substring)
        }
        return nil
    }

    private func extractContentValue(from tag: String) -> String? {
        let pattern = "content=[\"']([^\"']*)[\"']"
        guard let match = tag.range(of: pattern, options: .regularExpression) else { return nil }
        let value = String(tag[match])
            .replacingOccurrences(of: "content=\"", with: "")
            .replacingOccurrences(of: "content='", with: "")
            .trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
        return value.isEmpty ? nil : value
    }

    private func extractTitle(html: String) -> String? {
        let pattern = "<title[^>]*>([^<]+)</title>"
        guard let match = html.range(of: pattern, options: .regularExpression) else { return nil }
        let substring = String(html[match])
        return substring
            .replacingOccurrences(of: "<title[^>]*>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "</title>", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func extractFaviconURL(html: String, baseURL: URL) -> String {
        let pattern = "<link[^>]+rel=[\"'][^\"']*icon[^\"']*[\"'][^>]+href=[\"']([^\"']+)[\"']"
        if let match = html.range(of: pattern, options: .regularExpression) {
            let substring = String(html[match])
            let hrefPattern = "href=[\"']([^\"']+)[\"']"
            if let hrefMatch = substring.range(of: hrefPattern, options: .regularExpression) {
                let href = String(substring[hrefMatch])
                    .replacingOccurrences(of: "href=\"", with: "")
                    .replacingOccurrences(of: "href='", with: "")
                    .trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
                return resolveURL(href, base: baseURL)
            }
        }
        return "https://www.google.com/s2/favicons?domain=\(baseURL.host ?? "")&sz=128"
    }

    private func resolveURL(_ urlString: String, base: URL) -> String {
        if urlString.hasPrefix("http") { return urlString }
        if urlString.hasPrefix("//") { return "https:\(urlString)" }
        if let resolved = URL(string: urlString, relativeTo: base) {
            return resolved.absoluteString
        }
        return urlString
    }

    private func extractReadableContent(html: String) -> String {
        var content = html

        let stripPatterns = [
            "<script[^>]*>[\\s\\S]*?</script>",
            "<style[^>]*>[\\s\\S]*?</style>",
            "<nav[^>]*>[\\s\\S]*?</nav>",
            "<header[^>]*>[\\s\\S]*?</header>",
            "<footer[^>]*>[\\s\\S]*?</footer>",
            "<aside[^>]*>[\\s\\S]*?</aside>",
            "<!--[\\s\\S]*?-->"
        ]

        for pattern in stripPatterns {
            content = content.replacingOccurrences(of: pattern, with: "", options: .regularExpression)
        }

        let articlePattern = "<article[^>]*>([\\s\\S]*?)</article>"
        if let match = content.range(of: articlePattern, options: .regularExpression) {
            content = String(content[match])
        }

        content = content.replacingOccurrences(of: "<br[^>]*>", with: "\n", options: .regularExpression)
        content = content.replacingOccurrences(of: "</p>", with: "\n\n")
        content = content.replacingOccurrences(of: "</h[1-6]>", with: "\n\n", options: .regularExpression)
        content = content.replacingOccurrences(of: "</li>", with: "\n")
        content = content.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        content = content.replacingOccurrences(of: "&nbsp;", with: " ")
        content = content.replacingOccurrences(of: "&amp;", with: "&")
        content = content.replacingOccurrences(of: "&lt;", with: "<")
        content = content.replacingOccurrences(of: "&gt;", with: ">")
        content = content.replacingOccurrences(of: "&quot;", with: "\"")
        content = content.replacingOccurrences(of: "&#39;", with: "'")

        let lines = content.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        return lines.joined(separator: "\n\n")
    }
}
