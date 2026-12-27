//
//  Name:     RestoreCheck.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// Sample test that compares files from a backup with the originals.

import CryptoKit
import Foundation

/// Sample test: read files from the backup completely and compare them with the originals.
public enum RestoreCheck {
    /// The result of a test run, as lists of relative paths.
    public struct Report: Equatable, Sendable {
        /// Creates an empty report.
        public init() {}

        public var verified: [String] = []
        /// Original changed or deleted since, or file too large: not compared.
        public var skipped: [String] = []
        /// Unreadable, or different content despite equal size and modification time.
        public var failed: [String] = []

        /// Passed only if something was actually compared.
        public var passed: Bool { failed.isEmpty && !verified.isEmpty && !cancelled }
        public var cancelled = false
    }

    /// Compares up to `sampleSize` randomly chosen files of `backup` with the files of
    /// the same relative path in `original`. Checks for task cancellation between files
    /// and calls `progress` before each file is read.
    public static func run(backup: URL, original: URL,
                           sampleSize: Int = 20, scanLimit: Int = 5_000,
                           maxFileSize: Int = 50_000_000,
                           progress: (_ done: Int, _ total: Int, _ path: String) -> Void = { _, _, _ in }) -> Report {
        var report = Report()
        for path in files(in: backup, limit: scanLimit).shuffled() {
            let done = report.verified.count + report.failed.count
            if done >= sampleSize { break }
            if Task.isCancelled { break }

            let copy = backup.appendingPathComponent(path)
            let source = original.appendingPathComponent(path)
            guard let a = attributes(source), let b = attributes(copy),
                  // Large files would take many minutes over a network.
                  a.size == b.size, a.size <= maxFileSize,
                  abs(a.modified.timeIntervalSince(b.modified)) < 2,
                  let expected = try? hash(source)
            else {
                report.skipped.append(path)
                continue
            }
            progress(done + 1, sampleSize, path)
            if let actual = try? hash(copy), actual == expected {
                report.verified.append(path)
            } else {
                report.failed.append(path)
            }
        }
        report.cancelled = Task.isCancelled
        return report
    }

    /// Relative paths of all regular files, hidden ones excluded.
    private static func files(in root: URL, limit: Int) -> [String] {
        guard let walker = FileManager.default.enumerator(atPath: root.path) else { return [] }
        var result: [String] = []
        while result.count < limit, let path = walker.nextObject() as? String {
            let hidden = (path as NSString).lastPathComponent.hasPrefix(".")
            if hidden { walker.skipDescendants(); continue }
            if walker.fileAttributes?[.type] as? FileAttributeType == .typeRegular {
                result.append(path)
            }
        }
        return result
    }

    /// Size and modification time of a file, or nil if they cannot be read.
    private static func attributes(_ url: URL) -> (size: Int, modified: Date)? {
        guard let a = try? FileManager.default.attributesOfItem(atPath: url.path),
              let size = a[.size] as? Int, let modified = a[.modificationDate] as? Date
        else { return nil }
        return (size, modified)
    }

    /// Reads in chunks so that large files need little memory.
    private static func hash(_ url: URL) throws -> SHA256.Digest {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        var hasher = SHA256()
        while let chunk = try handle.read(upToCount: 1 << 20), !chunk.isEmpty {
            hasher.update(data: chunk)
        }
        return hasher.finalize()
    }
}
