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
3. Build with the two `--dart-define` values above.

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

## Tests

```
flutter test
```

Covers repositories, ledger/daily/weekly/monthly totals, same-name people, archive/delete/restore, expenses without a person, backup round-trip and tamper detection, newest-wins sync between two phones, failed-sync behaviour, and the payment and expense entry flows.

Not covered by automated tests (need a real phone): notification delivery at the scheduled time and after reboot, fingerprint prompts, the Android share sheet / file picker, and a live Supabase project.

## Known limitations

* Category totals use a person's *current* category; re-categorising someone moves their history with them.
* PDF text for Nepali names uses Noto Sans Devanagari, but complex conjuncts may not shape perfectly in the PDF library. Report labels in PDFs are English.
* Conflicts are resolved per record (newest edit wins), not field by field.
* Android only.
