# mobileapp

Prosty TODO-list na Flutterze z nawigacją GoRouter, Riverpod, DIO, Envied, ObjectBox, mapą, lokalizacją, i18n, dark/light mode, formularzem i Google Fonts.

## Wymagania

- Flutter (zgodny z `environment` w `pubspec.yaml`)
- Uruchomione środowisko dla Android/iOS/Web/Desktop

## Konfiguracja

1. Skopiuj `.env.example` do `.env` i ustaw `API_URL`.
2. Uruchom codegen dla Freezed/Envied/ObjectBox.

### Szybki start

```powershell
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter run
```

### Testy

```powershell
flutter test
```

## Notatki

- ObjectBox generuje `objectbox.g.dart` podczas `build_runner`.
- Lokalizacja używa `geolocator` – na Android/iOS może być wymagane nadanie uprawnień.
- Mapy korzystają z OpenStreetMap (bez klucza API).
