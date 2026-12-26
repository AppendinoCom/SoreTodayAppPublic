# app

The Sore Today app for iPhone and Android, with the Apple Watch app and the widgets in `ios/`.

```
lib/
├── app/        start, routes, theme
├── domain/     the rules, plain Dart without Flutter and I/O
├── data/       the local database (Drift), sync, health, files
├── features/   screens, one folder each
├── l10n/       texts; app_en.arb is the source
├── drawn/      pictures of exercises, off until turned on (docs/EXERCISE_PICTURES.md)
└── hosted/     the seam for a part of its own a server may add; empty here
```

```bash
flutter pub get
flutter run
flutter test
```

A server for the app, build settings and publishing an app of your own:
[docs/LOCAL_DEV.md](../docs/LOCAL_DEV.md). What the model means: [docs/DOMAIN_MODEL.md](../docs/DOMAIN_MODEL.md).
