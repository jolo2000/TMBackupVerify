import BackupCore
import SwiftUI

struct MenuView: View {
    @ObservedObject var model: Model

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("BackupVerify").font(.headline)

            if let problem = model.problem {
                Text(problem).foregroundStyle(.red)
                Button("Systemeinstellungen öffnen") { model.openPrivacySettings() }
            } else if model.destinations.isEmpty {
                Text("Kein Time-Machine-Ziel eingerichtet.")
            }

            ForEach(model.destinations, id: \.name) { destination in
                VStack(alignment: .leading, spacing: 2) {
                    Text(destination.name).bold()
                    Text(description(model.health(destination)))
                    if destination.usesAFP {
                        Text("Nutzt AFP: Ab macOS 27 sind Backups auf dieses Ziel nicht mehr möglich.")
                            .foregroundStyle(.orange)
                    }
                }
            }

            Divider()

            if model.checking {
                ProgressView()
                Text(model.progress).lineLimit(2).truncationMode(.middle)
                Button("Abbrechen") { model.cancelRestoreCheck() }
            } else {
                Button("Wiederherstellung testen …") { model.startRestoreCheck() }
            }
            if let message = model.checkMessage {
                Text(message).foregroundStyle(.red).textSelection(.enabled)
            }
            if let report = model.report {
                Text("\(report.verified.count) in Ordnung, \(report.failed.count) fehlerhaft, \(report.skipped.count) übersprungen")
                if report.verified.isEmpty && report.failed.isEmpty {
                    Text("Nichts vergleichbar: Der Test sagt nichts aus.").foregroundStyle(.orange)
                }
                if report.cancelled {
                    Text("Abgebrochen: Der Test ist unvollständig.").foregroundStyle(.orange)
                }
                ForEach(report.failed.prefix(5), id: \.self) { Text($0).foregroundStyle(.red) }
            }

            Divider()
            HStack {
                Button("Aktualisieren") { model.refresh() }
                Button("Über …") { AboutWindow.show() }
                Spacer()
                Button("Beenden") { NSApp.terminate(nil) }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .frame(width: 320)
    }

    private func description(_ health: Health) -> String {
        switch health {
        case .ok(let days): "✅ Letztes Backup \(age(days))"
        case .stale(let days): "⚠️ Letztes Backup \(age(days))"
        case .never: "⚠️ Noch kein Backup gefunden"
        }
    }

    private func age(_ days: Int) -> String {
        switch days {
        case 0: "in den letzten 24 Stunden"
        case 1: "vor 1 Tag"
        default: "vor \(days) Tagen"
        }
    }
}
