import BackupCore
import ServiceManagement
import SwiftUI

/// Alle Einstellungen. Ansichten beobachten sie und zeichnen sich bei Änderungen neu.
@MainActor
final class Settings: ObservableObject {
    static let shared = Settings()

    private let store = UserDefaults.standard

    @Published var language: AppLanguage { didSet { store.set(language.rawValue, forKey: AppLanguage.key) } }
    @Published var maxDays: Int { didSet { store.set(maxDays, forKey: "maxDays") } }
    @Published var showSplash: Bool { didSet { store.set(showSplash, forKey: "showSplash") } }
    @Published var showWindow: Bool { didSet { store.set(showWindow, forKey: "showWindow") } }
    /// Aus, bis der Nutzer es einschaltet: Sonst spricht die App mit niemandem.
    @Published var checkUpdates: Bool { didSet { store.set(checkUpdates, forKey: "checkUpdates") } }

    private init() {
        store.register(defaults: ["maxDays": 3, "showSplash": true, "showWindow": true])
        language = store.string(forKey: AppLanguage.key).flatMap(AppLanguage.init) ?? AppLanguage.standard
        maxDays = max(1, store.integer(forKey: "maxDays"))
        showSplash = store.bool(forKey: "showSplash")
        showWindow = store.bool(forKey: "showWindow")
        checkUpdates = store.bool(forKey: "checkUpdates")
    }

    var startsAtLogin: Bool { SMAppService.mainApp.status == .enabled }

    func setStartsAtLogin(_ on: Bool) throws {
        if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        objectWillChange.send()
    }
}
