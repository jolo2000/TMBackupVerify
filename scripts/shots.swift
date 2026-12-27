// Rendert die Fenster mit BEISPIELDATEN als Bilder, ohne echte Daten zu zeigen.
// Wird von make-video.sh zusammen mit den Ansichten der App übersetzt.
import AppKit
import BackupCore
import SwiftUI

@MainActor
func save<V: View>(_ view: V, title: String, to path: String) {
    let window = NSWindow(contentViewController: NSHostingController(rootView: view))
    window.title = title
    window.styleMask = [.titled, .closable]
    window.appearance = NSAppearance(named: .darkAqua)
    window.setFrameOrigin(NSPoint(x: -3000, y: -3000))
    window.orderFrontRegardless()
    RunLoop.main.run(until: Date() + 0.5)
    let frame = window.contentView!.superview!
    let rep = frame.bitmapImageRepForCachingDisplay(in: frame.bounds)!
    frame.cacheDisplay(in: frame.bounds, to: rep)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
    window.orderOut(nil)
}

@main
struct Shots {
    @MainActor
    static func main() {
        let out = CommandLine.arguments[1]
        NSApplication.shared.setActivationPolicy(.accessory)
        NSApp.applicationIconImage = NSImage(contentsOfFile: "docs/icon.png")

        func shot(_ name: String, destination: Destination?, configure: (Model) -> Void = { _ in }) {
            let model = Model()
            model.problem = nil
            model.destinations = destination.map { [$0] } ?? []
            configure(model)
            save(MenuView(model: model), title: "BackupVerify", to: "\(out)/\(name).png")
        }
        let today = Destination(name: "Backup-Platte", lastBackup: Date(), usesAFP: false)

        shot("ok", destination: today)
        shot("alt", destination: Destination(name: "Backup-Platte",
             lastBackup: Date() - 9 * 86_400, usesAFP: false))
        shot("afp", destination: Destination(name: "Netzlaufwerk", lastBackup: Date(), usesAFP: true))
        shot("laeuft", destination: today) {
            $0.checking = true
            $0.progress = "Datei 7 von höchstens 20: Reiseplan.pdf"
        }
        shot("ergebnis", destination: today) {
            var report = RestoreCheck.Report()
            report.verified = (1...20).map { "\($0)" }
            report.skipped = (1...5).map { "\($0)" }
            $0.report = report
        }
        shot("zugriff", destination: nil) {
            $0.problem = "Time-Machine-Status nicht lesbar. Gib der App vollen Festplattenzugriff und starte sie neu."
        }
        save(AboutView(), title: "Über BackupVerify", to: "\(out)/about.png")
    }
}
