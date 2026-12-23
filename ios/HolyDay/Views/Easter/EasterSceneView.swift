//
//  EasterSceneView.swift
//  HolyDay
//

import SwiftUI

/// Paysage plein écran des scènes de Pâques. Purement décoratif.
struct EasterSceneView: View {
  let scene: EasterScene
  /// Part maximale de la hauteur occupée par le dessin (iPad, paysage, petits écrans).
  var maxHeightFraction: CGFloat = 0.6

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  // MARK: - Body

  var body: some View {
    Group {
      if dynamicTypeSize.isAccessibilitySize {
        // Aux très grandes tailles, le texte recouvre tout l'écran : un aplat garantit son
        // contraste là où le bas du dégradé et le dessin ne le peuvent pas.
        scene.sky.first?.color ?? EasterPalette.ink
      } else {
        landscape
      }
    }
    .ignoresSafeArea()
    .accessibilityHidden(true)
  }

  // MARK: - Subviews

  private var landscape: some View {
    GeometryReader { geo in
      let height = geo.size.width * scene.artRatio
      ZStack(alignment: .bottom) {
        LinearGradient(stops: scene.sky, startPoint: .top, endPoint: .bottom)
        if scene.hasStars {
          Image("easterStars")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(maxHeight: .infinity, alignment: .top)
        }
        Image(scene.art)
          .resizable()
          .frame(width: geo.size.width, height: height)
          // Ancré en haut du dessin : si la place manque, on rogne le sol, pas la croix.
          .frame(height: min(height, geo.size.height * maxHeightFraction), alignment: .top)
          .clipped()
      }
    }
  }
}

// MARK: - Boutons

/// Bouton principal des écrans du parcours : capsule pleine largeur.
struct EasterPrimaryButtonStyle: ButtonStyle {
  let fill: Color
  let text: Color

  @Environment(\.isEnabled) private var isEnabled

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .font(.headline)
      .multilineTextAlignment(.center)
      .foregroundStyle(text)
      .padding(.horizontal, 20)
      .padding(.vertical, 15)
      .frame(maxWidth: .infinity, minHeight: 52)
      .background(fill, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
      .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.45)
  }
}

/// Bouton secondaire : texte seul, zone tactile pleine largeur.
struct EasterSecondaryButtonStyle: ButtonStyle {
  let text: Color

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .font(.callout)
      .multilineTextAlignment(.center)
      .foregroundStyle(text)
      .padding(.vertical, 8)
      .frame(maxWidth: .infinity, minHeight: 46)
      .contentShape(Rectangle())
      .opacity(configuration.isPressed ? 0.6 : 1)
  }
}

// MARK: - Verset

/// Citation en serif italique, entre guillemets de la langue de l'app.
struct EasterQuote: View {
  let verse: String

  var body: some View {
    Text(String(format: String(localized: "easter.quote"), verse))
      .font(.system(.title3, design: .serif).italic())
      .lineSpacing(6)
      .fixedSize(horizontal: false, vertical: true)
  }
}

#Preview {
  EasterSceneView(scene: EasterDecor.dusk.homeStyle.scene)
}
