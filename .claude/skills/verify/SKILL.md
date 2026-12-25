---
name: verify
description: Vérifier un changement de HolyDay de bout en bout (lint, tests, simulateur, captures) avant d'ouvrir une pull request ou de dire que c'est terminé.
---

# Vérifier HolyDay

La partie iOS demande un Mac avec Xcode. Dans une session cloud (Linux), ne rien prétendre avoir testé côté iOS : il n'y a pas de CI iOS, donc l'écrire dans la pull request et demander une vérification sur le Mac.

## 1. iOS, depuis `ios/`

    swiftlint lint --strict
    xcrun swift-format lint --strict --recursive HolyDay/ HolyDayShared/ HolyDayTests/ HolyDayWidget/ HolyDayUITests/HolyDayUITests.swift

Créer un simulateur réservé à la vérification, puis lancer les tests dessus :

    UDID=$(xcrun simctl create HolyDay-verify "iPhone 17")
    xcrun simctl boot $UDID && xcrun simctl bootstatus $UDID -b
    xcodebuild test -project HolyDay.xcodeproj -scheme "HolyDay Dev" -derivedDataPath DerivedData -destination "platform=iOS Simulator,id=$UDID" -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO

- Toujours viser `$UDID`. `name=iPhone 17` peut désigner un simulateur dont les données ont disparu du disque : la commande échoue alors avec « Failed to clone device » sans lancer un seul test.
- Si le terminal ne garde pas les variables d'une commande à l'autre, afficher `$UDID` et recopier sa valeur.
- Chercher ensuite le code mort, sur l'index de cette compilation : `periphery scan --skip-build --index-store-path DerivedData/Index.noindex/DataStore --strict --disable-update-check --relative-results`
- Lire `** TEST SUCCEEDED **` et le nombre de tests dans la sortie : derrière un `| tail`, le code de retour est celui de `tail`.

## 2. Android, si `android/` ou `shared/` change

Depuis `android/`, avec un JDK 17 et le SDK Android (`ANDROID_HOME` ou `local.properties`) :

    ./gradlew lintDebug testDebugUnitTest assembleDebug assembleRelease

Sans SDK sur la machine, Gradle s'arrête sur « SDK location not found » : ne rien installer sans demander, s'appuyer sur le workflow GitHub `Android CI` et l'écrire dans la pull request.

Toute évolution est portée des deux côtés, ou l'écart est noté dans `shared/docs/PORT_PROGRESS.md`.

## 3. Écrans

Le test `testScreenshots` parcourt l'accueil, le journal, les réglages et la prière guidée. Il est dans le scheme `HolyDayUITests`, pas dans `HolyDay Dev`. Depuis `ios/`, avec le simulateur de l'étape 1 :

    CACHE=~/Library/Caches/tools.fastlane/screenshots
    mkdir -p $CACHE DerivedData/captures/fr DerivedData/captures/en
    xcodebuild build-for-testing -project HolyDay.xcodeproj -scheme HolyDayUITests -derivedDataPath DerivedData -destination "platform=iOS Simulator,id=$UDID" CODE_SIGNING_ALLOWED=NO
    xcodebuild test-without-building -project HolyDay.xcodeproj -scheme HolyDayUITests -derivedDataPath DerivedData -destination "platform=iOS Simulator,id=$UDID" -parallel-testing-enabled NO -testLanguage fr -testRegion FR
    mv $CACHE/HolyDay-verify-*.png DerivedData/captures/fr/
    xcodebuild test-without-building -project HolyDay.xcodeproj -scheme HolyDayUITests -derivedDataPath DerivedData -destination "platform=iOS Simulator,id=$UDID" -parallel-testing-enabled NO -testLanguage en -testRegion US
    mv $CACHE/HolyDay-verify-*.png DerivedData/captures/en/

- Le dossier `$CACHE` doit exister avant le test, sinon les captures sont perdues sans erreur.
- Ne pas utiliser `fastlane screenshots` ici : fastlane éteint tous les simulateurs ouverts, y compris ceux d'un autre travail en cours.

Regarder les quatre captures de chaque langue : aucun texte en dur, coupé ou non traduit.

## 4. Parcours principal, sans le mode capture

Repartir d'une app neuve, avec le build de l'étape 1 :

    xcrun simctl uninstall $UDID com.matthiascadet.HolyDay
    xcrun simctl install $UDID DerivedData/Build/Products/Debug-iphonesimulator/HolyDay.app
    xcrun simctl launch $UDID com.matthiascadet.HolyDay -AppleLanguages "(fr)" -AppleLocale fr_FR

1. Passer l'accueil, choisir une émotion, lire le verset, écrire une prière, toucher « Amen ».
2. Revenir à l'écran d'accueil de l'iPhone, fermer l'app (`xcrun simctl terminate $UDID com.matthiascadet.HolyDay`) et la rouvrir : la prière est dans le journal, intacte.
3. Vérifier le widget si `SharedStore` ou `WidgetSyncService` change.

- En Debug, le journal contient déjà des prières de démo datées du mois précédent (`SeedService`).
- Si « Amen » reste grisé après une saisie automatisée, toucher une touche du clavier : le texte injecté ne déclenche pas toujours la saisie.
- Les prières, les intentions et les versets enregistrés sont écrits sur le disque dès la validation. Une suppression ou une modification depuis le journal ne l'est qu'au passage à l'écran d'accueil ou après quelques secondes : y passer avant de fermer l'app.

## 5. Vie privée

Les prières sont des données sensibles. Vérifier que le changement n'écrit aucun texte de prière dans les logs, les widgets, les notifications ou un service externe, et que le store reste en `FileProtectionType.complete`. Au moindre doute, demander à Matthias.

## Nettoyage

Supprimer seulement le simulateur créé ici :

    xcrun simctl shutdown $UDID; xcrun simctl delete $UDID

## Compte rendu

Dans la pull request : ce qui a été testé, les captures, et ce qui n'a pas été vérifié. Corriger et recommencer tant qu'une étape échoue.
