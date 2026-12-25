import XCTest

@testable import HolyDay

@MainActor
final class PrayerHistoryViewTests: XCTestCase {
  func test_monthInsightText_french_agreesWithDayCount() throws {
    XCTAssertEqual(try monthInsight(1, language: "fr"), "1 jour prié")
    XCTAssertEqual(try monthInsight(2, language: "fr"), "2 jours priés")
  }

  func test_monthInsightText_english_agreesWithDayCount() throws {
    XCTAssertEqual(try monthInsight(1, language: "en"), "1 day prayed")
    XCTAssertEqual(try monthInsight(2, language: "en"), "2 days prayed")
  }

  // MARK: - Helpers

  private func monthInsight(_ dayCount: Int, language: String) throws -> String {
    let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
    return PrayerHistoryView.monthInsightText(
      dayCount: dayCount,
      bundle: try XCTUnwrap(Bundle(path: path)),
      locale: Locale(identifier: language))
  }
}
