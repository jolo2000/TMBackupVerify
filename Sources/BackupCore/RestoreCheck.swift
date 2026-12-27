import CryptoKit
import Foundation

/// Stichprobe: Dateien aus dem Backup vollständig lesen und mit dem Original vergleichen.
public enum RestoreCheck {
    public struct Report: Equatable, Sendable {
        public init() {}

        public var verified: [String] = []
        /// Original inzwischen geändert oder gelöscht: kein Vergleich möglich.
        public var skipped: [String] = []
        /// Nicht lesbar oder trotz gleicher Größe und Änderungszeit anderer Inhalt.
        public var failed: [String] = []

        /// Bestanden nur, wenn wirklich etwas verglichen wurde.
        public var passed: Bool { failed.isEmpty && !verified.isEmpty && !cancelled }
        public var cancelled = false
    }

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
                  // Große Dateien würden über das Netzwerk viele Minuten dauern.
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

    /// Relative Pfade aller normalen Dateien, versteckte ausgenommen.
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

    private static func attributes(_ url: URL) -> (size: Int, modified: Date)? {
        guard let a = try? FileManager.default.attributesOfItem(atPath: url.path),
              let size = a[.size] as? Int, let modified = a[.modificationDate] as? Date
        else { return nil }
        return (size, modified)
    }

    /// Liest in Blöcken, damit auch große Dateien wenig Arbeitsspeicher brauchen.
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
