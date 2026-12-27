//
//  Name:     shots.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// Renders the windows with EXAMPLE DATA as images, without showing real data.
// Compiled by make-video.sh together with the app's views.

import AppKit
import BackupCore
import SwiftUI

/// Renders a view in a window off screen and writes it as a PNG file.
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

/// Entry point of the render tool.
@main
struct Shots {
    /// Renders every state of the app with example data into the given folder.
    @MainActor
    static func main() {
        let out = CommandLine.arguments[1]
        NSApplication.shared.setActivationPolicy(.accessory)
        NSApp.applicationIconImage = NSImage(contentsOfFile: "docs/icon.png")

        /// Renders the main panel in one state.
        func shot(_ name: String, destination: Destination?, configure: (Model) -> Void = { _ in }) {
            let model = Model()
            model.problem = nil
            model.destinations = destination.map { [$0] } ?? []
            configure(model)
            save(MenuView(model: model), title: "TMBackupVerify", to: "\(out)/\(name).png")
        }
        let today = Destination(name: "Backup Disk", lastBackup: Date(), usesAFP: false)

        shot("ok", destination: today)
        shot("stale", destination: Destination(name: "Backup Disk",
             lastBackup: Date() - 9 * 86_400, usesAFP: false))
        shot("afp", destination: Destination(name: "Network Drive", lastBackup: Date(), usesAFP: true))
        shot("running", destination: today) {
            $0.checking = true
            $0.progress = "File 7 of at most 20: TravelPlan.pdf"
        }
        shot("result", destination: today) {
            var report = RestoreCheck.Report()
            report.verified = (1...20).map { "\($0)" }
            report.skipped = (1...5).map { "\($0)" }
            $0.report = report
        }
        shot("access", destination: nil) {
            $0.problem = "Cannot read the Time Machine status. Give the app Full Disk Access and restart it."
        }
        save(SettingsView(), title: "Settings", to: "\(out)/settings.png")
        save(AboutView(), title: "About TMBackupVerify", to: "\(out)/about.png")
    }
}
