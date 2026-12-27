import Foundation

/// Zwei Sprachen ohne Übersetzungsdateien: Jeder Text steht in beiden Fassungen im Code.
public enum AppLanguage: String, CaseIterable, Sendable {
    case system, de, en

    /// Schlüssel in den Einstellungen.
    public static let key = "language"
    /// Gilt, solange der Nutzer nichts gewählt hat.
    public static let standard = AppLanguage.en

    /// Aus der Wahl des Nutzers oder, bei „system“, aus den Systemsprachen.
    public static func resolve(_ choice: AppLanguage, preferred: [String]) -> AppLanguage {
        if choice != .system { return choice }
        return preferred.first?.hasPrefix("de") == true ? .de : .en
    }

    public static var current: AppLanguage {
        let choice = UserDefaults.standard.string(forKey: key).flatMap(AppLanguage.init) ?? standard
        return resolve(choice, preferred: Locale.preferredLanguages)
    }
}

public func tr(_ de: String, _ en: String) -> String {
    AppLanguage.current == .de ? de : en
}
