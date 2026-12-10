# Application mobile Flutter

ÇA DIT QUOI ? fonctionne sur Android et iOS. L’application utilise Riverpod pour l’état, go_router pour la navigation, Dio pour l’API et Drift sur SQLite natif pour les corrections hors ligne.

## Démarrer en local

Démarrer PostgreSQL et l’API selon le [guide du backend](../backend/README.md). Le catalogue est initialisé par le seed. Pour démarrer une partie officielle, le mode choisi doit disposer de ses questions publiées.

Depuis `mobile/` avec Flutter 3.47 et Dart 3.13.7 ou ultérieur compatible :

```bash
flutter pub get
flutter devices
flutter run
```

| Appareil | Adresse de l’API par défaut |
|---|---|
| Émulateur Android | `http://10.0.2.2:3000/api/v1` |
| Simulateur iOS | `http://127.0.0.1:3000/api/v1` |

Sur un appareil physique, utiliser l’adresse du Mac sur le réseau local. Le téléphone et le Mac doivent pouvoir se joindre.

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:3000/api/v1
```

Une compilation de production doit recevoir une URL HTTPS via `API_BASE_URL`. Pour installer une version signée sur iPhone, sélectionner l’équipe de signature dans Xcode.

## Vérifier

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
```

Régénérer `practice_data.g.dart` après une modification du schéma de révision avec `dart run build_runner build`.

## Illustration

L’image `assets/images/abidjan-lagune.jpg` a été créée avec l’outil imagegen intégré. Prompt utilisé :

> Editorial landscape illustration for a contemporary Ivorian culture quiz mobile app, a wide view of Abidjan’s Plateau skyline across the Ébrié Lagoon at orange sunset. Include elegant tropical greenery in the foreground, silhouettes of modern towers with warm highlights, and reflective water. Use a textured screen-printed travel-poster style with realistic proportions, deep aubergine shadows, burnt orange, and forest green. Put the visual focus in the center-right, with low detail in the left third and along the bottom for an app overlay. Landscape 3:2 composition, edge-to-edge, crisp at small sizes. No lettering, signage, logos, watermarks, or people.
