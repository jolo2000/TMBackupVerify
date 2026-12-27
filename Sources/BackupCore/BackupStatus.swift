//
//  Name:     BackupStatus.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// Time Machine destinations and how old the last backup is.

import Foundation

/// A Time Machine destination as stored in the system preferences.
public struct Destination: Equatable, Sendable {
    public let name: String
    public let lastBackup: Date?
    /// Does the destination use the old AFP protocol? macOS 27 drops it.
    public let usesAFP: Bool

    /// Creates a destination from already known values.
    public init(name: String, lastBackup: Date?, usesAFP: Bool) {
        self.name = name
        self.lastBackup = lastBackup
        self.usesAFP = usesAFP
    }
}

/// How the age of the last backup is rated.
public enum Health: Equatable, Sendable {
    case ok(daysOld: Int)
    case stale(daysOld: Int)
    case never

    /// `maxDays`: how many full days old the last backup may be.
    public static func of(lastBackup: Date?, now: Date, maxDays: Int) -> Health {
        guard let lastBackup else { return .never }
        let days = max(0, Int(now.timeIntervalSince(lastBackup) / 86_400))
        return days > maxDays ? .stale(daysOld: days) : .ok(daysOld: days)
    }
}

/// Access to the system's Time Machine preferences file.
public enum TimeMachinePreferences {
    public static let path = "/Library/Preferences/com.apple.TimeMachine.plist"

    /// Reads the destinations from the contents of the preferences file.
    /// Apple does not document this format, so it may change.
    public static func destinations(from data: Data) throws -> [Destination] {
        let plist = try PropertyListSerialization.propertyList(from: data, format: nil)
        guard let root = plist as? [String: Any],
              let entries = root["Destinations"] as? [[String: Any]]
        else { return [] }

        return entries.map { entry in
            let url = entry["NetworkURL"] as? String
            return Destination(
                name: entry["LastKnownVolumeName"] as? String ?? tr("Unbenanntes Ziel", "Unnamed destination"),
                lastBackup: (entry["SnapshotDates"] as? [Date])?.max(),
                usesAFP: url?.lowercased().hasPrefix("afp:") ?? false
            )
        }
    }
}
