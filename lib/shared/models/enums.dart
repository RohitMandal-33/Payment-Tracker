/// Core enums shared by the database, domain and presentation layers.
///
/// The `name` of each value is what is stored in SQLite and in backups, so
/// values must never be renamed. Add new values at the end only.
library;

enum PersonCategory { driver, labour, client, employee }

enum PaymentType { advance, normal }

/// Whether a record has been copied to the cloud backup.
enum SyncStatus { pending, synced }
