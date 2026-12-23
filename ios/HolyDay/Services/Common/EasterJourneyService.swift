//
//  EasterJourneyService.swift
//  HolyDay
//

import Foundation
import Observation
import SwiftData

/// Parcours de Pâques : saison en cours et étapes déjà vécues.
///
/// Même principe que `PrayerRecordService` : aucune série, aucun retard. Les huit étapes sont
/// toujours ouvertes, dans n'importe quel ordre, et une étape passée n'est jamais signalée comme
/// manquée. La progression est rangée par année pour que le parcours soit neuf à chaque Pâques.
@MainActor
@Observable
final class EasterJourneyService {
  static let shared = EasterJourneyService()

  private(set) var season: EasterSeason?
  private(set) var completed: Set<EasterStep> = []
  private(set) var hasSeenStory = false

  /// Réglage « Décor de Pâques ». Le parcours reste accessible quand il est coupé.
  var isDecorEnabled: Bool {
    didSet { defaults.set(isDecorEnabled, forKey: Self.decorKey) }
  }

  @ObservationIgnored private let defaults: UserDefaults
  // Année de la dernière saison vue : une prière commencée le dernier soir et enregistrée après
  // minuit doit rester rattachée au parcours en cours.
  @ObservationIgnored private var year: Int

  private static let decorKey = "holyday.easter.decorEnabled"

  init(defaults: UserDefaults = .standard, now: Date = .now) {
    self.defaults = defaults
    isDecorEnabled = defaults.object(forKey: Self.decorKey) as? Bool ?? true
    year = EasterSeason.calendar.component(.year, from: now)
    refresh(now: now)
  }

  // MARK: - Saison

  /// À appeler au retour au premier plan et au changement de jour.
  func refresh(now: Date = .now) {
    #if DEBUG
      let date = simulatedDate ?? now
    #else
      let date = now
    #endif
    // Captures App Store : l'accueil doit rester le même quelle que soit la date du run.
    let current = ScreenshotMode.isActive ? nil : EasterSeason(on: date)
    if let current { year = current.year }
    if season != current { season = current }
    loadProgress()
  }

  /// Décor à appliquer à l'accueil, `nil` hors saison ou si l'utilisateur l'a coupé.
  var decor: EasterDecor? { isDecorEnabled ? season?.decor : nil }

  // MARK: - Progression

  func isCompleted(_ step: EasterStep) -> Bool { completed.contains(step) }

  /// Étape où reprendre : la première non vécue après la plus avancée. Une étape sautée n'est donc
  /// pas réclamée ; elle est seulement proposée une fois arrivé au bout. Le dimanche de Pâques ne
  /// compte pas comme avancée : l'ouvrir en avance ne doit pas déplacer la reprise.
  var currentStep: EasterStep? {
    let steps = EasterStep.allCases
    let next = steps.lastIndex { $0 != .risen && completed.contains($0) }.map { $0 + 1 } ?? 0
    return steps[next...].first { !completed.contains($0) }
      ?? steps.first { !completed.contains($0) }
  }

  /// Étape proposée depuis l'accueil. Le jour de Pâques, la résurrection passe devant pour tout le
  /// monde, même parcours inachevé ; la semaine suivante, tant qu'elle n'a pas été ouverte.
  var homeStep: EasterStep {
    if let season, season.isEasterReached,
      season.dayOffset == 0 || !completed.contains(.risen)
    {
      return .risen
    }
    return currentStep ?? .risen
  }

  func markCompleted(_ step: EasterStep) {
    completed.insert(step)
    defaults.set(completed.map(\.rawValue).sorted(), forKey: key("completed"))
  }

  func markStorySeen() {
    hasSeenStory = true
    defaults.set(true, forKey: key("storySeen"))
  }

  /// Termine une étape. `prayer` vide = prière silencieuse : rien n'est écrit dans le journal, mais
  /// le jour compte comme prié (sinon l'app rappellerait de prier à quelqu'un qui vient de le faire).
  func complete(_ step: EasterStep, prayer: String = "", in context: ModelContext) {
    let trimmed = prayer.trimmingCharacters(in: .whitespacesAndNewlines)
    if !trimmed.isEmpty {
      let entry = PrayerEntry(
        stepTitle: step.title,
        stepIcon: step.journalIcon,
        stepColorName: step.journalColorName,
        text: trimmed,
        verseReference: step.sourcedVerseReference
      )
      entry.journeyStepID = journeyStepID(for: step)
      context.insert(entry)
    }
    markCompleted(step)
    PrayerRecordService.shared.recordPrayer()
    WidgetSyncService.sync()
    NotificationService.shared.refreshScheduledReminders()
  }

  func journeyStepID(for step: EasterStep) -> String { "\(journeyIDPrefix)\(step.rawValue)" }

  /// Préfixe des prières du parcours de l'année en cours.
  var journeyIDPrefix: String { "easter.\(year)." }

  func reset() {
    defaults.removeObject(forKey: key("completed"))
    defaults.removeObject(forKey: key("storySeen"))
    loadProgress()
  }

  // MARK: - Helpers

  private func key(_ name: String) -> String { "holyday.easter.\(year).\(name)" }

  private func loadProgress() {
    let stored = defaults.stringArray(forKey: key("completed")) ?? []
    completed = Set(stored.compactMap(EasterStep.init(rawValue:)))
    hasSeenStory = defaults.bool(forKey: key("storySeen"))
  }

  #if DEBUG
    /// Écart à Pâques simulé depuis le menu Debug, le temps de la session.
    @ObservationIgnored var simulatedDayOffset: Int? {
      didSet { refresh() }
    }

    private var simulatedDate: Date? {
      guard let simulatedDayOffset else { return nil }
      let calendar = EasterSeason.calendar
      return EasterSeason.easterSunday(year: calendar.component(.year, from: .now))
        .flatMap { calendar.date(byAdding: .day, value: simulatedDayOffset, to: $0) }
    }
  #endif
}
