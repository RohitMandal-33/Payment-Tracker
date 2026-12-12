# Business Payment Register: implementation plan

The repository was empty when work began (no existing code to preserve).

## Key decisions

| Topic | Decision | Why |
|---|---|---|
| Source of truth | SQLite (Drift) on the phone. Cloud is a copy. | Everything works offline. |
| Money | Integer paisa (NPR × 100). Shown with Nepali grouping (1,25,000). | No rounding errors. |
| Deleting | Soft delete (`deleted_at`). Deleted items can be restored from **Settings › Deleted records**. | The spec forbids destroying history. A deleted payment is "voided" and excluded from totals. |
| Deleting a person | Archiving is offered first. A permanent delete needs the name typed. It moves the person and their payments to Deleted records, from which both can be restored together. | Transaction-preservation policy. |
| Payment ↔ person link | `payments.person_id` → `people.id` (UUID, foreign key enforced). | Renaming never disconnects history. |
| Category totals | Use the person's current category. | Simple. Documented limitation. |
| Expenses | Separate tables (`expense_categories`, `business_expenses`). No person needed. | Separate workflow, as the spec requires. |
| Default expense categories | Fixed UUIDs and a fixed seed timestamp. | Restoring on a new phone never creates duplicates. |
| Evening reminder | Each data change recomputes the summaries for the next 14 days and schedules one notification per day. The notification ID is derived from the date (yyyymmdd). | No background code is needed, the summary is accurate at 8 PM, and there are no duplicates. A boot receiver restores the schedule after a restart. |
| Cloud backup | Supabase row-level sync with RLS (`user_id = auth.uid()`). Records carry `updated_at` and a `sync_status`. The server keeps a sequence cursor. A server trigger refuses older updates. | Never overwrites newer data. Restores on a new phone. |
| Local backup | JSON file with format version, counts and a SHA-256 checksum. It is validated before restore and merged by "newest wins". | Portable, and integrity is checked. |
| App lock | Optional 4-digit PIN (salted hash in Android Keystore-backed secure storage), plus optional fingerprint. | Spec §13. |
| Language | English and नेपाली (gen-l10n ARB files). Chosen on first launch. | Spec §3. |
| Demo data | None ships. Tests use in-memory databases. | Spec §17. |

## Phases (all in this delivery)

1. **Foundation**: project, dependencies, theme, router, Drift schema v1 with migration hooks.
2. **People**: add, edit, search, filter by category, archive, safe delete, profile and ledger.
3. **Payments**: 10-second entry screen, Advance/Normal, purpose suggestions, remarks, edit, delete with restore, history with filters and search.
4. **Expenses**: categories (default and custom), entry, history, reports.
5. **Dashboard and reports**: today, category-wise, weekly and monthly breakdown with highest days, individual reports, PDF and Excel export.
6. **Notifications**: daily reminder (8 PM default), configurable, permission handling, tap opens the daily report.
7. **Backup**: local file export and restore. Supabase auth, automatic and manual backup, retry, restore, conflict handling.
8. **Tests**: repositories, calculations, backup round-trip and tamper detection, sync merge rules, reminder content, payment-entry widget flow.
