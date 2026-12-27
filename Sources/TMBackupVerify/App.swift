import BackupCore
import SwiftUI

@main
struct TMBackupVerifyApp: App {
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

/// macOS hides menu bar icons when there is not enough room (notch).
/// So the app also shows a window at launch and when opened again.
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
        Windows.show("main", title: "TMBackupVerify", MenuView(model: model))
    }
}
