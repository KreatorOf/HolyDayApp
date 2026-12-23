import XCTest

@testable import HolyDay

@MainActor
final class EasterJourneyServiceTests: XCTestCase {

  private func makeDefaults() throws -> UserDefaults {
    try XCTUnwrap(UserDefaults(suiteName: "test.easter.\(UUID().uuidString)"))
  }

  private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12) throws -> Date {
    try XCTUnwrap(
      EasterSeason.calendar.date(
        from: DateComponents(year: year, month: month, day: day, hour: hour)))
  }

  private func makeService(_ month: Int, _ day: Int) throws -> EasterJourneyService {
    EasterJourneyService(defaults: try makeDefaults(), now: try date(2027, month, day))
  }

  // MARK: - Dates

  func test_easterSunday_matchesKnownDates() throws {
    let known = [(2025, 4, 20), (2026, 4, 5), (2027, 3, 28), (2028, 4, 16), (2038, 4, 25)]
    for (year, month, day) in known {
      XCTAssertEqual(
        EasterSeason.easterSunday(year: year), try date(year, month, day, hour: 0), "\(year)")
    }
  }

  func test_season2027_runsFromMarch21ToApril4Included() throws {
    XCTAssertNil(EasterSeason(on: try date(2027, 3, 20, hour: 23)))
    XCTAssertNotNil(EasterSeason(on: try date(2027, 3, 21, hour: 0)))
    XCTAssertNotNil(EasterSeason(on: try date(2027, 4, 4, hour: 23)))
    XCTAssertNil(EasterSeason(on: try date(2027, 4, 5, hour: 0)))
  }

  func test_decor_followsTheDate() throws {
    let expected: [(Int, Int, EasterDecor)] = [
      (3, 21, .day), (3, 24, .day), (3, 25, .dusk), (3, 26, .cross), (3, 27, .silence),
      (3, 28, .dawn), (4, 4, .dawn),
    ]
    for (month, day, decor) in expected {
      XCTAssertEqual(EasterSeason(on: try date(2027, month, day))?.decor, decor, "\(day)/\(month)")
    }
  }

  // MARK: - Reprise

  func test_currentStep_startsAtFirstStep() throws {
    XCTAssertEqual(try makeService(3, 25).currentStep, .entry)
  }

  func test_currentStep_doesNotClaimSkippedSteps() throws {
    let service = try makeService(3, 25)
    service.markCompleted(.entry)
    service.markCompleted(.perfume)
    XCTAssertEqual(service.currentStep, .garden)
  }

  func test_currentStep_ignoresSundayOpenedInAdvance() throws {
    let service = try makeService(3, 23)
    service.markCompleted(.entry)
    service.markCompleted(.risen)
    XCTAssertEqual(service.currentStep, .temple)
  }

  func test_currentStep_isNilWhenJourneyIsComplete() throws {
    let service = try makeService(3, 29)
    for step in EasterStep.allCases { service.markCompleted(step) }
    XCTAssertNil(service.currentStep)
    XCTAssertEqual(service.homeStep, .risen)
  }

  func test_homeStep_followsThePersonBeforeEaster() throws {
    let service = try makeService(3, 26)
    service.markCompleted(.temple)
    XCTAssertEqual(service.homeStep, .greatest)
  }

  func test_homeStep_isRisenOnEasterDayEvenOnceOpened() throws {
    let service = try makeService(3, 28)
    XCTAssertEqual(service.homeStep, .risen)
    service.markCompleted(.risen)
    XCTAssertEqual(service.homeStep, .risen)
  }

  func test_homeStep_resumesJourneyDuringTheWeekAfter() throws {
    let service = try makeService(3, 30)
    service.markCompleted(.temple)
    XCTAssertEqual(service.homeStep, .risen)
    service.markCompleted(.risen)
    XCTAssertEqual(service.homeStep, .greatest)
  }

  // MARK: - Persistance

  func test_progress_survivesRelaunchAndRestartsNextYear() throws {
    let defaults = try makeDefaults()
    let service = EasterJourneyService(defaults: defaults, now: try date(2027, 3, 25))
    service.markCompleted(.entry)
    service.markStorySeen()

    let relaunched = EasterJourneyService(defaults: defaults, now: try date(2027, 3, 26))
    XCTAssertEqual(relaunched.completed, [.entry])
    XCTAssertTrue(relaunched.hasSeenStory)

    let nextYear = EasterJourneyService(defaults: defaults, now: try date(2028, 4, 10))
    XCTAssertTrue(nextYear.completed.isEmpty)
    XCTAssertFalse(nextYear.hasSeenStory)
  }

  func test_decorSetting_hidesDecorButKeepsJourney() throws {
    let service = try makeService(3, 25)
    XCTAssertEqual(service.decor, .dusk)
    service.isDecorEnabled = false
    XCTAssertNil(service.decor)
    XCTAssertNotNil(service.season)
  }

  // MARK: - Contenu

  // Les clés d'étape sont construites à l'exécution : une faute de frappe afficherait la clé brute.
  func test_everyStepHasItsTexts() {
    for step in EasterStep.allCases {
      var texts = [step.title, step.subtitle, step.passage]
      if step != .silence { texts += [step.verse, step.verseReference] }
      if step != .silence, step != .risen {
        texts += [step.meditation, step.question, step.gesture]
      }
      XCTAssertFalse(texts.contains { $0.hasPrefix("easter.step.") }, step.rawValue)
      XCTAssertNotNil(step.readingURL)
    }
  }
}
