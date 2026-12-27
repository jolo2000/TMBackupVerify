//
//  Name:     LatestBackup.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// Finds and mounts the latest backup.

import Foundation

/// Finds the latest Time Machine backup and the matching folder inside it.
public enum LatestBackup {
    /// An error with a message that can be shown to the user.
    public struct Failure: LocalizedError, Equatable {
        public let message: String
        /// Creates an error with the given message.
        public init(message: String) { self.message = message }
        /// The message, as used by `localizedDescription`.
        public var errorDescription: String? { message }
    }

    /// Asks `tmutil`, which also mounts the backup. Needs Full Disk Access
    /// and can be slow on network drives, so never call it on the main thread.
    public static func mount(timeout: TimeInterval = 600) throws -> URL {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/tmutil")
        process.arguments = ["latestbackup", "-m"]
        let output = Pipe()
        process.standardOutput = output
        process.standardError = output

        let finished = DispatchSemaphore(value: 0)
        process.terminationHandler = { _ in finished.signal() }
        try process.run()
        if finished.wait(timeout: .now() + timeout) == .timedOut {
            process.terminate()
            throw Failure(message: tr("Das Backup-Laufwerk hat nicht rechtzeitig geantwortet.", "The backup drive did not answer in time."))
        }
        let text = String(decoding: output.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        guard process.terminationStatus == 0, let url = path(in: text) else {
            let detail = text.trimmingCharacters(in: .whitespacesAndNewlines)
            throw Failure(message: tr("Kein Backup-Stand gefunden. tmutil meldet: \(detail)", "No backup found. tmutil says: \(detail)"))
        }
        return url
    }

    /// The last line of the output that is an absolute path.
    static func path(in output: String) -> URL? {
        output.split(separator: "\n").last { $0.hasPrefix("/") }
            .map { URL(fileURLWithPath: String($0), isDirectory: true) }
    }

    /// Looks for `folder` (e.g. /Users/x/Documents) in the backup. Depending on the format
    /// it is one or two levels down (such as `….backup/Data/Users/x/Documents`).
    public static func locate(_ folder: URL, in snapshot: URL) -> URL? {
        var level = [snapshot]
        for _ in 0...2 {
            for base in level {
                let candidate = base.appendingPathComponent(folder.path)
                var isDirectory: ObjCBool = false
                if FileManager.default.fileExists(atPath: candidate.path, isDirectory: &isDirectory),
                   isDirectory.boolValue {
                    return candidate
                }
            }
            level = level.flatMap { base in
                (try? FileManager.default.contentsOfDirectory(
                    at: base, includingPropertiesForKeys: nil)) ?? []
            }
        }
        return nil
    }
}
