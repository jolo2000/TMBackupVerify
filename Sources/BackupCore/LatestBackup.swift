import Foundation

/// Findet den neuesten Time-Machine-Stand und darin den passenden Ordner.
public enum LatestBackup {
    public struct Failure: LocalizedError, Equatable {
        public let message: String
        public init(message: String) { self.message = message }
        public var errorDescription: String? { message }
    }

    /// Fragt `tmutil` und bindet den Stand dabei ein. Braucht vollen Festplattenzugriff
    /// und kann bei Netzlaufwerken lange dauern, deshalb nie im Haupt-Thread aufrufen.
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

    /// Letzte Zeile der Ausgabe, die ein absoluter Pfad ist.
    static func path(in output: String) -> URL? {
        output.split(separator: "\n").last { $0.hasPrefix("/") }
            .map { URL(fileURLWithPath: String($0), isDirectory: true) }
    }

    /// Sucht `folder` (z. B. /Users/x/Documents) im Backup-Stand. Je nach Format liegt
    /// er eine oder zwei Ebenen tiefer (etwa `….backup/Data/Users/x/Documents`).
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
