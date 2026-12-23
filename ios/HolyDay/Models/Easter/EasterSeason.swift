//
//  EasterSeason.swift
//  HolyDay
//

import Foundation

/// Temps de la Pâque pour une année : du dimanche des Rameaux au dimanche qui suit Pâques, inclus.
/// En 2027 : du 21 mars au 4 avril.
nonisolated struct EasterSeason: Equatable, Sendable {
  let year: Int
  /// Jours écoulés depuis le dimanche de Pâques (négatif avant, 0 le jour même).
  let dayOffset: Int

  /// Décor de l'accueil. Il suit la date ; le parcours, lui, suit la personne.
  var decor: EasterDecor {
    switch dayOffset {
    case ..<(-3): .day
    case -3: .dusk
    case -2: .cross
    case -1: .silence
    default: .dawn
    }
  }

  var isEasterReached: Bool { dayOffset >= 0 }

  /// `nil` hors du temps de la Pâque.
  init?(on date: Date, calendar: Calendar = EasterSeason.calendar) {
    let year = calendar.component(.year, from: date)
    guard let easter = Self.easterSunday(year: year, calendar: calendar),
      let offset = calendar.dateComponents(
        [.day], from: easter, to: calendar.startOfDay(for: date)
      ).day,
      (-7...7).contains(offset)
    else { return nil }
    self.year = year
    self.dayOffset = offset
  }

  /// Grégorien explicite : `Calendar.current` peut être bouddhiste ou japonais sur l'appareil, et
  /// l'année y serait fausse.
  static var calendar: Calendar { Calendar(identifier: .gregorian) }

  /// Date de Pâques des Églises d'Occident (algorithme de Meeus/Jones/Butcher).
  static func easterSunday(year: Int, calendar: Calendar = EasterSeason.calendar) -> Date? {
    let golden = year % 19
    let century = year / 100
    let yearOfCentury = year % 100
    let correction = (century - (century + 8) / 25 + 1) / 3
    let epact = (19 * golden + century - century / 4 - correction + 15) % 30
    let weekday =
      (32 + 2 * (century % 4) + 2 * (yearOfCentury / 4) - epact - yearOfCentury % 4) % 7
    let shift = (golden + 11 * epact + 22 * weekday) / 451
    let total = epact + weekday - 7 * shift + 114
    return calendar.date(
      from: DateComponents(year: year, month: total / 31, day: total % 31 + 1))
  }
}

/// Ambiances de l'accueil pendant le temps de la Pâque.
nonisolated enum EasterDecor: Sendable {
  case day
  case dusk
  case cross
  case silence
  case dawn
}
