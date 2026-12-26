import Foundation

/// Text in the language of the app. The keys are the Turkish texts, and Localizable.xcstrings has the English ones.
func localized(_ key: String, _ arguments: CVarArg...) -> String {
    let format = NSLocalizedString(key, comment: "")
    return arguments.isEmpty ? format : String(format: format, arguments: arguments)
}

extension Locale {
    /// Turkish or English: the language that the app is shown in, which can differ from the region of the Mac.
    static let app = Locale(identifier: Bundle.main.preferredLocalizations.first == "en" ? "en_GB" : "tr_TR")
}
