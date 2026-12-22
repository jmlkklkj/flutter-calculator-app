# Flutter Calculator App

A modern, responsive calculator built with Flutter (`3.50.0` / Dart `3.14.0`).

## Features
- Basic & scientific modes (`sin`, `cos`, `tan`, `ln`, `log`, `√`, `x²`, `xʸ`, `π`, `e`, `n!`, `1/x`, `DEG`/`RAD`)
- Recursive-descent expression evaluator with PEMDAS precedence, nested parentheses, implicit multiplication, and intuitive percentage handling (`200 + 10% = 220`)
- Live evaluation preview while typing and clean floating-point formatting
- Calculation history (side-by-side panel on wide screens, modal bottom sheet on compact phones)
- Dark and light Material 3 themes with tactile button animations
- Full physical keyboard support and copy-to-clipboard

## Download Android APK
Check the **Releases** tab to download `app-release.apk` directly to your Android device.

## Run Locally
```bash
flutter pub get
flutter test
flutter run
```

## Build
```bash
flutter build apk --release
flutter build web --release
```
