import BackupCore
import SwiftUI

@main
struct BackupVerifyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra {
            MenuView(model: delegate.model)
        } label: {
            StatusIcon(model: delegate.model)
        }
        .menuBarExtraStyle(.window)
    }
}

private struct StatusIcon: View {
    @ObservedObject var model: Model

    var body: some View {
        Image(systemName: model.needsAttention
              ? "exclamationmark.triangle.fill" : "externaldrive.badge.checkmark")
    }
}

/// macOS blendet Menüleisten-Symbole aus, wenn der Platz nicht reicht (Notch).
/// Deshalb zeigt die App beim Start und beim erneuten Öffnen auch ein Fenster.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = Model()
    private var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        showWindow()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showWindow()
        return false
    }

    private func showWindow() {
        if window == nil {
            let window = NSWindow(contentViewController: NSHostingController(rootView: MenuView(model: model)))
            window.title = "BackupVerify"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.center()
            self.window = window
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}
