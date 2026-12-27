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

    func applicationDidFinishLaunching(_ notification: Notification) {
        let start = { @MainActor [self] in
            if Settings.shared.showWindow { showWindow() }
            Updater.shared.checkIfDue()
        }
        if Settings.shared.showSplash { Windows.showSplash(then: start) } else { start() }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showWindow()
        return false
    }

    private func showWindow() {
        Windows.show("main", title: "BackupVerify", MenuView(model: model))
    }
}
