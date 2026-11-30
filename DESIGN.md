# Budgedz — Design Brief (source of truth for the UI)

## 1. Product and UX goals
Budgedz is a personal envelope-budgeting app for anyone, on Android, in English, Arabic (RTL) and French. The job: log a spend in 2 taps, always know what is left, and watch long-term targets fill in priority order. UI/UX is the main quality concern.

## 2. Visual direction: "Liquid glass on lavender"
Glassmorphism (frosted translucent panels over a soft violet gradient with light orbs), as in the supplied references (glass kit board, purple music app, blue-lavender glass app). Layout stays as simple and familiar as Instagram/Gmail: one column, big numbers, one primary action per screen. Glass is used for the hero panels and navigation bar only (real blur). List rows use a lighter translucent fill without blur, so scrolling stays smooth on mid-range phones.
- Avoid (hard rule): flat design, soulless design. Depth comes from translucent layers, a 1px light edge, soft gradient fills and background light orbs.
- Compromise between references: the dark purple music app gives the dark theme depth; the blue-lavender glass app gives the light theme airiness. Neumorphism is not used (poor contrast).

## 3. Logo and palette
The logo is the coin with a dollar sign, recolored from silver to violet shades so it matches the lavender theme. Glass panels all use real blur, a gradient edge highlight and three colored background orbs; segmented controls are custom glass pills.
| Token | Dark | Light |
|---|---|---|
| bgTop / bgBottom | #120F24 / #2A1F5C | #DCD3FF / #AEB4FF |
| Orbs | #7C5CFF, #B9A7FF | same, softer |
| Primary button gradient | #7A5CFF → #5B3FE0 (white text, AA) | same |
| Text / muted | #F5F3FF / #B4AED0 | #1B1633 / #4F4870 |
| Logo | Coin recolored to violet shades (#1B0E5A, #7A5CFF, #F3EEFF) to match the theme | same |
| Success / Warning / Danger | #34D399 / #FBBF24 / #FF8A8A | #047857 / #B45309 / #B91C1C |
All tokens live in `lib/core/theme.dart`. Both themes are designed separately.

## 4. Typography
System sans (Roboto/Noto on Android, covers Latin and Arabic with no extra size). Weights: 700 headings, 600 numbers and buttons, 400 body. Tabular figures on every number. Heading tracking -0.025em (disabled in Arabic, where tracking breaks letter joining). No second typeface: no mono font is bundled, to keep the APK small. Arabic gets the same sizes with line-height 1.25 from the platform font.

## 5. Spacing, shape, surfaces
Spacing scale 4, 8, 12, 16, 24, 32 (Tk tokens). Screen margin 16. Radii: 12 (chips/inputs 16), 20 (buttons), 24 (cards), 28 (hero, sheets, nav). Nested corners follow outer minus padding. Surface = gradient fill (hi to lo white alpha) + 1px border (white 18% dark / 70% light). Sheets: blurred sheet color at 92% opacity, 28px top radius.

## 6. Navigation model
Floating glass bottom bar with 4 tabs: Budget, Targets, History, Settings. Selected tab = filled gradient pill with label; all labels always visible. Back on a non-first tab returns to Budget. Sub-flows use bottom sheets (expense, income, category, target, savings pool) and one pushed screen (Terms and Privacy).

## 7. Screens
- **Budget**: header (logo, app name, month) → hero glass (Left to spend, progress bar, Started with / Budgeted / Projected left, Add income) → categories list → Close month.
- **Targets**: pool hero (Deposit / Withdraw) → reorderable priority list (rank, allocated/target, %, bar, drag handle, Mark as purchased when fully funded) → completed archive.
- **History**: month cards (income, spent, saved; tap to expand category breakdown).
- **Settings**: language, theme, currency, Terms and Privacy, export, delete all data, about.
Flow "log expense": tap category → amount field is focused with keyboard → tap Subtract (or keyboard Done). Undo snackbar appears.

## 8. Component inventory
| Component | Style | States | Behavior / a11y |
|---|---|---|---|
| Bottom nav | Glass pill bar | selected, pressed | 56px items, selected semantics, back to tab 0 |
| Primary/secondary/danger button | Gradient or glass, 56 (48 compact) | pressed 0.98 scale, disabled | Haptic tick, text label always |
| Icon button | 48px glass circle | pressed | Semantic label |
| Category row | Light glass, icon, bar | normal, low (warning icon + text), over (danger icon + text) | Tap = expense, trailing button = details |
| Progress bar | Rounded, animated 500ms | normal/warn/over | Semantics value in % |
| Bottom sheets | Blurred sheet, grab handle | keyboard open | Safe area, keyboard inset padding |
| Text/amount fields | Filled, 16 radius, primary focus ring | focus, error | Decimal keyboard, inline error text |
| Chips / segmented | Material segmented on glass | selected | Language, theme, income mode |
| Undo snackbar | Floating above nav | — | 4s, Undo action |
| Confirm dialog | Sheet-colored, 28 radius | destructive | Used for every delete and close month |
| Reorder list | Drag handle (48px), haptic on pickup | dragging | Hold handle |
| Empty states | Icon + one sentence + action | — | Every list has one |
| Splash | See 10 | — | Skipped with reduced motion |
Omitted and why: shimmer skeletons (all data is local and instant), pagination (only the per-category transaction list pages 30 at a time), pull-to-refresh (nothing to refresh), tooltips/coach marks, maps, media, rails/drawers (phone only).

## 9. Motion and haptics
Entrances: fade + 12px rise, 40ms stagger, curve cubic(0.16, 1, 0.3, 1). Tab change: 300ms fade + 2% slide. Taps: 120ms scale 0.98. Bars animate 500ms. Haptics: selection tick on taps, medium on drag pickup. All motion is off when the system reduce-motion flag is set.

## 10. Splash (art direction)
Native splash: same background colour and the same logo size and position as the first animated frame. Animated frame (900ms, runs over real app start): the coin scales 0.82 → 1 with a spring-like settle while fading in, a diagonal light sweep crosses the coin, then the wordmark "Budgedz" fades in with tight tracking and the whole overlay fades into the Budget screen. Light, dark and RTL supported (it is centered and symmetric).

## 11. Accessibility and localization
48px touch targets, AA contrast, non-color cues for warnings (icon + word), semantic labels, scalable text. Full RTL through Directionality; numbers stay left-to-right inside RTL. All text is in `lib/core/l10n.dart`. Digits shown are Western (0-9); Arabic-Indic digits are accepted when typing.

## 12. Techniques selected (from the checklist)
Included: layered glass surfaces, gradient fills, inner borders, light orbs, optical hierarchy, tabular numbers, staggered reveals, spring-like press, undo snackbar, haptics, empty states, drag reorder, reduced-motion support.
Intentionally omitted: noise textures and progressive blur (cost on mid-range GPUs), confetti (only a calm success state is used), parallax, command palette, BlurHash (no images), custom iconography (Material rounded icons).

## 13. UI completeness audit (static review)
App shell/nav: Implemented. Safe areas: Implemented. Action states: Implemented (loading states Not needed, actions are instant). Feedback (snackbar, dialog, inline errors): Implemented. Overlays (sheets, dialogs): Implemented; popovers/tooltips: Not needed. Forms: Implemented (autofill, date pickers, sliders: Not needed). Content patterns: lists, expandable cards, reorder, archive: Implemented; filters/search: Not needed. Media/maps: Not needed. Device integration: Android home widgets and push/local notifications: Not implemented (see report). Onboarding: empty states guide first use; separate onboarding Not needed. Settings/About/Legal: Implemented. Help/FAQ, report issue: Not implemented. RTL/locale: Implemented, not run. Tokens: Implemented.
