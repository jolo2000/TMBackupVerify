//
//  Name:     BackupCoreTests.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// Tests of the logic library.

import Foundation
import Testing
@testable import BackupCore

let now = Date(timeIntervalSince1970: 1_800_000_000)

/// The rating follows the age and the limit.
@Test func healthDependsOnAge() {
    #expect(Health.of(lastBackup: nil, now: now, maxDays: 3) == .never)
    #expect(Health.of(lastBackup: now - 3 * 86_400, now: now, maxDays: 3) == .ok(daysOld: 3))
    #expect(Health.of(lastBackup: now - 4 * 86_400, now: now, maxDays: 3) == .stale(daysOld: 4))
}

/// The newest snapshot date is used and AFP destinations are detected.
@Test func readsNewestSnapshotAndDetectsAFP() throws {
    let plist: [String: Any] = ["Destinations": [[
        "LastKnownVolumeName": "Disk",
        "NetworkURL": "afp://example.local/Backup",
        "SnapshotDates": [now - 100, now, now - 200],
    ]]]
    let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0)
    #expect(try TimeMachinePreferences.destinations(from: data)
        == [Destination(name: "Disk", lastBackup: now, usesAFP: true)])
}

/// Good, damaged and changed files end up in the right lists.
@Test func restoreCheckSortsFiles() throws {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let original = root.appendingPathComponent("original")
    let backup = root.appendingPathComponent("backup")
    defer { try? fm.removeItem(at: root) }

    /// Writes a test file with a fixed modification time.
    func write(_ text: String, _ folder: URL, _ name: String, at date: Date = now) throws {
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent(name)
        try text.write(to: url, atomically: true, encoding: .utf8)
        try fm.setAttributes([.modificationDate: date], ofItemAtPath: url.path)
    }
    try write("same", original, "good.txt")
    try write("same", backup, "good.txt")
    try write("intact", original, "broken.txt")
    try write("1ntact", backup, "broken.txt")
    try write("new version", original, "changed.txt", at: now + 60)
    try write("old", backup, "changed.txt")

    let report = RestoreCheck.run(backup: backup, original: original)
    #expect(report.verified == ["good.txt"])
    #expect(report.failed == ["broken.txt"])
    #expect(report.skipped == ["changed.txt"])
    #expect(!report.passed)

    // Files that are too large are not read at all.
    let limited = RestoreCheck.run(backup: backup, original: original, maxFileSize: 1)
    #expect(limited.skipped.count == 3)
}

/// A test that compared nothing does not count as passed.
@Test func emptyBackupDoesNotPass() {
    let nowhere = URL(fileURLWithPath: "/nonexistent-\(UUID().uuidString)")
    #expect(!RestoreCheck.run(backup: nowhere, original: nowhere).passed)
}

/// Only an absolute path counts as the output of `tmutil`.
@Test func takesPathFromToolOutput() {
    #expect(LatestBackup.path(in: "Note\n/Volumes/x/2026.backup\n")?.path == "/Volumes/x/2026.backup")
    #expect(LatestBackup.path(in: "tmutil: error\n") == nil)
}

/// The folder is found at each of the known depths of a backup.
@Test(arguments: ["2026.backup/Data", "Macintosh HD", ""])
func findsFolderInSnapshot(prefix: String) throws {
    let fm = FileManager.default
    let snapshot = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? fm.removeItem(at: snapshot) }
    let expected = snapshot.appendingPathComponent(prefix).appendingPathComponent("Users/test/Documents")
    try fm.createDirectory(at: expected, withIntermediateDirectories: true)

    let found = LatestBackup.locate(URL(fileURLWithPath: "/Users/test/Documents"), in: snapshot)
    #expect(found?.resolvingSymlinksInPath().path == expected.resolvingSymlinksInPath().path)
    #expect(LatestBackup.locate(URL(fileURLWithPath: "/Users/test/Missing"), in: snapshot) == nil)
}

/// English is the default; `system` follows the preferred languages.
@Test func languageFollowsSystemUnlessChosen() {
    #expect(AppLanguage.standard == .en)
    #expect(AppLanguage.resolve(.system, preferred: ["de-DE", "en"]) == .de)
    #expect(AppLanguage.resolve(.system, preferred: ["fr-FR"]) == .en)
    #expect(AppLanguage.resolve(.de, preferred: ["en-US"]) == .de)
}

/// Version numbers are compared part by part.
@Test func newerReleaseIsDetected() throws {
    let json = #"{"tag_name": "v0.10.0", "html_url": "https://github.com/x/y/releases/tag/v0.10.0"}"#
    let release = try JSONDecoder().decode(Release.self, from: Data(json.utf8))
    #expect(release.isNewer(than: "0.9.0"))
    #expect(!release.isNewer(than: "0.10.0"))
    #expect(!release.isNewer(than: "1.0.0"))
    #expect(!release.isNewer(than: "0.10"))
    #expect(release.isNewer(than: "0.1"))
}
