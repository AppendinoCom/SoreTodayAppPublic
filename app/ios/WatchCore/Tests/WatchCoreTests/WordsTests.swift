import XCTest

@testable import WatchCore

/// The test bundle holds no `Words.json`, so the texts themselves are
/// English here; `app/test/l10n` checks the other languages' tables.
final class WordsTests: XCTestCase {
  func testTextsWithValuesAndCounts() {
    let words = Words("en")
    XCTAssertEqual(words.nextIs(name: "Row"), "Next: Row")
    XCTAssertEqual(words.of(index: "2", count: "4"), "2 of 4")
    XCTAssertEqual(words.setCount(1), "1 set")
    XCTAssertEqual(words.setCount(3), "3 sets")
    XCTAssertEqual(words.beats, "BPM")
  }

  func testALanguageWithoutTextsIsEnglish() {
    XCTAssertEqual(Words("xx").language, "en")
    XCTAssertEqual(Words("xx").done, "Done")
  }

  func testTheDevicesFirstLanguageTheAppSpeaks() {
    let table: Set<String> = ["de", "pt", "zh"]
    XCTAssertEqual(Words.spoken(of: ["de-AT", "en"], table: table), "de")
    XCTAssertEqual(Words.spoken(of: ["da-DK", "pt-PT"], table: table), "pt")
    XCTAssertEqual(Words.spoken(of: ["en-GB", "de"], table: table), "en")
    XCTAssertEqual(Words.spoken(of: ["zh-Hans-CN"], table: table), "zh")
    XCTAssertEqual(Words.spoken(of: ["zh-Hant-TW", "de"], table: table), "de")
    XCTAssertEqual(Words.spoken(of: ["da"], table: table), "en")
  }

  func testPluralFormsOfHindi() {
    XCTAssertEqual([0, 1, 2].map { Words.pluralForm($0, in: "hi") }, ["one", "one", "other"])
  }

  func testPluralForms() {
    func forms(_ language: String, _ counts: [Int]) -> [String] {
      counts.map { Words.pluralForm($0, in: language) }
    }
    XCTAssertEqual(forms("de", [0, 1, 2]), ["other", "one", "other"])
    XCTAssertEqual(forms("fr", [0, 1, 2]), ["one", "one", "other"])
    XCTAssertEqual(forms("sk", [1, 2, 4, 5, 22]), ["one", "few", "few", "other", "other"])
    XCTAssertEqual(
      forms("pl", [1, 2, 5, 12, 21, 22]), ["one", "few", "many", "many", "many", "few"])
    XCTAssertEqual(
      forms("ru", [1, 2, 5, 11, 21, 22]), ["one", "few", "many", "many", "one", "few"])
    XCTAssertEqual(forms("ja", [1, 5]), ["other", "other"])
  }

  func testThePhonesLanguageComesWithItsState() {
    XCTAssertEqual(PhoneState.decode(#"{"v":1,"language":"de"}"#)?.language, "de")
    XCTAssertEqual(PhoneState.decode(#"{"v":1}"#)?.language, nil)
  }
}
