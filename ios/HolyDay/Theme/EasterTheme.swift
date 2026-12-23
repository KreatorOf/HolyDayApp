//
//  EasterTheme.swift
//  HolyDay
//

import SwiftUI

// Couleurs du parcours de Pâques. Volontairement fixes, sans variante claire/sombre : chaque écran
// est une scène peinte dont la lumière raconte un moment (jour, nuit du jardin, aube). C'est la
// scène qui impose le mode clair ou sombre aux composants posés dessus, pas l'inverse.

enum EasterPalette {
  static let ink = color(0x1F1039)
  static let cream = color(0xFFF6E0)
  static let gold = color(0xFFD592)
  static let silver = color(0xEFE6FA)
  static let paper = color(0xFFFDF6)

  static func color(_ hex: UInt32) -> Color {
    Color(
      red: Double((hex >> 16) & 0xFF) / 255,
      green: Double((hex >> 8) & 0xFF) / 255,
      blue: Double(hex & 0xFF) / 255)
  }

  static func stops(_ values: [(Double, UInt32)]) -> [Gradient.Stop] {
    values.map { Gradient.Stop(color: color($0.1), location: $0.0) }
  }
}

// MARK: - Scène

/// Ciel natif + paysage vectoriel posé en bas. Le ciel n'est pas dans le SVG pour couvrir n'importe
/// quel format d'écran sans étirer le paysage.
struct EasterScene {
  let sky: [Gradient.Stop]
  let art: String
  /// Hauteur / largeur du dessin.
  let artRatio: CGFloat
  var hasStars = false
}

// MARK: - Accueil

struct EasterHomeStyle {
  let scene: EasterScene
  let scheme: ColorScheme
  let text: Color
  let prayFill: Color
  let prayText: Color
  /// Couleur du sol, sur laquelle repose la ligne du parcours.
  let ground: Color
  let groundText: Color
  let actionFill: Color
  let actionText: Color
}

extension EasterDecor {
  @MainActor var homeStyle: EasterHomeStyle {
    let color = EasterPalette.color
    let ratio: CGFloat = 344.0 / 390.0
    switch self {
    case .day:
      return EasterHomeStyle(
        scene: EasterScene(
          sky: EasterPalette.stops([(0, 0xFFF3CC), (0.45, 0xFFE3A0), (0.75, 0xF9C27E)]),
          art: "easterHomeDay", artRatio: ratio),
        scheme: .light, text: EasterPalette.ink,
        prayFill: EasterPalette.ink, prayText: EasterPalette.cream,
        ground: color(0x6A3458), groundText: EasterPalette.cream,
        actionFill: color(0xFFE3A0), actionText: EasterPalette.ink)
    case .dusk:
      return EasterHomeStyle(
        scene: EasterScene(
          sky: EasterPalette.stops([
            (0, 0x24124A), (0.3, 0x4E2C78), (0.55, 0x8A4A80), (0.74, 0xE8967A), (0.86, 0xFFD592),
          ]),
          art: "easterHomeDusk", artRatio: ratio, hasStars: true),
        scheme: .dark, text: EasterPalette.cream,
        prayFill: EasterPalette.cream, prayText: EasterPalette.ink,
        ground: color(0x2F1848), groundText: EasterPalette.cream,
        actionFill: EasterPalette.gold, actionText: EasterPalette.ink)
    case .cross:
      return EasterHomeStyle(
        scene: EasterScene(
          sky: EasterPalette.stops([
            (0, 0x170A2E), (0.4, 0x3A1A52), (0.66, 0x8A3F5E), (0.8, 0xD9785F),
          ]),
          art: "easterHomeCross", artRatio: ratio),
        scheme: .dark, text: color(0xFFF0DC),
        prayFill: color(0xFFF0DC), prayText: EasterPalette.ink,
        ground: color(0x170A24), groundText: color(0xFFF0DC),
        actionFill: color(0xF0A070), actionText: EasterPalette.ink)
    case .silence:
      return EasterHomeStyle(
        scene: EasterScene(
          sky: EasterPalette.stops([(0, 0x0E0620), (0.6, 0x180B33), (1, 0x24124A)]),
          art: "easterHomeSilence", artRatio: ratio),
        scheme: .dark, text: EasterPalette.silver,
        prayFill: color(0x2A1950), prayText: EasterPalette.silver,
        ground: color(0x0E0620), groundText: EasterPalette.silver,
        actionFill: color(0x2A1950), actionText: EasterPalette.silver)
    case .dawn:
      return EasterHomeStyle(
        scene: EasterScene(
          sky: EasterPalette.stops([(0, 0xFFF3CC), (0.45, 0xFFE09A), (0.75, 0xF9B98A)]),
          art: "easterHomeDawn", artRatio: ratio),
        scheme: .light, text: EasterPalette.ink,
        prayFill: EasterPalette.ink, prayText: EasterPalette.cream,
        ground: color(0x6A3458), groundText: .white,
        actionFill: color(0xFFE9B4), actionText: EasterPalette.ink)
    }
  }
}

// MARK: - Étapes

struct EasterStepStyle {
  let scheme: ColorScheme
  let sky: [Gradient.Stop]
  let art: String
  let background: Color
  let footer: Color
  let text: Color
  let link: Color
  let field: Color
  let fieldStroke: Color
  let placeholder: Color
  let buttonFill: Color
  let buttonText: Color
}

extension EasterStep {
  /// Style de l'écran d'étape. Le samedi et le dimanche ont leur propre mise en page ; ils
  /// partagent ici le style du jour le plus proche pour que le `switch` reste exhaustif.
  @MainActor var style: EasterStepStyle {
    switch self {
    case .entry, .risen:
      EasterStepStyle(
        daylight: EasterDaylight(
          sky: [(0, 0xFFF0C0), (1, 0xFBD08A)], art: "easterStepEntry",
          background: 0xFDF1CB, footer: 0xFBE3A6, link: 0x7A3B2E, field: 0xFFFDF6,
          stroke: 0xC9A878, placeholder: 0x6F6178))
    case .temple:
      EasterStepStyle(
        daylight: EasterDaylight(
          sky: [(0, 0xFFE9B8), (1, 0xF6C584)], art: "easterStepTemple",
          background: 0xFBE0B4, footer: 0xF6CB92, link: 0x7A3324, field: 0xFFF8E8,
          stroke: 0xC4966A, placeholder: 0x6F6178))
    case .greatest:
      EasterStepStyle(
        daylight: EasterDaylight(
          sky: [(0, 0xF9D094), (1, 0xEE9F78)], art: "easterStepGreatest",
          background: 0xF6C9A0, footer: 0xEFB48C, link: 0x6E2636, field: 0xFFF1E0,
          stroke: 0xB9805F, placeholder: 0x6F6178))
    case .perfume:
      EasterStepStyle(
        daylight: EasterDaylight(
          sky: [(0, 0xC77A80), (1, 0xE8A48E)], art: "easterStepPerfume",
          background: 0xEDB8A4, footer: 0xE2A392, link: 0x651F40, field: 0xFBE4D8,
          stroke: 0xA96A68, placeholder: 0x6B5470))
    case .garden, .silence:
      EasterStepStyle(
        scheme: .dark,
        sky: EasterPalette.stops([(0, 0x1A0C36), (0.6, 0x4A2A74), (1, 0x7A4A8C)]),
        art: "easterStepGarden",
        background: EasterPalette.ink, footer: EasterPalette.color(0x2F1848),
        text: EasterPalette.cream, link: EasterPalette.gold,
        field: EasterPalette.color(0x2A1950), fieldStroke: EasterPalette.color(0x7D68A0),
        placeholder: EasterPalette.color(0xC4B5DA),
        buttonFill: EasterPalette.gold, buttonText: EasterPalette.ink)
    case .cross:
      EasterStepStyle(
        scheme: .dark,
        sky: EasterPalette.stops([(0, 0x170A2E), (0.55, 0x5A2850), (1, 0xD9785F)]),
        art: "easterStepCross",
        background: EasterPalette.color(0x170A24), footer: EasterPalette.color(0x251232),
        text: EasterPalette.color(0xFFF0DC), link: EasterPalette.color(0xF0A070),
        field: EasterPalette.color(0x2A1638), fieldStroke: EasterPalette.color(0x7D5A78),
        placeholder: EasterPalette.color(0xC9B4C8),
        buttonFill: EasterPalette.color(0xF0A070), buttonText: EasterPalette.ink)
    }
  }
}

/// Couleurs propres à une étape de jour ; le reste (encre, bouton) leur est commun.
private struct EasterDaylight {
  let sky: [(Double, UInt32)]
  let art: String
  let background: UInt32
  let footer: UInt32
  let link: UInt32
  let field: UInt32
  let stroke: UInt32
  let placeholder: UInt32
}

extension EasterStepStyle {
  fileprivate init(daylight: EasterDaylight) {
    self.init(
      scheme: .light, sky: EasterPalette.stops(daylight.sky), art: daylight.art,
      background: EasterPalette.color(daylight.background),
      footer: EasterPalette.color(daylight.footer),
      text: EasterPalette.ink, link: EasterPalette.color(daylight.link),
      field: EasterPalette.color(daylight.field),
      fieldStroke: EasterPalette.color(daylight.stroke),
      placeholder: EasterPalette.color(daylight.placeholder),
      buttonFill: EasterPalette.ink, buttonText: EasterPalette.cream)
  }
}
