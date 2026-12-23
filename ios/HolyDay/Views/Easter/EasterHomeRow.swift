//
//  EasterHomeRow.swift
//  HolyDay
//

import SwiftUI

/// Entrée du parcours, posée en bas de l'accueil pendant le temps de la Pâque. Sans `style`
/// (décor coupé dans les réglages), elle reprend les couleurs habituelles de l'app.
struct EasterHomeRow: View {
  let step: EasterStep
  let hasStarted: Bool
  let style: EasterHomeStyle?
  let onOpen: () -> Void

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  private var actionKey: LocalizedStringKey {
    switch step {
    case .silence: "easter.action.enter"
    case .risen: "easter.action.open"
    default: hasStarted ? "easter.action.resume" : "easter.action.start"
    }
  }

  // MARK: - Body

  var body: some View {
    Button(action: onOpen) {
      layout {
        VStack(alignment: .leading, spacing: 3) {
          Text(step.title)
            .font(.system(.title3, design: .serif).weight(.semibold))
          Text("easter.journey.name")
            .font(.footnote)
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)

        Text(actionKey)
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(style?.actionText ?? AppTheme.backgroundPrimary)
          .padding(.horizontal, 18)
          .padding(.vertical, 10)
          .background(style?.actionFill ?? AppTheme.textPrimary, in: .capsule)
      }
      .foregroundStyle(style?.groundText ?? AppTheme.textPrimary)
      .padding(.horizontal, 28)
      .padding(.vertical, 14)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityIdentifier("home.easterJourney")
    .background { groundFade }
  }

  // MARK: - Helpers

  private var layout: AnyLayout {
    dynamicTypeSize.isAccessibilitySize
      ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
      : AnyLayout(HStackLayout(spacing: 12))
  }

  // Le paysage suit la largeur de l'écran, pas la hauteur de cette ligne : le fondu garantit que
  // le texte repose toujours sur la couleur du sol.
  @ViewBuilder private var groundFade: some View {
    if let style {
      LinearGradient(
        stops: [
          .init(color: style.ground.opacity(0), location: 0),
          .init(color: style.ground, location: 0.25),
        ],
        startPoint: .top, endPoint: .bottom
      )
      .ignoresSafeArea(edges: [.bottom, .horizontal])
    }
  }
}

#Preview {
  VStack {
    EasterHomeRow(step: .garden, hasStarted: true, style: EasterDecor.dusk.homeStyle) {}
    EasterHomeRow(step: .entry, hasStarted: false, style: nil) {}
  }
}
