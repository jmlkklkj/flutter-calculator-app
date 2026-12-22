# Flutter Calculator App

A modern, responsive calculator built with Flutter (`3.50.0` / Dart `3.14.0`).

## Download Android APK
- **[Download Calculator-app-release.apk (45.4 MB)](https://github.com/jmlkklkj/flutter-calculator-app/raw/release-apk/Calculator-app-release.apk)**
- Or view the file on GitHub: [release-apk/Calculator-app-release.apk](https://github.com/jmlkklkj/flutter-calculator-app/blob/release-apk/Calculator-app-release.apk)

On your Android phone, open the downloaded APK from **Files → Downloads** and tap **Install** (allow *"Install unknown apps"* if prompted).

## Features
- Basic & scientific modes (`sin`, `cos`, `tan`, `ln`, `log`, `√`, `x²`, `xʸ`, `π`, `e`, `n!`, `1/x`, `DEG`/`RAD`)
- Recursive-descent expression evaluator with PEMDAS precedence, nested parentheses, implicit multiplication, and intuitive percentage handling (`200 + 10% = 220`)
- Live evaluation preview while typing and clean floating-point formatting
- Calculation history (side-by-side panel on wide screens, modal bottom sheet on compact phones)
- Dark and light Material 3 themes with tactile button animations
- Full physical keyboard support and copy-to-clipboard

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
