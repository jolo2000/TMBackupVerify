import Foundation

/// Eine Veröffentlichung auf GitHub.
public struct Release: Decodable, Equatable, Sendable {
    public let tagName: String
    public let page: URL

    enum CodingKeys: String, CodingKey {
        case tagName = "tag_name"
        case page = "html_url"
    }

    public var version: String {
        tagName.hasPrefix("v") ? String(tagName.dropFirst()) : tagName
    }

    /// Vergleicht Zahlen als Zahlen, damit 0.10 neuer ist als 0.9.
    /// Fehlende Stellen zählen als 0: "0.1.0" und "0.1" sind dieselbe Version.
    public func isNewer(than current: String) -> Bool {
        var new = version.split(separator: ".").map { Int($0) ?? 0 }
        var old = current.split(separator: ".").map { Int($0) ?? 0 }
        let count = max(new.count, old.count)
        new += Array(repeating: 0, count: count - new.count)
        old += Array(repeating: 0, count: count - old.count)
        return old.lexicographicallyPrecedes(new)
    }
}
