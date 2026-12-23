//
//  EasterStepView.swift
//  HolyDay
//

import SwiftData
import SwiftUI

/// Une étape du parcours : le passage, une courte méditation, une question, la prière, un geste.
struct EasterStepView: View {
  let step: EasterStep

  @Environment(\.dismiss) private var dismiss
  @Environment(\.modelContext) private var modelContext
  @State private var prayerText = ""
  @State private var completionHaptic = 0
  @FocusState private var isFocused: Bool

  private let contentMaxWidth: CGFloat = 560
  private var style: EasterStepStyle { step.style }

  private var canPray: Bool {
    !prayerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }

  // MARK: - Body

  var body: some View {
    ScrollView {
      VStack(spacing: 0) {
        illustration
        reading
        prayer
        gestureCard
      }
    }
    .scrollIndicators(.hidden)
    .scrollDismissesKeyboard(.interactively)
    .ignoresSafeArea(.container, edges: .top)
    .background {
      VStack(spacing: 0) {
        style.sky.first?.color ?? style.background
        style.footer
      }
      .ignoresSafeArea()
    }
    .navigationBarTitleDisplayMode(.inline)
    .appNavigationBarBackground()
    .toolbar {
      ToolbarItem(placement: .topBarTrailing) {
        EasterBookmarkButton(verse: step.verse, reference: step.sourcedVerseReference)
      }
    }
    .sensoryFeedback(.success, trigger: completionHaptic)
  }

  // MARK: - Subviews

  private var illustration: some View {
    Image(style.art)
      .resizable()
      .aspectRatio(contentMode: .fit)
      .frame(maxWidth: contentMaxWidth)
      .frame(maxWidth: .infinity)
      .background {
        LinearGradient(stops: style.sky, startPoint: .top, endPoint: .bottom)
      }
      .accessibilityHidden(true)
  }

  private var reading: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text(step.title)
        .font(.system(.largeTitle, design: .serif).weight(.semibold))
        .accessibilityAddTraits(.isHeader)
      EasterQuote(verse: step.verse)
        .padding(.top, 18)
      if let url = step.readingURL {
        Link(destination: url) {
          HStack(spacing: 5) {
            Text(String(format: String(localized: "easter.step.read"), step.passage))
              .underline()
            Image(systemName: "arrow.up.right")
              .font(.caption.weight(.semibold))
              .accessibilityHidden(true)
          }
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(style.link)
          .frame(minHeight: 44)
          .contentShape(Rectangle())
        }
        .padding(.top, 2)
      }
      Text(step.meditation)
        .font(.body)
        .lineSpacing(5)
        .padding(.top, 10)
    }
    .modifier(EasterColumn(maxWidth: contentMaxWidth))
    .padding(.top, 10)
    .foregroundStyle(style.text)
    .background(style.background)
  }

  private var prayer: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text(step.question)
        .font(.system(.title2, design: .serif).weight(.semibold))
        .accessibilityAddTraits(.isHeader)

      TextField(
        "", text: $prayerText,
        prompt: Text("prayer.free.placeholder").foregroundStyle(style.placeholder),
        axis: .vertical
      )
      .font(.body)
      .focused($isFocused)
      .lineLimit(4...12)
      .padding(16)
      .background(style.field, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
      .overlay {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
          .strokeBorder(style.fieldStroke, lineWidth: 1)
      }
      .contentShape(Rectangle())
      .onTapGesture { isFocused = true }
      .accessibilityLabel(step.question)
      .padding(.top, 14)

      Button("easter.step.pray") { finish(prayer: prayerText) }
        .buttonStyle(EasterPrimaryButtonStyle(fill: style.buttonFill, text: style.buttonText))
        .disabled(!canPray)
        .animation(.easeInOut(duration: 0.2), value: canPray)
        .padding(.top, 14)

      // Masqué dès qu'une prière est écrite : ce bouton la perdrait sans prévenir.
      if !canPray {
        Button("easter.step.silent") { finish(prayer: "") }
          .buttonStyle(EasterSecondaryButtonStyle(text: style.text))
          .padding(.top, 4)
      }
    }
    .modifier(EasterColumn(maxWidth: contentMaxWidth))
    .padding(.top, 32)
    .padding(.bottom, 22)
    .foregroundStyle(style.text)
    .background(style.background)
  }

  private var gestureCard: some View {
    HStack(alignment: .top, spacing: 14) {
      Image(systemName: "heart")
        .font(.title3)
        .foregroundStyle(style.link)
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: 4) {
        Text("easter.step.gesture.title")
          .font(.callout.weight(.semibold))
          .accessibilityAddTraits(.isHeader)
        Text(step.gesture)
          .font(.callout)
          .lineSpacing(4)
      }
    }
    .modifier(EasterColumn(maxWidth: contentMaxWidth))
    .padding(.vertical, 24)
    .foregroundStyle(style.text)
    .background(style.footer)
  }

  // MARK: - Actions

  private func finish(prayer: String) {
    isFocused = false
    completionHaptic += 1
    EasterJourneyService.shared.complete(step, prayer: prayer, in: modelContext)
    dismiss()
  }
}

/// Colonne de lecture commune aux blocs de l'étape, dont le fond occupe toute la largeur.
private struct EasterColumn: ViewModifier {
  let maxWidth: CGFloat

  func body(content: Content) -> some View {
    content
      .frame(maxWidth: maxWidth, alignment: .leading)
      .padding(.horizontal, 24)
      .frame(maxWidth: .infinity)
  }
}

// MARK: - Marque-page

/// Ajoute ou retire l'extrait des versets enregistrés.
struct EasterBookmarkButton: View {
  let verse: String
  let reference: String

  @Environment(\.modelContext) private var modelContext
  @Query private var savedVerses: [SavedVerse]

  init(verse: String, reference: String) {
    self.verse = verse
    self.reference = reference
  }

  private var match: SavedVerse? {
    savedVerses.first { $0.text == verse && $0.reference == reference }
  }

  var body: some View {
    Button {
      if let match {
        modelContext.delete(match)
      } else {
        modelContext.insert(SavedVerse(text: verse, reference: reference))
      }
    } label: {
      Image(systemName: match == nil ? "bookmark" : "bookmark.fill")
    }
    .accessibilityLabel(
      String(localized: match == nil ? "savedVerses.add" : "savedVerses.remove"))
  }
}

#Preview {
  NavigationStack { EasterStepView(step: .garden) }
    .modelContainer(for: [PrayerEntry.self, SavedVerse.self], inMemory: true)
    .preferredColorScheme(.dark)
}
