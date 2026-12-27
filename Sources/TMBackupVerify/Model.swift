//
//  Name:     Model.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// State of the app: status, warnings and the running restore test.

import AppKit
import BackupCore
import Combine
import UserNotifications

/// Holds everything the main panel shows.
@MainActor
final class Model: ObservableObject {
    @Published var destinations: [Destination] = []
    @Published var problem: String?
    @Published var report: RestoreCheck.Report?
    @Published var checking = false
    @Published var checkMessage: String?
    @Published var progress = ""
    private var check: Task<RestoreCheck.Report, Error>?
    private var warned = false
    private var observer: AnyCancellable?

    /// True if the menu bar icon should show a warning.
    var needsAttention: Bool {
        problem != nil || destinations.isEmpty || report?.failed.isEmpty == false
            || !destinations.contains { isFresh($0) }
    }

    /// Reads the status and keeps it up to date.
    init() {
        refresh()
        // Apply a changed warning limit or language right away.
        observer = Settings.shared.objectWillChange.sink { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
        // Check again every hour.
        Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.refresh()
                Updater.shared.checkIfDue()
            }
        }
    }

    /// Rates the last backup of a destination against the warning limit.
    func health(_ destination: Destination) -> Health {
        Health.of(lastBackup: destination.lastBackup, now: Date(), maxDays: Settings.shared.maxDays)
    }

    /// True if the last backup is within the limit.
    private func isFresh(_ destination: Destination) -> Bool {
        if case .ok = health(destination) { return true }
        return false
    }

    /// Only reads the preferences file and does not talk to the backup disk.
    func refresh() {
        do {
            let data = try Data(contentsOf: URL(fileURLWithPath: TimeMachinePreferences.path))
            destinations = try TimeMachinePreferences.destinations(from: data)
            problem = nil
        } catch {
            destinations = []
            problem = tr("Time-Machine-Status nicht lesbar. Gib der App vollen Festplattenzugriff und starte sie neu.",
                         "Cannot read the Time Machine status. Give the app Full Disk Access and restart it.")
        }
        warnIfNeeded()
    }

    /// Sends one notification when something starts to need attention.
    private func warnIfNeeded() {
        // Notifications only work from within an .app bundle.
        guard Bundle.main.bundleIdentifier != nil else { return }
        guard needsAttention else { warned = false; return }
        guard !warned else { return }
        warned = true
        let text = problem ?? tr("Seit mehr als \(Settings.shared.maxDays) Tag(en) kein erfolgreiches Backup.",
                                 "No successful backup for more than \(Settings.shared.maxDays) day(s).")
        Task {
            let center = UNUserNotificationCenter.current()
            guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return }
            let content = UNMutableNotificationContent()
            content.title = tr("Backup prüfen", "Check your backup")
            content.body = text
            try? await center.add(UNNotificationRequest(identifier: "stale", content: content, trigger: nil))
        }
    }

    /// Opens the Full Disk Access page of System Settings.
    func openPrivacySettings() {
        let url = "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"
        NSWorkspace.shared.open(URL(string: url)!)
    }

    /// The user only picks the folder on the Mac; the app finds the backup.
    func startRestoreCheck() {
        guard let folder = chooseFolder() else { return }
        checking = true
        report = nil
        checkMessage = nil
        progress = tr("Suche den neuesten Backup-Stand …", "Looking for the latest backup …")
        let status: @Sendable (String) -> Void = { text in
            Task { @MainActor [weak self] in self?.show(text) }
        }
        let task = Task.detached { () throws -> RestoreCheck.Report in
            let snapshot = try LatestBackup.mount()
            guard let backup = LatestBackup.locate(folder, in: snapshot) else {
                throw LatestBackup.Failure(message: tr("Der Ordner ist im neuesten Backup nicht zu finden.", "The folder is not in the latest backup."))
            }
            status(tr("Wähle Dateien aus …", "Choosing files …"))
            return RestoreCheck.run(backup: backup, original: folder) { done, total, path in
                let name = (path as NSString).lastPathComponent
                status(tr("Datei \(done) von höchstens \(total): \(name)", "File \(done) of at most \(total): \(name)"))
            }
        }
        check = task
        Task {
            do {
                report = try await task.value
            } catch {
                checkMessage = error.localizedDescription
            }
            checking = false
        }
    }

    /// Updates the progress text.
    private func show(_ text: String) {
        progress = text
    }

    /// Takes effect after the file currently being read.
    func cancelRestoreCheck() {
        check?.cancel()
        progress = tr("Wird abgebrochen …", "Cancelling …")
    }

    /// Asks the user for the folder to test; nil if cancelled.
    private func chooseFolder() -> URL? {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSOpenPanel()
        panel.message = tr("Welchen Ordner auf deinem Mac soll der Test prüfen?", "Which folder on your Mac should be tested?")
        panel.directoryURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        return panel.runModal() == .OK ? panel.url : nil
    }
}
