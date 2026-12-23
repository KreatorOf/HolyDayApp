//
//  EasterStep.swift
//  HolyDay
//

import Foundation

/// Les huit étapes du parcours de Pâques, dans l'ordre du récit des Évangiles.
///
/// La `rawValue` est persistée (progression, `PrayerEntry.journeyStepID`) : ne pas la renommer.
/// `nonisolated` : sert de valeur de navigation, donc sa conformité `Hashable` ne doit pas être
/// isolée au main actor.
nonisolated enum EasterStep: String, CaseIterable, Identifiable, Sendable {
  case entry
  case temple
  case greatest
  case perfume
  case garden
  case cross
  case silence
  case risen

  var id: String { rawValue }

  // MARK: - Textes

  var title: String { text("title") }
  var subtitle: String { text("subtitle") }
  /// Passage à lire (ex. « Luc 22:39-46 »).
  var passage: String { text("passage") }
  /// Extrait cité à l'écran.
  var verse: String { text("verse") }
  /// Référence exacte de l'extrait, distincte du passage complet.
  var verseReference: String { text("reference") }
  var meditation: String { text("meditation") }
  var question: String { text("question") }
  var gesture: String { text("gesture") }

  /// Référence suivie du sigle de traduction, comme pour les versets de `VerseService`.
  var sourcedVerseReference: String {
    "\(verseReference) (\(String(localized: "easter.translation")))"
  }

  // Clé construite à l'exécution : Xcode ne peut pas l'extraire, d'où `extractionState: manual`
  // sur les clés `easter.step.*` du String Catalog.
  private func text(_ field: String) -> String {
    String(localized: String.LocalizationValue("easter.step.\(rawValue).\(field)"))
  }

  // MARK: - Lecture du passage

  /// Passage complet sur YouVersion : l'app n'embarque que des versets isolés, pas les chapitres.
  /// Les identifiants suivent les traductions de l'app (93 = LSG, 3034 = BSB).
  var readingURL: URL? {
    let version = AppLanguage.isFrench ? "93" : "3034"
    return URL(string: "https://www.bible.com/bible/\(version)/\(passageCode)")
  }

  private var passageCode: String {
    switch self {
    case .entry: "MAT.21.1-11"
    case .temple: "MRK.11.15-17"
    case .greatest: "MRK.12.28-34"
    case .perfume: "MRK.14.3-9"
    case .garden: "LUK.22.39-46"
    case .cross: "JHN.19.16-30"
    case .silence: "LUK.23.50-56"
    case .risen: "LUK.24.1-12"
    }
  }

  // MARK: - Journal

  var journalIcon: String {
    switch self {
    case .entry: "leaf"
    case .temple: "building.columns"
    case .greatest: "heart"
    case .perfume: "drop"
    case .garden: "moon.stars"
    case .cross: "sunset"
    case .silence: "hourglass"
    case .risen: "sunrise"
    }
  }

  /// Jamais `supplicationGreen` : le journal y rattache le bouton « prière exaucée ».
  var journalColorName: String {
    switch self {
    case .entry, .temple, .risen: "thanksgivingGold"
    case .greatest, .perfume: "confessionBlue"
    case .garden, .cross, .silence: "adorationPurple"
    }
  }
}
