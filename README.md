# Business Payment Register

Offline-first Android app (Flutter) for recording payments made to drivers, labourers, clients and employees, plus separate business expenses (fuel, sacks, food...). English and Nepali.

Everything works without internet. SQLite (Drift) on the phone is the source of truth; the cloud is only a backup copy.

## Run it

```
flutter pub get
dart run build_runner build      # regenerates Drift code (only after schema changes)
flutter gen-l10n                 # regenerates translations (only after .arb edits)
flutter run
```

Cloud backup is optional and off until you give the app a Supabase project:

```
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
```

Only the public (publishable / anon) key belongs in the app. Never put a service-role key in it.

### Setting up Supabase

1. Create a project and run [supabase/migrations/0001_backup_schema.sql](supabase/migrations/0001_backup_schema.sql) in the SQL editor. It creates four tables with Row Level Security (each account sees only its own rows) and a trigger that refuses to replace a row with an older copy.
2. Authentication → Providers: keep Email enabled. If "Confirm email" is on, a new account must confirm its email before the first sign-in.
3. Run [supabase/migrations/0002_sales_schema.sql](supabase/migrations/0002_sales_schema.sql) too (after 0001). It adds the sales tables (customers, products, sales, sale items, incoming payments, cheques, payment allocations, audit log) with the same protections. Until it is run, cloud backup still saves people, payments and expenses and reports "cloud tables missing" for the rest; nothing local is touched.
4. Run [supabase/migrations/0003_payment_goods.sql](supabase/migrations/0003_payment_goods.sql). It adds the goods columns (name, quantity, unit, rate) to `payments`. Until it is run, payments *with* goods details fail to back up (the error is shown on the Backup screen); payments without goods still back up.
   If the Backup screen still says `[PGRST204] Could not find the '…' column … in the schema cache` after a migration, check that the migration ran in the right project, then run `notify pgrst, 'reload schema';` in the SQL editor and back up again.
5. Build with the two `--dart-define` values above.

## How the main pieces work

| Area | Notes |
|---|---|
| Money | Stored as integer paisa (NPR × 100). Shown as `NPR 1,25,000`. |
| Deleting | Payments, expenses and people are never destroyed. Deleting marks them deleted; **Settings › Deleted records** restores them. Deleted items are excluded from every total. |
| Deleting a person | Archive is offered first. Permanent delete needs the person's name typed, and removes the person and their payments together (restorable together). |
| Totals | Always computed from the records, never stored. Total outgoing = payments to people + business expenses (separate tables, so nothing is counted twice). |
| Reminder | After every data change the next 14 evenings' summaries are computed from the database and scheduled (one notification per date, so no duplicates). The plugin's boot receiver restores them after a restart. Exact-alarm permission is optional; without it Android may deliver a few minutes late. |
| Backup file | JSON with a SHA-256 checksum and record counts, validated completely before anything is restored. Restore merges: for each record the newest `updated_at` wins, and nothing local is deleted. |
| Cloud backup | Pull newer rows, merge newest-wins, then push pending rows. A failed backup keeps all local data, records the error and retries with back-off. Home and Backup screens show when records are not backed up. |
| PIN | 4-digit PIN, stored as a salted, stretched hash in Android Keystore-backed storage. 5 wrong tries → 30 s lockout. Optional fingerprint. There is no PIN recovery: restore from a backup after reinstalling. |

## Product sales, customers and cheques

An extension of the payment and expense features, not a replacement.

| Area | Notes |
|---|---|
| Sales | A sale has one or more product lines (quantity × rate per unit). Units (KG, Quintal, Metric Ton, Sack or your own) are kept as entered and **never converted**. Product names and rates are copied into each line, so later renames or rate changes do not alter old sales. Quantity is stored in thousandths, money in paisa. |
| Customers | Each customer has a ledger: sales, payments, pending cheques, product-wise quantities and the balance. A customer with records can only be archived, never destroyed. |
| Money received | Cash and bank transfers count at once. A **cheque counts only after you press Confirm Payment** (actual date, confirmed amount). It is never cleared automatically by date. A bounce puts the amount back on what the customer owes. |
| Outstanding | Sale total − confirmed payments. Pending cheques are shown separately and do not reduce it. |
| Allocation | Every payment is assigned to one or more sales of the same customer; one cheque can settle several sales and a sale can have several cheques. Assigning more than a sale's open amount, or a duplicate cheque (same number and bank), is refused. Money paid beyond the sales is only kept if you switch on **customer credit**. |
| Audit trail | Sale edits and every cheque status change are logged. |
| Home | Shows sales recorded, confirmed incoming, pending cheques and still owed, and **Net confirmed cash = confirmed incoming − (payments to people + expenses)**. |
| Reports | Daily, weekly, monthly sales, customer ledger, product report and cheque list, as PDF and Excel. |
| Cheque photo | Optional, and stays on the phone: it is not included in backup files or cloud backup. |

### Goods on payments to clients

For a client, the payment form has an optional **goods** section: product, quantity, unit and rate per unit. On a normal payment the amount fills in as quantity × rate (type a different amount for a part payment and it is left alone). On an **advance** the same fields are the **promised quantity and agreed rate**, and the form shows how much of the goods value is still to be paid. Units are never converted. The details appear on the payment card, the payment page and the PDF/Excel payment lists.

## Tests

```
flutter test
```

```
flutter test
```

Covers repositories, ledger/daily/weekly/monthly totals, same-name people, archive/delete/restore, expenses without a person, backup round-trip and tamper detection, newest-wins sync between two phones, failed-sync behaviour, the payment and expense entry flows, and the sales module (multi-product totals, instalments by cheque, confirm/bounce, over-allocation, duplicate cheques, credit, audit trail, backup and sync of the new tables, and recording a sale and confirming a cheque on screen).

Not covered by automated tests (need a real phone): notification delivery at the scheduled time and after reboot, fingerprint prompts, the Android share sheet / file picker, and a live Supabase project.

## Known limitations

* Category totals use a person's *current* category; re-categorising someone moves their history with them.
* PDF text for Nepali names uses Noto Sans Devanagari, but complex conjuncts may not shape perfectly in the PDF library. Report labels in PDFs are English.
* Conflicts are resolved per record (newest edit wins), not field by field.
* Cheque photos are not backed up. After restoring on a new phone, the cheque details are there but the photo must be added again.
* Quantities are limited to 9,999,999.999 and a single amount to NPR 99,99,99,999.
* If you remove the goods details from a payment that was already backed up to the cloud, the cloud copy keeps the old goods details until the payment is edited again with goods. The phone and backup files are always correct.
* Android only.
