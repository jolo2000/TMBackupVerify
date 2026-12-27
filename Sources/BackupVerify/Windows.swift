import AppKit
import BackupCore
import SwiftUI

/// Die App hat kein Menü oben links, deshalb verwaltet sie ihre Fenster selbst.
@MainActor
enum Windows {
    private static var open: [String: NSWindow] = [:]
    private static var splash: NSWindow?

    static func show<V: View>(_ id: String, title: String, _ view: @autoclosure () -> V) {
        if open[id] == nil {
            let controller = NSHostingController(rootView: view())
            let window = NSWindow(contentViewController: controller)
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            // Erst die Größe setzen, sonst sitzt das Fenster nicht in der Mitte.
            window.setContentSize(controller.view.fittingSize)
            window.center()
            open[id] = window
        }
        open[id]?.title = title
        NSApp.activate(ignoringOtherApps: true)
        open[id]?.makeKeyAndOrderFront(nil)
    }

    static func about() { show("about", title: tr("Über BackupVerify", "About BackupVerify"), AboutView()) }
    static func help() { show("help", title: tr("BackupVerify Hilfe", "BackupVerify Help"), HelpView()) }
    static func settings() { show("settings", title: tr("Einstellungen", "Settings"), SettingsView()) }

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
