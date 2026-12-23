//
//  EasterStoryView.swift
//  HolyDay
//

import SwiftUI

/// « Pourquoi Pâques ? » : le sens de la fête en trois tableaux. Montré avant le premier parcours
/// de l'année, puis rejouable depuis l'écran du parcours.
struct EasterStoryView: View {
  let onFinish: () -> Void

  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var index = 0

  private let pages = EasterStoryPage.all

  private var page: EasterStoryPage { pages[index] }
  private var isLast: Bool { index == pages.count - 1 }

  // MARK: - Body

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 0) {
        Text(page.titleKey)
          .font(.system(.largeTitle, design: .serif).weight(.semibold))
          .accessibilityAddTraits(.isHeader)
        EasterQuote(verse: page.verse)
          .padding(.top, 18)
        Text(page.referenceKey)
          .font(.footnote.weight(.semibold))
          .padding(.top, 8)
        Text(page.bodyKey)
          .font(.callout)
          .lineSpacing(4)
          .padding(.top, 16)
      }
      .foregroundStyle(page.text)
      .frame(maxWidth: 560, alignment: .leading)
      .padding(.horizontal, 28)
      .padding(.top, 8)
      .frame(maxWidth: .infinity)
      .id(index)
      .transition(.opacity)
    }
    .scrollIndicators(.hidden)
    .scrollBounceBehavior(.basedOnSize)
    .safeAreaInset(edge: .top) { header }
    .safeAreaInset(edge: .bottom) { nextButton }
    .background {
      EasterSceneView(scene: page.scene, maxHeightFraction: 0.45)
        .id(index)
        .transition(.opacity)
    }
    .preferredColorScheme(page.scheme)
    .sensoryFeedback(.selection, trigger: index)
  }

  // MARK: - Subviews

  private var header: some View {
    VStack(alignment: .trailing, spacing: 4) {
      HStack(spacing: 6) {
        ForEach(pages.indices, id: \.self) { item in
          Capsule()
            .fill(page.text.opacity(item <= index ? 1 : 0.3))
            .frame(height: 3)
        }
      }
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(
        String(format: String(localized: "easter.story.progress"), index + 1, pages.count))

      Button(action: onFinish) {
        Image(systemName: "xmark")
          .font(.body.weight(.semibold))
          .foregroundStyle(page.text)
          .frame(width: 44, height: 44)
          .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .accessibilityLabel(Text("common.close"))
    }
    .padding(.horizontal, 20)
    .padding(.top, 8)
  }

  private var nextButton: some View {
    Button {
      if isLast {
        onFinish()
      } else {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.6)) { index += 1 }
      }
    } label: {
      Text(isLast ? "easter.story.start" : "easter.story.next")
    }
    .buttonStyle(EasterPrimaryButtonStyle(fill: page.buttonFill, text: page.buttonText))
    .frame(maxWidth: 560)
    .padding(.horizontal, 28)
    .padding(.bottom, 12)
  }
}

// MARK: - Contenu

private struct EasterStoryPage {
  let titleKey: LocalizedStringKey
  let verse: String
  let referenceKey: LocalizedStringKey
  let bodyKey: LocalizedStringKey
  let scene: EasterScene
  let scheme: ColorScheme
  let text: Color
  let buttonFill: Color
  let buttonText: Color

  static var all: [EasterStoryPage] {
    let ratio: CGFloat = 364.0 / 390.0
    return [
      EasterStoryPage(
        titleKey: "easter.story.love.title",
        verse: String(localized: "easter.story.love.verse"),
        referenceKey: "easter.story.love.reference",
        bodyKey: "easter.story.love.body",
        scene: EasterScene(
          sky: EasterPalette.stops([(0, 0xFFF0C2), (0.5, 0xFFD98F), (0.75, 0xF4B27A)]),
          art: "easterStory1", artRatio: ratio),
        scheme: .light, text: EasterPalette.ink,
        buttonFill: EasterPalette.cream, buttonText: EasterPalette.ink),
      EasterStoryPage(
        titleKey: "easter.story.cross.title",
        verse: String(localized: "easter.story.cross.verse"),
        referenceKey: "easter.story.cross.reference",
        bodyKey: "easter.story.cross.body",
        scene: EasterScene(
          sky: EasterPalette.stops([
            (0, 0x170A2E), (0.45, 0x3A1A52), (0.7, 0x8A3F5E), (0.82, 0xD9785F),
          ]),
          art: "easterStory2", artRatio: ratio),
        scheme: .dark, text: EasterPalette.color(0xFFF0DC),
        buttonFill: EasterPalette.cream, buttonText: EasterPalette.ink),
      EasterStoryPage(
        titleKey: "easter.story.risen.title",
        verse: String(localized: "easter.story.risen.verse"),
        referenceKey: "easter.story.risen.reference",
        bodyKey: "easter.story.risen.body",
        scene: EasterScene(
          sky: EasterPalette.stops([(0, 0xFFF3CC), (0.45, 0xFFE09A), (0.75, 0xF9B98A)]),
          art: "easterStory3", artRatio: ratio),
        scheme: .light, text: EasterPalette.ink,
        buttonFill: EasterPalette.ink, buttonText: EasterPalette.cream),
    ]
  }
}

#Preview {
  EasterStoryView {}
}
