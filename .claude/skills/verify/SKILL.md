---
name: verify
description: Vérifier un changement de HolyDay de bout en bout (lint, tests, simulateur, captures) avant d'ouvrir une pull request ou de dire que c'est terminé.
---

# Vérifier HolyDay

La partie iOS demande un Mac avec Xcode. Dans une session cloud (Linux), ne rien prétendre avoir testé côté iOS : s'appuyer sur le workflow CI d'Xcode Cloud et l'écrire dans la pull request.

## 1. iOS, depuis `ios/`

    swiftlint lint --strict
    xcodebuild test -project HolyDay.xcodeproj -scheme "HolyDay Dev" -destination 'platform=iOS Simulator,name=iPhone 17' CODE_SIGNING_ALLOWED=NO

Lancer aussi `swift-format lint --strict` avec la commande de `CLAUDE.md`.

## 2. Android, si `android/` ou `shared/` change

    ./gradlew lintDebug testDebugUnitTest assembleDebug assembleRelease

Toute évolution est portée des deux côtés, ou l'écart est noté dans `shared/docs/PORT_PROGRESS.md`.

## 3. Écrans

Le test `HolyDayUITests/testScreenshots` parcourt l'accueil, le journal, les réglages et la prière guidée. Regarder les captures en français et en anglais : aucun texte en dur, coupé ou non traduit.

## 4. Parcours principal, sans le mode capture

1. Choisir une émotion, lire le verset, écrire une prière, l'enregistrer.
2. Fermer et rouvrir l'app : la prière est dans le journal, intacte.
3. Vérifier le widget si `SharedStore` ou `WidgetSyncService` change.

## 5. Vie privée

Les prières sont des données sensibles. Vérifier que le changement n'écrit aucun texte de prière dans les logs, les widgets, les notifications ou un service externe, et que le store reste en `FileProtectionType.complete`. Au moindre doute, demander à Matthias.

## Compte rendu

Dans la pull request : ce qui a été testé, les captures, et ce qui n'a pas été vérifié. Corriger et recommencer tant qu'une étape échoue.
