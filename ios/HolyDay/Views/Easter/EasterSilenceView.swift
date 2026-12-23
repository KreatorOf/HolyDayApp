//
//  EasterSilenceView.swift
//  HolyDay
//

import Accessibility
import SwiftData
import SwiftUI
import UIKit

/// Le samedi : rien à lire, rien à écrire. Une minute de silence, si on le souhaite.
struct EasterSilenceView: View {
  let onGoToSunday: () -> Void

  private enum Phase {
    case idle
    case silent
    case ended
  }

  @Environment(\.dismiss) private var dismiss
  @Environment(\.modelContext) private var modelContext
  @State private var phase = Phase.idle

  private let scene = EasterScene(
    sky: EasterPalette.stops([(0, 0x0E0620), (0.7, 0x180B33), (1, 0x24124A)]),
    art: "easterStepSilence", artRatio: 344.0 / 390.0)

  // MARK: - Body

  var body: some View {
    ScrollView {
      message
        .multilineTextAlignment(.center)
        .foregroundStyle(EasterPalette.silver)
        .frame(maxWidth: 480)
        .padding(.horizontal, 36)
        .padding(.top, 72)
        .frame(maxWidth: .infinity)
    }
    .scrollIndicators(.hidden)
    .scrollBounceBehavior(.basedOnSize)
    .safeAreaInset(edge: .bottom) { actions }
    .background { EasterSceneView(scene: scene, maxHeightFraction: 0.45) }
    .animation(.easeInOut(duration: 1.2), value: phase)
    .navigationBarTitleDisplayMode(.inline)
    .appNavigationBarBackground()
    .sensoryFeedback(.success, trigger: phase) { _, new in new == .ended }
    .task(id: phase) { await keepSilence() }
    .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
  }

  // MARK: - Subviews

  @ViewBuilder private var message: some View {
    switch phase {
    case .idle:
      VStack(spacing: 20) {
        Text("easter.silence.title")
          .font(.system(.largeTitle, design: .serif))
          .accessibilityAddTraits(.isHeader)
        Text("easter.silence.body")
          .font(.body)
          .lineSpacing(6)
      }
      .transition(.opacity)
    case .silent:
      Text("easter.silence.during")
        .font(.system(.title2, design: .serif))
        .transition(.opacity)
    case .ended:
      Text("easter.silence.ended")
        .font(.system(.title2, design: .serif))
        .transition(.opacity)
    }
  }

  private var actions: some View {
    VStack(spacing: 6) {
      switch phase {
      case .idle:
        Button("easter.silence.start") { phase = .silent }
          .buttonStyle(primaryStyle)
        Button("easter.silence.toSunday", action: onGoToSunday)
          .buttonStyle(secondaryStyle)
      case .silent:
        // S'arrêter avant la minute compte tout autant : le silence n'est pas une épreuve.
        Button("easter.silence.stop", action: finish)
          .buttonStyle(secondaryStyle)
      case .ended:
        Button("easter.silence.back", action: finish)
          .buttonStyle(primaryStyle)
      }
    }
    .frame(maxWidth: 480)
    .padding(.horizontal, 28)
    .padding(.bottom, 12)
  }

  private var primaryStyle: EasterPrimaryButtonStyle {
    EasterPrimaryButtonStyle(fill: EasterPalette.color(0x2A1950), text: EasterPalette.silver)
  }

  private var secondaryStyle: EasterSecondaryButtonStyle {
    EasterSecondaryButtonStyle(text: EasterPalette.silver)
  }

  // MARK: - Actions

  private func keepSilence() async {
    // L'écran s'éteindrait avant la fin de la minute avec le verrouillage à 30 secondes.
    UIApplication.shared.isIdleTimerDisabled = phase == .silent
    guard phase == .silent else { return }
    do {
      try await Task.sleep(for: .seconds(60))
    } catch {
      return
    }
    phase = .ended
    AccessibilityNotification.Announcement(String(localized: "easter.silence.ended")).post()
  }

  private func finish() {
    EasterJourneyService.shared.complete(.silence, in: modelContext)
    dismiss()
  }
}

#Preview {
  NavigationStack { EasterSilenceView {} }
    .modelContainer(for: PrayerEntry.self, inMemory: true)
    .preferredColorScheme(.dark)
}
