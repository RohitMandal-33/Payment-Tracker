# Mithila Harvest Ledger (v2): audit and staged plan

Written 15 December 2026 (२९ मंसिर २०८३) against the "Implementation master prompt v2". This file records what the repository already had, what v2 changes, which open-question defaults were used, and the order of the work.

## 1. Audit (Phase 1)

| Item | Finding |
|---|---|
| Toolchain | Flutter 3.44.9, Dart 3.12.2, Android only. |
| Architecture | Feature-first: `features/<name>/{data,domain,presentation}`, shared widgets in `lib/shared`, core services in `lib/core`. |
| State | Riverpod 3 (`Provider`, `StreamProvider`, `Notifier`). |
| Navigation | go_router 18. A `StatefulShellRoute` with five tabs: Home, Sales (Sales · Customers · Cheques), People, History (Payments · Expenses · Sales · Received), Reports. Settings is a pushed route. |
| Database | Drift/SQLite, schema **v3**, 14 tables, step-by-step migrations with a migration test. |
| Money | Integer paisa everywhere. Shown with lakh grouping (`1,25,000`), always with Latin digits and an "NPR" or "रू" prefix. |
| Quantities | Integer thousandths of the unit the owner typed (2.5 KG = 2500). The unit is free text; rate is paisa per that unit. |
| Dates | Stored as epoch milliseconds, shown in phone local time (Nepal). **AD only.** Nepali UI dates came from `intl`'s `ne` locale, which also switched date digits to Devanagari. |
| Deleting | Soft delete (`deleted_at`) on every money table, restorable from Settings › Deleted records. Deleted records are hidden from lists; there is no void reason. |
| Audit trail | `audit_logs` table, written for sales, incoming payments and cheques. |
| Cheques | Statuses received, deposited, cleared, bounced and cancelled. Only cleared cheques count, on their clearance date. No presentment count, dishonour date or "as written" date. |
| Payment methods | Cheque, cash, bank transfer and other. No QR/wallet method and no reference number. |
| Fonts | Noto Sans and Noto Sans Devanagari TTFs were bundled **for PDF export only**. The UI used the phone's default font, so Nepali shapes of झ ५ ८ ९ were not guaranteed. |
| Colours | Generic Material green seed with blue, purple and amber accents, hard-coded in 33 files. Several conflict with v2 (no blues, no purples). |
| Notifications | Daily 8 PM reminder; exact alarm when permitted, otherwise inexact. |
| Backup | Supabase row sync with RLS and a local JSON backup. `app_settings` is not backed up, so new settings columns need no server change. |
| Real users | Yes. The owner's phone holds real records and a cloud backup, so the redesign must migrate in place and roll out in stages (§13.6). |

Already in line with v2: integer money, soft deletes, an audit log, customers kept apart from payees, snapshot sale lines, confirmed income counted on the cheque clearance date, pending cheques never counted, Sunday-to-Saturday weeks, lakh grouping, offline-first storage, no hard-coded figures.

## 2. Open questions: defaults used

The owner could not be asked during this work, so these defaults from the prompt apply. Please confirm or correct them.

| # | Question | Default used |
|---|---|---|
| 1 | Does the business also buy produce? | Out of scope. Person payments with goods (added in 1.1.3) stay as they are. |
| 2 | Does anyone else record entries? | Single user. |
| 3 | Bills or VAT invoices? | Optional bill number only (stage 3); no tax. |
| 4 | Languages? | Nepali and English; ARB structure stays ready for Maithili. |
| 5 | Nepali or international numerals? | A setting. Existing installs keep international digits (what they see today); new installs choose on the welcome screen. |
| 6 | Units and deductions? | KG, quintal, metric ton and bag, with optional deductions (stage 3). |

## 3. Stages

Each stage is a separate release, so the owner never meets a completely different app overnight.

### Stage 1: foundation (version 1.2.0) — this delivery

1. Design tokens: brand palette, text-safe inks, status-chip washes, Field Border, Paper White.
2. Themes: light (Ledger Cream) and sun mode (Paper White, heavier text), built on those tokens. Radii of 4 and 8dp; borders instead of shadows.
3. Bundled fonts: Noto Sans (static 400/500/600/700 instances cut from the variable font, Devanagari included) for all UI text and figures; a condensed SemiBold for long amounts; Noto Serif Devanagari for section titles; Rozha One for the English wordmark only. `locale: ne` on every style, so Nepali shapes apply. OFL licences registered.
4. Formatting core: Bikram Sambat dates (primary) with AD secondary, Nepali or international numerals, रु. / Rs. prefixes, Nepali day periods in times, amounts in words in both languages, fiscal-year helper.
5. Settings: numerals, primary calendar, sun mode (schema v4 migration).
6. Shared components restyled: status chips, marker bars, signed amounts (+ / −) with direction icons, initials avatars, ruled rows, amount-in-words under every amount input.
7. Every screen moved onto the palette; no blues or purples left.
8. Pulled forward from stage 2: the Home ledger card (आजको हिसाब) with the arithmetic visible, and four large quick-action tiles.

### Stage 2: navigation and Home

- Four destinations and a centre **+ लेख्नुहोस्** button: आज, कारोबार, +, खाता, रिपोर्ट.
- Home ledger card with the formula visible; Needs-attention strip; quick-action tiles; hide-amounts toggle.
- कारोबार day book with filter chips, merging today's History and Sales lists.
- खाता with customers and people side by side.
- A one-screen "नयाँ के छ" (what's new).

### Stage 3: transactions

- QR/wallet payment method and a reference number.
- Sale lines with separate quantity and rate units, bag conversion, deductions, received-now, and bill, vehicle and weighbridge-slip numbers.
- Cheque lifecycle additions: presentment count, re-deposit, replacement, dishonour date, the date as written (BS or AD), and stale warnings.
- Void with reason, struck-through rows, and undo.
- Calculator keypad.
- Passbook-style customer ledger with an opening balance.

### Stage 4: onboarding, sharing and exports

- Five-step onboarding with opening balances.
- Products with default units and bag sizes.
- Share slips for bills, receipts, statements and reminders.
- PDF with HarfBuzz shaping.
- Excel with BS and AD columns.
- Cheque reminders.

### Stage 5: polish

- Payment stamp animation.
- Dark "दियो" theme.
- Practice mode.
- Component gallery.
- Full checks: TalkBack, 200% text, 320dp width, and the grayscale review.

## 4. Decisions

| Topic | Decision | Why |
|---|---|---|
| Variable fonts | Ship static instances generated with fontTools instead of the variable files. | Flutter matches `fontWeight` to declared static faces reliably; a variable face needs `FontVariation` on every style, which ad-hoc `copyWith` calls would miss. |
| BS conversion | Own day-count conversion in `core/format/bs_date.dart`, using `nepali_utils` only for its month-length table. | The package converts through UTC+05:45 and local-time differences, which shifts a day on machines outside Nepal and around DST. Pure UTC day arithmetic has no such edge. |
| Amount in words | Own implementation. | `nepali_utils` writes "१ लाख २५ हजार" (digits plus units); cheques and the prompt need full words ("एक लाख पच्चीस हजार"). |
| Numerals | Converted at the formatting layer from one setting. Input parsing already accepts both digit sets. | Keeps the database and calculations digit-free. |
| Colours in widgets | `AppColors` now maps to the v2 tokens; mode-dependent values (background, secondary text, marker width) come from a `ThemeExtension`. | The inks are dark enough for both light and sun mode, so they can stay constants. |

## 5. Stage 1 status

### Built

- Tokens, theme and sun mode; bundled fonts with OFL licences in the app's licence page.
- Formatting core: BS dates first with the AD date beneath on detail screens, Nepali or international digits, रु. / Rs., Nepali day periods, amounts in words in both languages, fiscal year.
- Settings › Display: digits, calendar shown first, sun mode, with a live preview. New installs choose digits and calendar on the welcome screen. Existing installs keep international digits (schema v4 default).
- Home: ledger card (sales value, came in, went out with its two parts, net, still to come) and 2×2 quick actions. Each figure opens the entries behind it (History opens on the matching tab).
- Amount in words under every amount field and under the sale's grand total.
- Fixes found while reviewing rendered screens:
  - Amounts never break between "Rs." and the number: the formatter uses no-break spaces.
  - Counts and quantities follow the digits setting.
  - A day total in History › Received carries "+" only when every entry that day is confirmed.
  - Payment and expense rows: chips and time use the full width.
  - Expense category tiles size themselves to the text size; they overflowed at 320dp.
  - Reports: the advance/normal bar never showed; it does now. This bug predates v2.
  - Tab-screen buttons have their own hero tags. Opening a record after visiting several tabs raised a debug-mode error. This also predates v2.

### Verified

- `flutter analyze`: no issues.
- `flutter test`: 91 passed. New tests: BS conversion, digits, words and money formatting; v3 → v4 upgrade keeps every setting; the Home ledger figures (including that a pending cheque is not counted); amount in words; Nepali digits and BS dates following the settings; sun mode stored and applied.
- Screens rendered with the real fonts and made-up data (`test/visual/screen_preview_test.dart`, skipped unless run with `--dart-define=PREVIEW=true`). Covers English, Nepali with Nepali digits, sun mode, the welcome screen, and a 320dp-wide pass. All were reviewed by eye, and no layout overflowed.

### Not yet verified

- On a phone: the release build, upgrading the installed 1.1.3 database, and real-device font fallback. Noto Sans has no ← ↑ → ↓ arrows, so the "→" in change-history lines relies on Android's system font.
- TalkBack, 200% text size and the grayscale review (stage 5).

### Known gaps, carried to later stages

- PDF and Excel exports still use Latin digits and AD dates (stage 4).
- The evening reminder notification shows counts in Latin digits.
- All Nepali wording, including number words, needs a native speaker's review. "पेस्की" is kept for Advance because the owner already knows it.

