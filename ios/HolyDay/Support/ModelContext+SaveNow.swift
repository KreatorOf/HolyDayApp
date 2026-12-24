//
//  ModelContext+SaveNow.swift
//  HolyDay
//

import Foundation
import OSLog
import SwiftData

extension ModelContext {
  private static let logger = Logger(
    subsystem: Bundle.main.bundleIdentifier ?? "HolyDay", category: "storage")

  /// À appeler après toute saisie de l'utilisateur : l'autosave de SwiftData peut attendre plus de dix
  /// secondes, et une app tuée entre-temps perdrait ce qui vient d'être écrit.
  func saveNow() {
    do {
      try save()
    } catch {
      let nsError = error as NSError
      // Domaine et code seulement : la description d'une erreur de validation peut citer la prière.
      Self.logger.error(
        "Échec de l'enregistrement : \(nsError.domain, privacy: .public) \(nsError.code, privacy: .public)"
      )
    }
  }
}
