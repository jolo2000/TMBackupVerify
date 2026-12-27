//
//  Name:     App.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// Entry point, menu bar item and app delegate.

import BackupCore
import SwiftUI

/// The app: a menu bar item without a Dock icon.
@main
struct TMBackupVerifyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    /// The menu bar item and the panel it opens.
    var body: some Scene {
        MenuBarExtra {
            MenuView(model: delegate.model)
        } label: {
            StatusIcon(model: delegate.model)
        }
        .menuBarExtraStyle(.window)
    }
}

/// The icon in the menu bar; a warning triangle if something needs attention.
private struct StatusIcon: View {
    @ObservedObject var model: Model

    /// Draws the icon.
    var body: some View {
        Image(systemName: model.needsAttention
              ? "exclamationmark.triangle.fill" : "externaldrive.badge.checkmark")
    }
}

/// macOS hides menu bar icons when there is not enough room (notch).
/// So the app also shows a window at launch and when opened again.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = Model()

    /// Shows the splash screen and the main window, then looks for updates if due.
    func applicationDidFinishLaunching(_ notification: Notification) {
        let start = { @MainActor [self] in
            if Settings.shared.showWindow { showWindow() }
            Updater.shared.checkIfDue()
        }
        if Settings.shared.showSplash { Windows.showSplash(then: start) } else { start() }
    }

    /// Shows the main window when the app is opened again.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showWindow()
        return false
    }

    /// Opens the main window.
    private func showWindow() {
        Windows.show("main", title: "TMBackupVerify", MenuView(model: model))
    }
}
