//
//  EasterPrayersView.swift
//  HolyDay
//

import SwiftData
import SwiftUI

/// Relecture des prières écrites pendant le parcours de l'année, dans l'ordre où elles sont venues.
struct EasterPrayersView: View {
  @Query private var entries: [PrayerEntry]
  private let idPrefix: String

  init(idPrefix: String) {
    self.idPrefix = idPrefix
    _entries = Query(
      filter: #Predicate<PrayerEntry> { $0.journeyStepID != nil },
      sort: \PrayerEntry.date)
  }

  private var prayers: [PrayerEntry] {
    entries.filter { $0.journeyStepID?.hasPrefix(idPrefix) == true }
  }

  // MARK: - Body

  var body: some View {
    Group {
      if prayers.isEmpty {
        ContentUnavailableView(
          "easter.prayers.empty.title",
          systemImage: "book.closed",
          description: Text("easter.prayers.empty.message"))
      } else {
        List(prayers) { entry in
          NavigationLink {
            PrayerEntryDetailView(entry: entry)
          } label: {
            row(entry)
          }
          .listRowBackground(AppTheme.cardSurface)
        }
        .scrollContentBackground(.hidden)
      }
    }
    .background { AppBackground() }
    .navigationTitle("easter.prayers.title")
    .navigationBarTitleDisplayMode(.inline)
  }

  // MARK: - Subviews

  private func row(_ entry: PrayerEntry) -> some View {
    HStack(alignment: .top, spacing: 14) {
      Image(systemName: entry.stepIcon)
        .foregroundStyle(entry.accentColor)
        .frame(width: 28)
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: 4) {
        Text(entry.stepTitle)
          .font(.system(.headline, design: .serif))
          .foregroundStyle(AppTheme.textPrimary)
        Text(entry.text)
          .font(.subheadline)
          .foregroundStyle(AppTheme.textSecondary)
          .lineLimit(3)
        Text(entry.date.formatted(date: .long, time: .omitted))
          .font(.caption)
          .foregroundStyle(AppTheme.textSecondary)
      }
    }
    .padding(.vertical, 6)
  }
}
