//
//  Name:     Localization.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// Choice of the interface language and the two-language text helper.

import Foundation

/// Two languages without string files: every text is written in both versions in the code.
public enum AppLanguage: String, CaseIterable, Sendable {
    case system, de, en

    /// Key in the user defaults.
    public static let key = "language"
    /// Applies until the user chooses something.
    public static let standard = AppLanguage.en

    /// From the user's choice or, for `system`, from the preferred system languages.
    public static func resolve(_ choice: AppLanguage, preferred: [String]) -> AppLanguage {
        if choice != .system { return choice }
        return preferred.first?.hasPrefix("de") == true ? .de : .en
    }

    /// The language that is in effect right now.
    public static var current: AppLanguage {
        let choice = UserDefaults.standard.string(forKey: key).flatMap(AppLanguage.init) ?? standard
        return resolve(choice, preferred: Locale.preferredLanguages)
    }
}

/// Returns the German or the English text, depending on the chosen language.
public func tr(_ de: String, _ en: String) -> String {
    AppLanguage.current == .de ? de : en
}
