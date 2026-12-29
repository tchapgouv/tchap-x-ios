# Tests Tchap X

Trois schemes de test existent côté Tchap, tous basés sur la target `TchapX-Production` :

| Scheme | Contenu | Captures d'écran |
|---|---|---|
| `TchapX-UnitTests` | Tests unitaires (`UnitTests/Sources`) | Non |
| `TchapX-PreviewTests` | Un test par `PreviewProvider` conforme à `TestablePreview` | Oui, rendu des previews SwiftUI |
| `TchapX-UITests` | Scénarios XCUITest (`UITests/Sources`) sur l'app lancée avec des données factices | Oui, capture de l'écran entier |

Les projets sont générés par XcodeGen. Après toute modification d'un fichier `.yml` :

```sh
xcodegen generate --spec project-tchap-x.yml
```

## Tests de captures d'écran (snapshots)

Les PreviewTests et les UITests comparent chaque rendu à une image de référence avec [swift-snapshot-testing](https://github.com/pointfreeco/swift-snapshot-testing).

- **Tchap ne génère que des captures `fr-FR`.** Les test plans Tchap (`TchapX/PreviewTests/SupportingFiles/PreviewTests.xctestplan` et `TchapX/UITests/SupportingFiles/UITests.xctestplan`) n'ont qu'une configuration « Français ».
- Les références `en-GB` présentes dans les mêmes dossiers sont celles d'Element. Il ne faut pas les supprimer, sinon chaque rebase produira des conflits. Les noms de fichiers contenant la locale, les deux jeux d'images cohabitent sans collision.
- Les captures sont stockées avec **Git LFS** (voir `.gitattributes`). Il faut que `git lfs` soit installé avant de commiter.

### Simulateurs requis

Les tests vérifient le modèle du simulateur et la version d'iOS au démarrage, et s'arrêtent sur un `fatalError` s'ils ne correspondent pas. Le nom du simulateur n'a aucune importance.

| Scheme | Simulateur | iOS |
|---|---|---|
| `TchapX-PreviewTests` | iPhone SE (3rd generation) | 27.2 |
| `TchapX-UITests` | iPhone 17 **et** iPad (A16) | 27.2 |

Les valeurs attendues sont définies dans `PreviewTests/Sources/PreviewTests.swift` (`simulatorDevice`, `requiredOSVersion`) et dans `UITests/Sources/Application.swift` (`checkEnvironments()`). Elles suivent Element et changent à chaque montée de version d'Xcode.

Si l'iPhone SE (3rd generation) n'apparaît pas dans Xcode, on peut le créer depuis *Window › Devices and Simulators*, ou en ligne de commande :

```sh
xcrun simctl create "iPhone SE (3rd generation)" \
  com.apple.CoreSimulator.SimDeviceType.iPhone-SE-3rd-generation \
  com.apple.CoreSimulator.SimRuntime.iOS-27-2
```

### Lancer les tests

Depuis Xcode : sélectionner le scheme (`TchapX-PreviewTests` ou `TchapX-UITests`) et le bon simulateur, puis *Product › Test* (⌘U).

En ligne de commande, par exemple pour les PreviewTests :

```sh
xcodebuild test \
  -project TchapX.xcodeproj \
  -scheme TchapX-PreviewTests \
  -testPlan PreviewTests \
  -destination 'platform=iOS Simulator,name=iPhone SE (3rd generation),OS=27.2'
```

Pour les UITests, lancer une fois avec `-scheme TchapX-UITests -testPlan UITests` sur l'iPhone 17, puis une fois sur l'iPad (A16).

### Enregistrer ou mettre à jour les références

- **Référence absente** : la capture est enregistrée automatiquement. Le test est marqué en échec avec le message `No reference was found on disk. Automatically recorded snapshot`. Il suffit de relancer pour que la comparaison ait lieu.
- **Référence modifiée volontairement** (changement d'UI) : relancer avec la variable `RECORD_FAILURES=true`. Seules les captures en échec sont alors réenregistrées.
  - Dans Xcode : activer la variable `RECORD_FAILURES` (désactivée par défaut) dans le test plan, onglet *Configurations › Environment Variables*.
  - En ligne de commande : préfixer la commande `xcodebuild` par `TEST_RUNNER_RECORD_FAILURES=true`.
- Toujours relancer une seconde fois sans enregistrement pour vérifier que les captures sont stables, et regarder les nouvelles images avant de les commiter.

Les captures sont écrites dans :

- `PreviewTests/Sources/__Snapshots__/PreviewTests/`, sous la forme `<preview>.<variante>-<iPhone|iPad>-fr-FR.png`
- `UITests/Sources/__Snapshots__/Application/`, sous la forme `<suite>.<test>-<iPhone|iPad>-fr-FR[-<étape>].png`

Quand un test échoue, les images de référence, d'échec et de différence sont jointes au résultat du test (Report navigator dans Xcode, ou le `.xcresult`).

### Points d'attention

- **Pas de parallélisation pour les PreviewTests** : le test plan contient `"parallelizable": false`. En parallèle, les rendus SwiftUI saturent le simulateur et finissent par planter (`no current update to enqueue action to`).
- **Un plantage interrompt tout le run** : après un crash, xcodebuild ne relance pas les tests Swift Testing restants. Il faut corriger la preview fautive, puis relancer.
- **Les previews doivent être déterministes** : pas de réseau, pas de cache disque, pas de date courante. Par exemple, `TchapStaticMapLoader` reste sur le placeholder quand `ProcessInfo.isRunningTests` est vrai.
- **Mocks** : toute propriété ajoutée par Tchap en `!` (implicitly unwrapped) dans un protocole mocké doit être renseignée dans les configurations de mocks (`ElementX/Sources/Mocks/`). Sinon, toute preview qui la lit plante.

Documentation :

- https://developer.apple.com/documentation/xctest
- https://developer.apple.com/documentation/testing
