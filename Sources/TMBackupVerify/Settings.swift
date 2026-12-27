//
//  Name:     Settings.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// User settings, stored in the user defaults.

import BackupCore
import ServiceManagement
import SwiftUI

/// All settings. Views observe them and redraw on changes.
@MainActor
final class Settings: ObservableObject {
    static let shared = Settings()

    private let store = UserDefaults.standard

    @Published var language: AppLanguage { didSet { store.set(language.rawValue, forKey: AppLanguage.key) } }
    @Published var maxDays: Int { didSet { store.set(maxDays, forKey: "maxDays") } }
    @Published var showSplash: Bool { didSet { store.set(showSplash, forKey: "showSplash") } }
    @Published var showWindow: Bool { didSet { store.set(showWindow, forKey: "showWindow") } }
    /// Off until the user turns it on: otherwise the app talks to nobody.
    @Published var checkUpdates: Bool { didSet { store.set(checkUpdates, forKey: "checkUpdates") } }

    /// Loads the stored values or their defaults.
    private init() {
        store.register(defaults: ["maxDays": 3, "showSplash": true, "showWindow": true])
        language = store.string(forKey: AppLanguage.key).flatMap(AppLanguage.init) ?? AppLanguage.standard
        maxDays = max(1, store.integer(forKey: "maxDays"))
        showSplash = store.bool(forKey: "showSplash")
        showWindow = store.bool(forKey: "showWindow")
        checkUpdates = store.bool(forKey: "checkUpdates")
    }

    /// Whether macOS starts the app at login.
    var startsAtLogin: Bool { SMAppService.mainApp.status == .enabled }

    /// Adds the app to the login items or removes it.
    func setStartsAtLogin(_ on: Bool) throws {
        if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        objectWillChange.send()
    }
}
