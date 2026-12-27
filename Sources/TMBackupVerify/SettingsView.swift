//
//  Name:     SettingsView.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// The settings window.

import BackupCore
import SwiftUI

/// Form for all settings, including the update check.
struct SettingsView: View {
    @ObservedObject var settings = Settings.shared
    @ObservedObject var updater = Updater.shared
    @State private var loginError: String?

    /// The form.
    var body: some View {
        Form {
            Picker(tr("Sprache", "Language"), selection: $settings.language) {
                Text(tr("Wie das System", "System default")).tag(AppLanguage.system)
                Text(verbatim: "Deutsch").tag(AppLanguage.de)
                Text(verbatim: "English").tag(AppLanguage.en)
            }
            Stepper(tr("Warnen, wenn das Backup älter ist als: \(settings.maxDays) Tag(e)",
                       "Warn when the backup is older than: \(settings.maxDays) day(s)"),
                    value: $settings.maxDays, in: 1...30)
            Toggle(tr("Beim Anmelden starten", "Start at login"), isOn: Binding(
                get: { settings.startsAtLogin },
                set: { on in
                    do {
                        try settings.setStartsAtLogin(on)
                        loginError = nil
                    } catch {
                        loginError = error.localizedDescription
                    }
                }))
            if let loginError { Text(loginError).foregroundStyle(.red) }
            Toggle(tr("Startbildschirm zeigen", "Show splash screen"), isOn: $settings.showSplash)
            Toggle(tr("Fenster beim Start öffnen", "Open window at launch"), isOn: $settings.showWindow)

            Section(tr("Updates", "Updates")) {
                Toggle(tr("Täglich nach Updates suchen", "Check for updates daily"), isOn: $settings.checkUpdates)
                Text(tr("Dafür fragt die App bei github.com nach der neuesten Version. Deine Dateien betrifft das nicht.",
                        "The app then asks github.com for the latest version. Your files are not involved."))
                    .font(.caption).foregroundStyle(.secondary)
                Button(tr("Jetzt nach Updates suchen", "Check for Updates")) { updater.check(manual: true) }
                    .disabled(updater.checking)
                if !updater.status.isEmpty { Text(updater.status).font(.callout) }
            }
        }
        .formStyle(.grouped)
        .frame(width: 460, height: 440)
    }
}
