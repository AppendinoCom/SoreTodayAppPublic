import Foundation

/// The texts of the watch, its widgets and the lock screen in one
/// language. `Words.now.done` is the text for the language the phone app
/// is shown in; its state brings it (`language`, docs/watch/protocol.md).
/// The texts themselves are in `WordsTexts.swift` and `Words.json`, both
/// generated from the app's ARB files.
///
/// Standalone: the watch app, its widgets, the phone app and its Live
/// Activity all compile this file.
public struct Words: Equatable {
  /// The language's code, `en` or one that `Words.json` holds.
  public let language: String

  /// The texts in [language]; the kept language without one, and in what
  /// the app does not speak English.
  public init(_ language: String? = nil) {
    guard let language else {
      self = Self.now
      return
    }
    self.init(known: language)
  }

  private init(known language: String) {
    self.language = Self.table[language] == nil ? "en" : language
  }

  /// In the language the phone app is shown in; before it has said so, in
  /// the first of the device's languages the app speaks.
  public static var now: Words {
    if let kept = store?.string(forKey: key) { return Words(known: kept) }
    return Words(known: spoken(of: Locale.preferredLanguages, table: Set(table.keys)))
  }

  /// Keeps the language the phone sent; whether it changed. An older
  /// phone sends none, which changes nothing.
  @discardableResult
  public static func keep(_ language: String?) -> Bool {
    guard let language, store?.string(forKey: key) != language else { return false }
    store?.set(language, forKey: key)
    return true
  }

  /// The first of [preferred] (`de-AT`) that [table] holds, else English.
  /// Traditional Chinese is not the app's Chinese.
  static func spoken(of preferred: [String], table: Set<String>) -> String {
    for tag in preferred {
      let parts = tag.split(separator: "-").map(String.init)
      guard let code = parts.first else { continue }
      if code == "en" { return code }
      if code == "zh", parts.contains(where: { ["Hant", "TW", "HK", "MO"].contains($0) }) { continue }
      if table.contains(code) { return code }
    }
    return "en"
  }

  /// For numbers, dates and capitals in the language.
  public var locale: Locale {
    switch language {
    case "pt": return Locale(identifier: "pt_BR")
    // Chinese and Japanese share characters; the script picks the font.
    case "zh": return Locale(identifier: "zh-Hans")
    default: return Locale(identifier: language)
    }
  }

  /// [text] in capitals, as small labels are set.
  public func upper(_ text: String) -> String { text.uppercased(with: locale) }

  /// The workout's unit (`kg`, `lb`) as the language writes it.
  public func unit(_ unit: String) -> String {
    switch unit {
    case "kg": return unitKg
    case "lb": return unitLb
    default: return unit
    }
  }

  /// `BPM` on its own, beside a large figure.
  public var beats: String { upper(bpm(bpm: "").trimmingCharacters(in: .whitespaces)) }

  // MARK: What the generated texts call

  func text(_ key: String, _ english: String, _ values: [String: String] = [:]) -> String {
    var shown = Self.table[language]?[key] ?? english
    for (name, value) in values {
      shown = shown.replacingOccurrences(of: "{\(name)}", with: value)
    }
    return shown
  }

  func plural(_ key: String, _ count: Int, one: String, other: String) -> String {
    let forms = Self.table[language]
    let form = Self.pluralForm(count, in: language)
    let shown =
      forms?["\(key).=\(count)"] ?? forms?["\(key).\(form)"] ?? forms?["\(key).other"]
      ?? (count == 1 ? one : other)
    return shown.replacingOccurrences(of: "{count}", with: "\(count)")
  }

  /// The plural form of a whole number (Unicode CLDR).
  static func pluralForm(_ count: Int, in language: String) -> String {
    let last = count % 10
    let isTeen = (11...14).contains(count % 100)
    switch language {
    case "ja", "ko", "zh": return "other"
    case "fr", "pt", "hi": return count <= 1 ? "one" : "other"
    case "cs", "sk":
      return count == 1 ? "one" : (2...4).contains(count) ? "few" : "other"
    case "pl":
      if count == 1 { return "one" }
      return (2...4).contains(last) && !isTeen ? "few" : "many"
    case "ru":
      if last == 1 && !isTeen { return "one" }
      return (2...4).contains(last) && !isTeen ? "few" : "many"
    default: return count == 1 ? "one" : "other"
    }
  }

  private static let key = "language"

  /// Shared with the widgets on the watch, the app's own on the phone.
  private static var store: UserDefaults? {
    #if os(watchOS)
      return UserDefaults(suiteName: "group.com.techcloud.soretoday")
    #else
      return .standard
    #endif
  }

  /// Every language but English, whose texts are in the code.
  private static let table: [String: [String: String]] = {
    guard let url = Bundle.main.url(forResource: "Words", withExtension: "json"),
      let data = try? Data(contentsOf: url),
      let table = try? JSONDecoder().decode([String: [String: String]].self, from: data)
    else { return [:] }
    return table
  }()
}
