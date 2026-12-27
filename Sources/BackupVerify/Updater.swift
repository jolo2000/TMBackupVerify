import AppKit
import BackupCore

/// Fragt GitHub nach der neuesten Veröffentlichung. Installiert nichts selbst.
@MainActor
final class Updater: ObservableObject {
    static let shared = Updater()

    private static let latest = URL(string: "https://api.github.com/repos/jolo2000/backup-verify/releases/latest")!

    @Published var status = ""
    @Published var checking = false

    /// Automatisch höchstens einmal am Tag und nur, wenn eingeschaltet.
    func checkIfDue() {
        let last = UserDefaults.standard.object(forKey: "lastUpdateCheck") as? Date
        guard Settings.shared.checkUpdates, Date().timeIntervalSince(last ?? .distantPast) > 86_400 else { return }
        check(manual: false)
    }

    func check(manual: Bool) {
        guard !checking else { return }
        checking = true
        status = tr("Suche …", "Checking …")
        Task {
            defer { checking = false }
            do {
                let (data, response) = try await URLSession.shared.data(from: Self.latest)
                guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
                let release = try JSONDecoder().decode(Release.self, from: data)
                UserDefaults.standard.set(Date(), forKey: "lastUpdateCheck")
                let current = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
                if release.isNewer(than: current) {
                    status = tr("Version \(release.version) ist verfügbar.", "Version \(release.version) is available.")
                    offer(release)
                } else {
                    status = tr("Du hast die neueste Version (\(current)).", "You have the latest version (\(current)).")
                }
            } catch {
                status = tr("Update-Prüfung fehlgeschlagen: ", "Update check failed: ") + error.localizedDescription
            }
        }
    }

    private func offer(_ release: Release) {
        // Nur Seiten auf github.com öffnen, egal was die Antwort enthält.
        guard release.page.scheme == "https", release.page.host == "github.com" else { return }
        let alert = NSAlert()
        alert.messageText = status
        alert.informativeText = tr("Auf der Release-Seite kannst du das neue DMG herunterladen.",
                                   "You can download the new DMG on the release page.")
        alert.addButton(withTitle: tr("Seite öffnen", "Open Page"))
        alert.addButton(withTitle: tr("Später", "Later"))
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertFirstButtonReturn {
            NSWorkspace.shared.open(release.page)
        }
    }
}
