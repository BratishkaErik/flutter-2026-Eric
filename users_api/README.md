# users_api

Users REST client built with Flutter.

## Running & Building

```bash
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --dart-define-from-file=env/prod.json
```

Release build with ABI split and obfuscation:

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

## Pre-Release Checklist

- [x] **1. Reverse-domain `applicationId` & `namespace`** — `kz.eric.users` in `android/app/build.gradle.kts`
- [x] **2. SDK and version from `flutter.*`** — `minSdk`, `targetSdk`, `versionCode`, `versionName` wired in `android/app/build.gradle.kts`
- [x] **3. Version bumped in `pubspec.yaml`** — `version: 1.0.1+2` with description
- [x] **4. Release signing configured via `key.properties`** — `signingConfigs.create("release")` and `isMinifyEnabled = true`
- [x] **5. Secrets never committed** — `*.jks`, `*.keystore`, `android/key.properties`, `env/*.local.json`, `releases/` in `.gitignore`
- [x] **6. Centralized compile-time config** — `lib/core/env.dart` is the sole caller of `fromEnvironment`
- [x] **7. Environment JSON files** — `env/local.json` and `env/prod.json` configured
- [x] **8. Offline fakes mode** — `Env.useFakes` switches `UserRepository` to `FakeUserRepository`
- [x] **9. Developer host switcher gated** — `if (kDebugMode)` in `SettingsScreen` backed by `SettingsModel.setDebugHost`
- [x] **10. About screen & licenses** — `AboutScreen` displays version, build number, build mode, `Env.name`, `Env.host`, and `showLicensePage`
- [x] **11. Launcher icon & adaptive icon** — generated via `flutter_launcher_icons` from `assets/icon/`
- [x] **12. Native splash (including Android 12)** — generated via `flutter_native_splash` from `assets/splash/`
- [x] **13. App display name & `INTERNET` permission** — `Users` in `AndroidManifest.xml` & `Info.plist`; `android.permission.INTERNET` declared in main manifest
- [x] **14. Clean verification suite** — `flutter analyze`, `dart format .`, `flutter test`, and `./tool/check_layers.sh` all pass with zero issues

## Verification

```
$ flutter analyze
Analyzing users_api...
No issues found! (ran in 5.1s)

$ dart format .
Formatted 30 files (0 changed) in 0.13 seconds.

$ flutter test
00:04 +16: All tests passed!

$ ./tool/check_layers.sh
```
