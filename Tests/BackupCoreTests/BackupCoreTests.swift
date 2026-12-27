import Foundation
import Testing
@testable import BackupCore

let now = Date(timeIntervalSince1970: 1_800_000_000)

@Test func healthDependsOnAge() {
    #expect(Health.of(lastBackup: nil, now: now, maxDays: 3) == .never)
    #expect(Health.of(lastBackup: now - 3 * 86_400, now: now, maxDays: 3) == .ok(daysOld: 3))
    #expect(Health.of(lastBackup: now - 4 * 86_400, now: now, maxDays: 3) == .stale(daysOld: 4))
}

@Test func readsNewestSnapshotAndDetectsAFP() throws {
    let plist: [String: Any] = ["Destinations": [[
        "LastKnownVolumeName": "Platte",
        "NetworkURL": "afp://example.local/Backup",
        "SnapshotDates": [now - 100, now, now - 200],
    ]]]
    let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0)
    #expect(try TimeMachinePreferences.destinations(from: data)
        == [Destination(name: "Platte", lastBackup: now, usesAFP: true)])
}

@Test func restoreCheckSortsFiles() throws {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let original = root.appendingPathComponent("original")
    let backup = root.appendingPathComponent("backup")
    defer { try? fm.removeItem(at: root) }

    func write(_ text: String, _ folder: URL, _ name: String, at date: Date = now) throws {
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent(name)
        try text.write(to: url, atomically: true, encoding: .utf8)
        try fm.setAttributes([.modificationDate: date], ofItemAtPath: url.path)
    }
    try write("gleich", original, "gut.txt")
    try write("gleich", backup, "gut.txt")
    try write("heil", original, "kaputt.txt")
    try write("h3il", backup, "kaputt.txt")
    try write("neue Fassung", original, "geaendert.txt", at: now + 60)
    try write("alt", backup, "geaendert.txt")

    let report = RestoreCheck.run(backup: backup, original: original)
    #expect(report.verified == ["gut.txt"])
    #expect(report.failed == ["kaputt.txt"])
    #expect(report.skipped == ["geaendert.txt"])
    #expect(!report.passed)

    // Zu große Dateien werden gar nicht erst gelesen.
    let limited = RestoreCheck.run(backup: backup, original: original, maxFileSize: 1)
    #expect(limited.skipped.count == 3)
}

@Test func emptyBackupDoesNotPass() {
    let nowhere = URL(fileURLWithPath: "/nonexistent-\(UUID().uuidString)")
    #expect(!RestoreCheck.run(backup: nowhere, original: nowhere).passed)
}

@Test func takesPathFromToolOutput() {
    #expect(LatestBackup.path(in: "Hinweis\n/Volumes/x/2026.backup\n")?.path == "/Volumes/x/2026.backup")
    #expect(LatestBackup.path(in: "tmutil: Fehler\n") == nil)
}

@Test(arguments: ["2026.backup/Data", "Macintosh HD", ""])
func findsFolderInSnapshot(prefix: String) throws {
    let fm = FileManager.default
    let snapshot = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? fm.removeItem(at: snapshot) }
    let expected = snapshot.appendingPathComponent(prefix).appendingPathComponent("Users/test/Documents")
    try fm.createDirectory(at: expected, withIntermediateDirectories: true)

    let found = LatestBackup.locate(URL(fileURLWithPath: "/Users/test/Documents"), in: snapshot)
    #expect(found?.resolvingSymlinksInPath().path == expected.resolvingSymlinksInPath().path)
    #expect(LatestBackup.locate(URL(fileURLWithPath: "/Users/test/Fehlt"), in: snapshot) == nil)
}

@Test func languageFollowsSystemUnlessChosen() {
    #expect(AppLanguage.standard == .en)
    #expect(AppLanguage.resolve(.system, preferred: ["de-DE", "en"]) == .de)
    #expect(AppLanguage.resolve(.system, preferred: ["fr-FR"]) == .en)
    #expect(AppLanguage.resolve(.de, preferred: ["en-US"]) == .de)
}

@Test func newerReleaseIsDetected() throws {
    let json = #"{"tag_name": "v0.10.0", "html_url": "https://github.com/x/y/releases/tag/v0.10.0"}"#
    let release = try JSONDecoder().decode(Release.self, from: Data(json.utf8))
    #expect(release.isNewer(than: "0.9.0"))
    #expect(!release.isNewer(than: "0.10.0"))
    #expect(!release.isNewer(than: "1.0.0"))
    #expect(!release.isNewer(than: "0.10"))
    #expect(release.isNewer(than: "0.1"))
}
