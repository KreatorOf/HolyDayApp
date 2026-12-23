//
//  EasterRisenView.swift
//  HolyDay
//

import SwiftData
import SwiftUI

/// Le dimanche de Pâques : l'annonce, puis la reconnaissance.
struct EasterRisenView: View {
  let onShowPrayers: () -> Void

  @Environment(\.modelContext) private var modelContext
  @State private var showsThanks = false

  private let step = EasterStep.risen
  private let scene = EasterScene(
    sky: EasterPalette.stops([(0, 0xFFF3CC), (0.45, 0xFFE09A), (0.75, 0xF9B98A)]),
    art: "easterStepRisen", artRatio: 474.0 / 390.0)

  private var shareText: String {
    let quote = String(format: String(localized: "easter.quote"), step.verse)
    let footer = String(localized: "verse.share.footer")
    return "\(quote)\n\n— \(step.sourcedVerseReference)\n\n\(footer)\n\(AppLinks.appStore)"
  }

  // MARK: - Body

  var body: some View {
    ScrollView {
      VStack(spacing: 0) {
        Text("easter.risen.title")
          .font(.system(.largeTitle, design: .serif).weight(.bold))
          .accessibilityAddTraits(.isHeader)
        EasterQuote(verse: step.verse)
          .padding(.top, 18)
        Text(step.verseReference)
          .font(.subheadline.weight(.semibold))
          .padding(.top, 8)
      }
      .multilineTextAlignment(.center)
      .foregroundStyle(EasterPalette.ink)
      .frame(maxWidth: 560)
      .padding(.horizontal, 28)
      .padding(.top, 16)
      .frame(maxWidth: .infinity)
    }
    .scrollIndicators(.hidden)
    .scrollBounceBehavior(.basedOnSize)
    .safeAreaInset(edge: .bottom) { thanksCard }
    .background { EasterSceneView(scene: scene, maxHeightFraction: 0.58) }
    .navigationBarTitleDisplayMode(.inline)
    .appNavigationBarBackground()
    .toolbar {
      ToolbarItem(placement: .topBarTrailing) {
        ShareLink(item: shareText)
          .accessibilityLabel(Text("easter.risen.share"))
      }
    }
    .sheet(isPresented: $showsThanks) {
      FreePrayerSheet(
        verse: Verse(
          text: step.verse, reference: step.sourcedVerseReference, book: "", chapter: 24, verse: 5),
        accent: AppTheme.thanksgivingGold,
        onSave: { EasterJourneyService.shared.complete(step, prayer: $0, in: modelContext) }
      )
    }
    // Pas de geste à accomplir pour « réussir » Pâques : l'avoir ouvert suffit. Mais seulement une
    // fois le jour venu, pour que l'annonce reste neuve si l'on est passé voir en avance.
    .onAppear {
      let journey = EasterJourneyService.shared
      if journey.season?.isEasterReached == true { journey.markCompleted(step) }
    }
  }

  // MARK: - Subviews

  private var thanksCard: some View {
    VStack(spacing: 4) {
      Text("easter.risen.body")
        .font(.callout)
        .multilineTextAlignment(.center)
        .foregroundStyle(EasterPalette.ink)
        .padding(.bottom, 12)
      Button("easter.risen.thanks") { showsThanks = true }
        .buttonStyle(
          EasterPrimaryButtonStyle(fill: EasterPalette.ink, text: EasterPalette.cream))
      Button("easter.risen.prayers", action: onShowPrayers)
        .buttonStyle(EasterSecondaryButtonStyle(text: EasterPalette.ink))
    }
    .padding(.horizontal, 20)
    .padding(.top, 22)
    .padding(.bottom, 10)
    .background(EasterPalette.paper, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    .frame(maxWidth: 560)
    .padding(.horizontal, 16)
    .padding(.bottom, 8)
  }
}

#Preview {
  NavigationStack { EasterRisenView {} }
    .modelContainer(for: PrayerEntry.self, inMemory: true)
}
