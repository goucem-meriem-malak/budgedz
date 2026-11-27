# Budgedz documentation

## Architecture
Single Flutter app, no backend. `Store` (lib/data/store.dart) holds all state and rules and saves one JSON document to `shared_preferences` after every change. Screens read it through `StoreScope` (an `InheritedNotifier`). UI tokens: `lib/core/theme.dart`. Text: `lib/core/l10n.dart`. Money: integer hundredths (no floating-point drift), formatted in `lib/core/format.dart`.

## Data model (stored locally)
| Entity | Fields |
|---|---|
| Income entry | id, amount, note, time, extra flag (month's "Started with" = sum) |
| Category | id, name, monthly budget, icon |
| Expense | id, category id, amount, note, time |
| Target | id, name, amount, completion time (archive = completed) |
| Month card | month key, income, spent, saved, breakdown by category name |
| Settings | language, currency, theme mode, savings pool, current month key |

## Rules
- Projected left = Started with − Total budgeted. Actual left = Started with − Total spent.
- Waterfall: pool fills the target list top to bottom; reordering never changes the pool.
- Mark as purchased: only when the target is fully funded; deducts its cost and archives it.
- Close month (one-tap confirmation): saved = max(0, income − spent) goes to the pool; expenses and income clear; categories and budgets stay; a history card is stored.
- A banner offers to close the previous month when a new calendar month starts. Nothing is closed automatically.

## Permission matrix
Single local user, no roles, no network permissions. Android permissions requested: none.

## Decisions and deviations from the config
- No accounts (email/Google): they would need a backend, break "free only" and offline-first, and add data collection. Local-only is simpler and more private.
- No push notifications: they need a backend/Firebase. Local reminders are possible later (needs an extra package and Android permission); not built.
- "Online-first" was contradicted by "offline-first local storage"; the app is fully offline.
- Terms/Privacy: no sign-up exists, so there is no sign-up checkbox; both texts are readable in Settings.
- Fonts: system font (Roboto/Noto) to keep the APK small and cover Arabic.
