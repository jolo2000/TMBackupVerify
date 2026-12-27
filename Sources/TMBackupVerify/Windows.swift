//
//  Name:     Windows.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// Creates and shows the app's windows.

import AppKit
import BackupCore
import SwiftUI

/// The app has no main menu, so it manages its windows itself.
@MainActor
enum Windows {
    private static var open: [String: NSWindow] = [:]
    private static var splash: NSWindow?

    /// Shows the window with the given id, creating it on first use.
    static func show<V: View>(_ id: String, title: String, _ view: @autoclosure () -> V) {
        if open[id] == nil {
            let controller = NSHostingController(rootView: view())
            let window = NSWindow(contentViewController: controller)
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            // Set the size first, otherwise the window is not centered.
            window.setContentSize(controller.view.fittingSize)
            window.center()
            open[id] = window
        }
        open[id]?.title = title
        NSApp.activate(ignoringOtherApps: true)
        open[id]?.makeKeyAndOrderFront(nil)
    }

    /// Opens the About window.
    static func about() { show("about", title: tr("Über TMBackupVerify", "About TMBackupVerify"), AboutView()) }
    /// Opens the help window.
    static func help() { show("help", title: tr("TMBackupVerify Hilfe", "TMBackupVerify Help"), HelpView()) }
    /// Opens the settings window.
    static func settings() { show("settings", title: tr("Einstellungen", "Settings"), SettingsView()) }

    /// Shows the splash screen for a moment, then calls `next`.
    static func showSplash(then next: @escaping @MainActor () -> Void) {
        let window = NSWindow(contentViewController: NSHostingController(rootView: SplashView()))
        window.styleMask = [.borderless]
        window.isOpaque = false
        window.backgroundColor = .clear
        window.level = .floating
        window.isReleasedWhenClosed = false
        window.setContentSize(NSSize(width: 360, height: 290))
        window.center()
        window.orderFrontRegardless()
        splash = window
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            splash?.orderOut(nil)
            splash = nil
            next()
        }
    }
}
