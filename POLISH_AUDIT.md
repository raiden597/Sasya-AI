# Sasya AI — UI Polish Audit

Status: **audit only, nothing changed.** Pick the items you want and I'll apply them.
Each item is tagged **Impact** (how much it lifts "professional" feel) and **Risk** (regression risk on the live app).

---

## A. Consistency (the biggest "professional" lever)

### A1. Centralize colors into `AppColors` — Impact: High · Risk: Low-Med
333 raw `Color(0xFF…)` literals across 11 files. `lib/theme/app_colors.dart` already exists but isn't used. Migrating to it makes the palette coherent and tunable in one place. Risk is mechanical (find/replace), but touches every file.

### A2. Unify corner radii — Impact: Med · Risk: Low
Radii are mixed arbitrarily: `8, 10, 12, 16, 20` show up with no system. Professional UIs use a small scale (e.g. 10 for chips/inputs, 14 for cards, 20 for pills). Standardize to ~3 values.

### A3. Unify spacing scale — Impact: Med · Risk: Low
`SizedBox`/padding values are ad-hoc (`6,8,10,12,14,16,20,28`). Snap to an 8pt-ish scale (4/8/12/16/24) for visual rhythm.

### A4. Consistent card style — Impact: Med · Risk: Low
Cards use varying surface alpha (`0.3/0.4/0.5`), border widths (1 vs 2px), and radii. Define one card recipe and reuse.

---

## B. Typography & hierarchy — Impact: High · Risk: Low

### B1. Type scale
Font sizes are scattered (`9,10,11,12,13,14,15,17,26…`). Define a small named scale (e.g. display/title/body/label/caption) and apply. Makes content feel designed, not default.

### B2. Heading weight/contrast
Screen titles (AppBar) and section headers use similar size/weight — weak hierarchy. Strengthen titles, soften secondary text consistently.

### B3. Emoji used as iconography in body text
`⚠️ 📡 🔍 💊 🛡️ 🌱 🌾 🧪` etc. appear inline in warnings, result cards, and rows. These render differently per device and read as "amateur" next to your Material icons. Replace with Material icons (we already did this for the brand mark + crop tiles). High polish payoff.

---

## C. Concrete rough edges (objective, low risk)

### C1. Hardcoded English tooltips — Impact: Med · Risk: None
`home_screen` header: `tooltip: 'History'` and `tooltip: 'API Key'` are raw English in an 8-language app. Localize them.

### C2. Dead code / orphaned keys — Impact: Low · Risk: None
- `subtitle` translation key no longer used (we removed it from the header) — still in all 8 language maps.
- Spray-reminder keys (`setSprayReminder`, `reminderSet`, `notifPermDenied`) orphaned after the feature was removed.
- Tidy these so the codebase reads clean.

### C3. App display name mismatch — Impact: Med · Risk: None
Android `CFBundleName`/`label` vs iOS `CFBundleName` = `crop_doctor` while display name is "Sasya AI". Cosmetic but unprofessional if surfaced. (iOS display name already fixed; verify Android label everywhere.)

### C4. Button styling consistency — Impact: Med · Risk: Low
`ElevatedButton`s set `backgroundColor/foregroundColor/padding` inline per-call. Define button themes in `ThemeData` so every button matches automatically (shape, elevation, padding).

### C5. AppBar consistency — Impact: Low · Risk: Low
Each screen builds its own `AppBar` with repeated color/style. Could centralize via `appBarTheme` in `ThemeData`.

---

## D. Micro-interactions / finish — Impact: Med · Risk: Low-Med

### D1. Tap feedback
Several tappable elements use bare `GestureDetector` (language chips, model cards, weather retry) — no ripple. Wrapping in `InkWell`/`Material` adds the expected press feedback = feels more native.

### D2. Loading states
Mix of `CircularProgressIndicator` and `LinearProgressIndicator`. Standardize.

### D3. Empty/error states
Generally good (you have illustrated empties). Minor: align icon sizes & text styles across them.

---

## Recommended batches

- **Batch 1 — Safe & high payoff (do first):** C1, C2, B3 (emoji→icons), A2 (radii), C4 (button theme). Low risk, visibly more professional.
- **Batch 2 — Coherence:** A1 (AppColors migration), A3 (spacing), A4 (cards), C5 (appBarTheme).
- **Batch 3 — Typography:** B1, B2 (type scale + hierarchy).
- **Batch 4 — Finish:** D1 (InkWell ripples), D2, D3.

Each batch is independently shippable and testable.
