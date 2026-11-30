<p align="center"><img src="docs/images/logo.png" width="120" alt="Budgedz logo"></p>

<h1 align="center">Budgedz</h1>
<p align="center">Plan every coin. Keep what is left.</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-Android-7A5CFF">
  <img alt="Languages" src="https://img.shields.io/badge/languages-EN%20%7C%20AR%20%7C%20FR-5B3FE0">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-C9CBD6">
</p>

Budgedz is an envelope-style budgeting app with a glass design. Everything stays on the phone: no account, no server, no ads.


## Screenshots
| Budget                            | Add budget                            | Targets                             | History                             | Settings                                        |
|-----------------------------------|---------------------------------------|-------------------------------------|-------------------------------------|-------------------------------------------------|
| ![Budget](docs/images/budget.jpg) | ![Budget](docs/images/add-budget.jpg) | ![Targets](docs/images/targets.jpg) | ![History](docs/images/history.jpg) | ![Settings](docs/images/settings.jpg) |

## Features
- Monthly income with a projected end-of-month remainder and real-time cash left
- Category envelopes: tap, type an amount, subtract (with note, timestamp, undo, low and over warnings)
- Priority savings targets: drag to reorder, the savings pool fills them in order and spills to the next
- Monthly history cards with category breakdown; leftovers roll into the savings pool
- Large-number shorthand (8M, 300M) and a custom currency
- English, Arabic (full RTL) and French; light and dark themes
- Export your data to the clipboard; delete everything in one tap

## Tech stack
| Part | Choice |
|---|---|
| Framework | Flutter (Dart) |
| Storage | `shared_preferences` (local JSON, offline) |
| State | `ChangeNotifier` + `InheritedNotifier` |
| Dependencies | One runtime package |

## Project structure
```
lib/core    theme tokens, localization, number formatting
lib/data    models and the Store (all business rules)
lib/ui      screens, sheets, shared glass widgets
test/       unit tests for the rules
DESIGN.md   UI/UX blueprint
docs/       architecture, security checklist, legal drafts
```

## Run it
Prerequisites: Flutter 3.27 or newer with the Android toolchain.
```bash
git clone https://github.com/goucem-meriem-malak/budgedz.git
cd budgedz
flutter create --org com.gmm --project-name budgedz --platforms android ../budgedz_android_tmp
cp -r ../budgedz_android_tmp/android ./android
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
flutter run
```

## Status
Written without running a build or tests on the developer's side yet. Treat the first run as the first test.

## License
MIT, see [LICENSE](LICENSE). Draft legal texts are in `docs/legal/` (not legal advice).
