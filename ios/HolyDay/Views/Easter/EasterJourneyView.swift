//
//  EasterJourneyView.swift
//  HolyDay
//

import SwiftData
import SwiftUI

/// Destinations du parcours. `nonisolated` : valeur de navigation (`Hashable`).
nonisolated enum EasterRoute: Hashable, Sendable {
  case step(EasterStep)
  case prayers
}

/// Conteneur plein écran du parcours : le récit la première fois, puis le sentier et ses étapes.
struct EasterJourneyView: View {
  @Environment(\.dismiss) private var dismiss
  @State private var journey = EasterJourneyService.shared
  @State private var path: [EasterRoute]
  @State private var showsStory: Bool

  /// Ouvre directement `initialStep`, sauf la première fois : le récit mène alors au sentier.
  init(initialStep: EasterStep) {
    let hasSeenStory = EasterJourneyService.shared.hasSeenStory
    _showsStory = State(initialValue: !hasSeenStory)
    _path = State(initialValue: hasSeenStory ? [.step(initialStep)] : [])
  }

  // Une seule préférence pour toute la pile : si chaque écran posait la sienne, celle du sentier,
  // toujours vivant sous l'étape, entrerait en concurrence avec celle de l'étape affichée.
  private var scheme: ColorScheme? {
    switch path.last {
    case .step(.risen): .light
    case .step(let step): step.style.scheme
    case .prayers: nil
    case nil: .light
    }
  }

  // MARK: - Body

  var body: some View {
    if showsStory {
      EasterStoryView {
        journey.markStorySeen()
        withAnimation(.easeInOut(duration: 0.4)) { showsStory = false }
      }
      .transition(.opacity)
    } else {
      NavigationStack(path: $path) {
        EasterTrailView(
          onOpen: { path.append(.step($0)) },
          onShowStory: {
            withAnimation(.easeInOut(duration: 0.4)) { showsStory = true }
          },
          onClose: { dismiss() }
        )
        .navigationDestination(for: EasterRoute.self) { destination($0) }
      }
      .preferredColorScheme(scheme)
      .transition(.opacity)
    }
  }

  // MARK: - Helpers

  @ViewBuilder private func destination(_ route: EasterRoute) -> some View {
    switch route {
    case .step(.silence):
      EasterSilenceView { path = [.step(.risen)] }
    case .step(.risen):
      EasterRisenView { path.append(.prayers) }
    case .step(let step):
      EasterStepView(step: step)
    case .prayers:
      EasterPrayersView(idPrefix: journey.journeyIDPrefix)
    }
  }
}

#Preview {
  EasterJourneyView(initialStep: .garden)
    .modelContainer(for: [PrayerEntry.self, SavedVerse.self], inMemory: true)
}
