//
//  DebugMenuView.swift
//  HolyDay
//
//  Page développeur (DEBUG uniquement) : inspecter l'état, réinitialiser à la carte,
//  injecter des données de démo. Poussée depuis Réglages → section « Développeur ».
//

#if DEBUG

  import SwiftData
  import SwiftUI
  import TipKit

  struct DebugMenuView: View {
    @Environment(\.modelContext) private var context

    @AppStorage("holyday.hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("holyday.userName") private var userName = ""
    @AppStorage("holyday.colorScheme") private var colorSchemePreference = "system"

    @Query private var prayers: [PrayerEntry]
    @Query private var intentions: [PrayerIntention]

    @State private var prayerRecord = PrayerRecordService.shared
    @State private var tip = TipService.shared
    @State private var easter = EasterJourneyService.shared
    @State private var showNukeConfirmation = false
    @State private var toast: String?

    var body: some View {
      List {
        stateSection
        easterSection
        resetSection
        seedSection
        nukeSection
      }
      .navigationTitle("🛠 Debug")
      .navigationBarTitleDisplayMode(.inline)
      .overlay(alignment: .bottom) { toastView }
      .confirmationDialog(
        "Tout réinitialiser ?", isPresented: $showNukeConfirmation, titleVisibility: .visible
      ) {
        Button("Tout effacer", role: .destructive, action: nuke)
        Button("Annuler", role: .cancel) {}
      } message: {
        Text("Prières, intentions, suivi prière, prénom, thème, onboarding et badge supporter.")
      }
    }

    // MARK: - État

    private var stateSection: some View {
      Section("État") {
        infoRow("Onboarding terminé", hasCompletedOnboarding ? "oui" : "non")
        infoRow("Prénom", userName.isEmpty ? "—" : userName)
        infoRow("Jours priés", "\(prayerRecord.totalPrayedDays)")
        infoRow("Prières", "\(prayers.count)")
        infoRow("Intentions", "\(intentions.count)")
        infoRow("IA disponible", AIAssistantService.shared.isAvailable ? "oui" : "non")
        Toggle(
          "Supporter (premium)",
          isOn: Binding(
            get: { tip.hasTipped },
            set: { tip.debugSetSupporter($0) }
          )
        )
      }
    }

    // MARK: - Pâques

    private var easterSection: some View {
      Section("Parcours de Pâques") {
        Picker("Jour simulé", selection: $easter.simulatedDayOffset) {
          Text("Date réelle").tag(Int?.none)
          Text("Dimanche des Rameaux").tag(Int?.some(-7))
          Text("Jeudi").tag(Int?.some(-3))
          Text("Vendredi").tag(Int?.some(-2))
          Text("Samedi").tag(Int?.some(-1))
          Text("Pâques").tag(Int?.some(0))
          Text("Dimanche suivant").tag(Int?.some(7))
        }
        infoRow("Étapes vécues", "\(easter.completed.count)/8")
        actionRow("Réinitialiser le parcours", systemName: "arrow.counterclockwise") {
          easter.reset()
          flash("Parcours remis à zéro")
        }
      }
    }

    // MARK: - Réinitialiser

    private var resetSection: some View {
      Section("Réinitialiser") {
        // Parcours fidèle (étape par étape) : nécessite un reset du datastore TipKit, qui ne peut
        // se faire qu'avant configure() → au prochain lancement à froid.
        actionRow("Relancer l'onboarding + parcours", systemName: "arrow.counterclockwise") {
          UserDefaults.standard.set(true, forKey: "holyday.debug.resetTips")
          hasCompletedOnboarding = false
          flash("Onboarding relancé — relance l'app pour le parcours")
        }
        // Aperçu rapide : force tous les tips d'un coup (ignore l'ordre des étapes).
        actionRow("Forcer tous les tips (aperçu)", systemName: "lightbulb") {
          Tips.showAllTipsForTesting()
          flash("Tips forcés (hors séquence)")
        }
        actionRow("Masquer les tips", systemName: "lightbulb.slash") {
          Tips.hideAllTipsForTesting()
          flash("Tips masqués")
        }
        actionRow("Réinitialiser le suivi prière", systemName: "arrow.counterclockwise") {
          DebugActions.resetPrayerRecord()
          flash("Suivi prière remis à zéro")
        }
        actionRow("Rejouer les nouveautés", systemName: "sparkles") {
          DebugActions.resetWhatsNew()
          flash("Nouveautés rejouées au prochain lancement")
        }
        actionRow("Vider les prières", systemName: "book.closed", role: .destructive) {
          DebugActions.clearPrayers(in: context)
          flash("Prières supprimées")
        }
        actionRow("Vider les intentions", systemName: "list.bullet", role: .destructive) {
          DebugActions.clearIntentions(in: context)
          flash("Intentions supprimées")
        }
      }
    }

    // MARK: - Données de démo

    private var seedSection: some View {
      Section("Données de démo") {
        actionRow("Générer 30 jours de prières", systemName: "wand.and.stars") {
          DebugActions.seedDemoPrayers(in: context)
          flash("Données de démo créées")
        }
      }
    }

    // MARK: - Zone rouge

    private var nukeSection: some View {
      Section {
        actionRow("Tout réinitialiser", systemName: "trash", role: .destructive) {
          showNukeConfirmation = true
        }
      }
    }

    // MARK: - Helpers

    private func infoRow(_ label: String, _ value: String) -> some View {
      HStack {
        Text(label)
        Spacer()
        Text(value)
          .foregroundStyle(.secondary)
          .monospacedDigit()
      }
    }

    private func actionRow(
      _ title: String, systemName: String, role: ButtonRole? = nil, action: @escaping () -> Void
    ) -> some View {
      Button(role: role, action: action) {
        Label(title, systemImage: systemName)
      }
    }

    @ViewBuilder private var toastView: some View {
      if let toast {
        Text(toast)
          .font(.subheadline.weight(.semibold))
          .padding(.horizontal, 16)
          .padding(.vertical, 10)
          .appGlassEffect(in: Capsule())
          .padding(.bottom, 24)
          .transition(.move(edge: .bottom).combined(with: .opacity))
      }
    }

    private func flash(_ message: String) {
      withAnimation { toast = message }
      Task {
        try? await Task.sleep(for: .seconds(1.6))
        withAnimation { toast = nil }
      }
    }

    private func nuke() {
      DebugActions.clearPrayers(in: context)
      DebugActions.clearIntentions(in: context)
      DebugActions.clearSavedVerses(in: context)
      DebugActions.resetPrayerRecord()
      easter.reset()
      tip.debugSetSupporter(false)
      userName = ""
      colorSchemePreference = "system"
      UserDefaults.standard.set(true, forKey: "holyday.debug.resetTips")
      hasCompletedOnboarding = false
      flash("Tout réinitialisé")
    }
  }

  #Preview {
    NavigationStack { DebugMenuView() }
      .modelContainer(
        for: [PrayerEntry.self, PrayerIntention.self, IntentionUpdate.self, SavedVerse.self],
        inMemory: true
      )
  }

#endif
