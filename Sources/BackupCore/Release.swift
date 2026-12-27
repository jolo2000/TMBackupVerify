//
//  Name:     Release.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// A release on GitHub and the version comparison for the update check.

import Foundation

/// A release on GitHub.
public struct Release: Decodable, Equatable, Sendable {
    public let tagName: String
    public let page: URL

    /// Names of the fields in GitHub's JSON.
    enum CodingKeys: String, CodingKey {
        case tagName = "tag_name"
        case page = "html_url"
    }

    /// The tag without a leading "v".
    public var version: String {
        tagName.hasPrefix("v") ? String(tagName.dropFirst()) : tagName
    }

    /// Compares numbers as numbers, so 0.10 is newer than 0.9.
    /// Missing parts count as 0: "0.1.0" and "0.1" are the same version.
    public func isNewer(than current: String) -> Bool {
        var new = version.split(separator: ".").map { Int($0) ?? 0 }
        var old = current.split(separator: ".").map { Int($0) ?? 0 }
        let count = max(new.count, old.count)
        new += Array(repeating: 0, count: count - new.count)
        old += Array(repeating: 0, count: count - old.count)
        return old.lexicographicallyPrecedes(new)
    }
}
