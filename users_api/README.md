# users_api

Users REST client built with Flutter.

## Running & Building

```bash
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --dart-define-from-file=env/prod.json
```

## Verification

```
$ flutter analyze
Analyzing users_api...
No issues found! (ran in 1.8s)

$ dart format .
Formatted 28 files (0 changed) in 0.11 seconds.

$ flutter test
00:04 +16: All tests passed!

$ ./tool/check_layers.sh
```
