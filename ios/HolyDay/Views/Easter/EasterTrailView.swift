//
//  EasterTrailView.swift
//  HolyDay
//

import SwiftUI

/// Le sentier : huit étapes toutes ouvertes, du jour à la nuit puis à l'aube.
struct EasterTrailView: View {
  let onOpen: (EasterStep) -> Void
  let onShowStory: () -> Void
  let onClose: () -> Void

  @State private var journey = EasterJourneyService.shared

  // MARK: - Body

  var body: some View {
    ScrollViewReader { proxy in
      ScrollView {
        VStack(spacing: 0) {
          header
          ForEach(EasterStep.allCases) { step in
            EasterTrailRow(
              step: step,
              isCompleted: journey.isCompleted(step),
              isCurrent: journey.currentStep == step,
              hasStarted: !journey.completed.isEmpty,
              onOpen: { onOpen(step) }
            )
            .id(step)
          }
          sunrise
        }
      }
      .scrollIndicators(.hidden)
      .onAppear {
        // Les premières étapes sont déjà visibles depuis le haut : y défiler cacherait l'en-tête.
        guard let current = journey.currentStep,
          let index = EasterStep.allCases.firstIndex(of: current), index > 2
        else { return }
        proxy.scrollTo(current, anchor: .center)
      }
    }
    .background {
      VStack(spacing: 0) {
        EasterPalette.color(0xFDF1CB)
        EasterPalette.color(0x8E4F70)
      }
      .ignoresSafeArea()
    }
    .navigationBarTitleDisplayMode(.inline)
    .appNavigationBarBackground()
    .toolbar {
      ToolbarItem(placement: .topBarLeading) {
        AppCloseButton(action: onClose)
      }
    }
  }

  // MARK: - Subviews

  private var header: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("easter.journey.title")
        .font(.system(.title, design: .serif).weight(.bold))
        .accessibilityAddTraits(.isHeader)
      Text("easter.journey.intro")
        .font(.subheadline)
      Button(action: onShowStory) {
        Text("easter.journey.why")
          .font(.subheadline.weight(.semibold))
          .underline()
          .frame(minHeight: 44)
          .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
    }
    .foregroundStyle(EasterPalette.ink)
    .frame(maxWidth: EasterTrailRow.maxWidth, alignment: .leading)
    .padding(.horizontal, 24)
    .padding(.top, 8)
    .frame(maxWidth: .infinity)
    .background(EasterPalette.color(0xFDF1CB))
  }

  private var sunrise: some View {
    Image("easterTrailEnd")
      .resizable()
      .aspectRatio(contentMode: .fit)
      .background(EasterPalette.color(0xFFE09A))
      .accessibilityHidden(true)
  }
}

// MARK: - Ligne d'étape

private struct EasterTrailRow: View {
  static let maxWidth: CGFloat = 560

  let step: EasterStep
  let isCompleted: Bool
  let isCurrent: Bool
  let hasStarted: Bool
  let onOpen: () -> Void

  // Le repère reste en face du titre quand celui-ci grandit avec Dynamic Type.
  @ScaledMetric(relativeTo: .title3) private var titleCenter: CGFloat = 13

  private let topPadding: CGFloat = 22
  private var style: EasterTrailRowStyle { EasterTrailRowStyle(step) }
  private var nodeY: CGFloat { style.duskHeight + topPadding + titleCenter }

  // MARK: Body

  var body: some View {
    Button(action: onOpen) {
      VStack(alignment: .leading, spacing: 3) {
        Text(step.title)
          .font(.system(isCurrent ? .title2 : .title3, design: .serif).weight(.semibold))
        Text(step.subtitle)
          .font(.subheadline)
        Text(step.passage)
          .font(.footnote)
        if isCurrent {
          Text(hasStarted ? "easter.action.continue" : "easter.action.start")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(style.pillText)
            .padding(.horizontal, 18)
            .padding(.vertical, 9)
            .background(style.pillFill, in: .capsule)
            .padding(.top, 8)
        }
      }
      .multilineTextAlignment(.leading)
      .foregroundStyle(style.text)
      .padding(.top, style.duskHeight + topPadding)
      .padding(.bottom, 26)
      .padding(.leading, 128)
      .padding(.trailing, 20)
      .frame(maxWidth: Self.maxWidth, alignment: .leading)
      .background(alignment: .topLeading) { trail }
      .frame(maxWidth: .infinity)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .background { sky }
    .accessibilityLabel(Text(verbatim: "\(step.title). \(step.subtitle). \(step.passage)"))
    .accessibilityValue(accessibilityStatus)
  }

  // MARK: Subviews

  private var trail: some View {
    ZStack(alignment: .topLeading) {
      EasterTrailShape(
        entryX: style.entryX, nodeX: style.nodeX, exitX: style.exitX, nodeY: nodeY
      )
      .stroke(
        style.text.opacity(isCompleted ? 1 : 0.7),
        style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: isCompleted ? [] : [1, 9])
      )
      node
        .position(x: style.nodeX, y: nodeY)
    }
    .accessibilityHidden(true)
  }

  // Une étape non vécue reste un simple cercle ouvert : ni croix, ni couleur d'alerte.
  @ViewBuilder private var node: some View {
    if isCompleted {
      Circle()
        .fill(style.text)
        .frame(width: 30, height: 30)
        .overlay {
          Image(systemName: "checkmark")
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(style.nodeFill)
        }
    } else if isCurrent {
      Circle()
        .fill(style.pillFill)
        .frame(width: 30, height: 30)
        .background {
          Circle()
            .fill(style.pillFill.opacity(0.28))
            .frame(width: 48, height: 48)
        }
    } else {
      Circle()
        .fill(style.nodeFill)
        .stroke(style.text, lineWidth: 2)
        .frame(width: 28, height: 28)
    }
  }

  private var sky: some View {
    VStack(spacing: 0) {
      if !style.dusk.isEmpty {
        LinearGradient(colors: style.dusk, startPoint: .top, endPoint: .bottom)
          .frame(height: style.duskHeight)
      }
      LinearGradient(
        colors: [style.skyTop, style.skyBottom], startPoint: .top, endPoint: .bottom)
    }
  }

  private var accessibilityStatus: String {
    if isCompleted { return String(localized: "easter.status.done") }
    if isCurrent { return String(localized: "easter.status.current") }
    return ""
  }
}

// MARK: - Style de ligne

/// Chaque ligne porte sa part du ciel, plutôt qu'un seul dégradé derrière la liste : le contraste du
/// texte est ainsi garanti même quand Dynamic Type allonge certaines lignes plus que d'autres.
private struct EasterTrailRowStyle {
  let skyTop: Color
  let skyBottom: Color
  /// Bascule jour/nuit placée au-dessus du texte de la ligne, vide le reste du temps.
  var dusk: [Color] = []
  let text: Color
  let nodeFill: Color
  let pillFill: Color
  let pillText: Color
  let entryX: CGFloat
  let nodeX: CGFloat
  let exitX: CGFloat

  var duskHeight: CGFloat { dusk.isEmpty ? 0 : 72 }

  init(_ step: EasterStep) {
    let color = EasterPalette.color
    switch step {
    case .entry: (skyTop, skyBottom) = (color(0xFDF1CB), color(0xF9D797))
    case .temple: (skyTop, skyBottom) = (color(0xF9D797), color(0xF4C085))
    case .greatest: (skyTop, skyBottom) = (color(0xF4C085), color(0xE8AA86))
    case .perfume: (skyTop, skyBottom) = (color(0xE8AA86), color(0xD28C8A))
    case .garden:
      (skyTop, skyBottom) = (color(0x5A3580), color(0x331C5E))
      dusk = [color(0xD28C8A), color(0x6B4088), color(0x5A3580)]
    case .cross: (skyTop, skyBottom) = (color(0x331C5E), color(0x160A2E))
    case .silence: (skyTop, skyBottom) = (color(0x160A2E), color(0x120828))
    case .risen:
      (skyTop, skyBottom) = (color(0xF7B27C), color(0xFFE09A))
      dusk = [color(0x120828), color(0x1C0D38), color(0xA0566F), color(0xF7B27C)]
    }

    let isNight = [.garden, .cross, .silence].contains(step)
    text = isNight ? EasterPalette.cream : EasterPalette.ink
    nodeFill = isNight ? color(0x2F1A56) : EasterPalette.cream
    pillFill = isNight ? EasterPalette.gold : EasterPalette.ink
    pillText = isNight ? EasterPalette.ink : EasterPalette.cream

    // Le sentier serpente : un repère sur deux est décalé, et les lignes se rejoignent à
    // mi-distance de leurs repères.
    let positions: [CGFloat] = [70, 92, 62, 88, 64, 92, 66, 86]
    let index = EasterStep.allCases.firstIndex(of: step) ?? 0
    nodeX = positions[index]
    entryX = index == 0 ? positions[0] : (positions[index - 1] + positions[index]) / 2
    exitX =
      index == positions.count - 1
      ? positions[index] : (positions[index] + positions[index + 1]) / 2
  }
}

/// Tronçon de sentier d'une ligne, du bord haut au bord bas en passant par le repère.
private struct EasterTrailShape: Shape {
  let entryX: CGFloat
  let nodeX: CGFloat
  let exitX: CGFloat
  let nodeY: CGFloat

  func path(in rect: CGRect) -> Path {
    var path = Path()
    let node = CGPoint(x: nodeX, y: nodeY)
    path.move(to: CGPoint(x: entryX, y: rect.minY))
    path.addCurve(
      to: node,
      control1: CGPoint(x: entryX, y: nodeY / 2),
      control2: CGPoint(x: nodeX, y: nodeY / 2))
    let middle = (nodeY + rect.maxY) / 2
    path.addCurve(
      to: CGPoint(x: exitX, y: rect.maxY),
      control1: CGPoint(x: nodeX, y: middle),
      control2: CGPoint(x: exitX, y: middle))
    return path
  }
}

#Preview {
  NavigationStack {
    EasterTrailView(onOpen: { _ in }, onShowStory: {}, onClose: {})
  }
}
