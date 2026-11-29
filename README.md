# Sand Valley App

Flutter app (Dart SDK ^3.7.2) for browsing fertilizers, insecticides, seeds and communication contacts. It is a read-only public client: content is managed in the web dashboard and served by a separate Node.js backend. UI text is Arabic (Cairo font); theme seed color is orange `#F7941D`.

## Run

```
flutter pub get
flutter run                                   # defaults to the VPS backend
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000/api/auth   # local backend
flutter analyze
flutter test
```

Release (Play Store): `flutter build appbundle --release`. Version and build number come from `pubspec.yaml`.

## Structure

```
lib/
├── main.dart            # providers, connectivity gate, secure-storage cleanup
├── providers/           # AppState (backend base URL)
├── routes/              # all named routes (app_routes.dart)
├── services/            # api_http (timeouts, ApiException), api_errors, connectivity
├── theme/               # app_theme.dart, the only place theme values live
├── utils/               # route_args.dart
├── widgets/             # shared containers, buttons, state views, animations
└── screens/
    ├── splash/  home/
    ├── Fertilizer/      # main -> type -> nested type -> description
    ├── Insecticide/     # main -> type -> description
    ├── seeds/           # main -> type -> description
    └── Communicate/     # main -> engineers -> call
```

See `../CLAUDE.md` for architecture notes, testing and the end-to-end suite, and `../docs/` for the audit and Play compliance notes.
