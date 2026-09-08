# Stage 1 progress

## Current implementation — 6 September 2026

Implemented encrypted ledger/outbox, guarded legacy migration, server operation
receipts and revision checks, persisted capped retries, sync-health UI, encrypted
native capture with post-commit acknowledgement, secure session/legacy auxiliary
storage, authenticated AI gateway and opt-in sanitized diagnostics. SQL and Edge
Function deployment remain required; no hosted Supabase project was modified.

Verification so far:

- 23 Flutter tests pass; targeted static analysis is clean. Duplicate late
  acknowledgements cannot regress an already-advanced server revision.
- Local PostgreSQL harness passes replay, payload mismatch, conflict, ownership,
  RLS, tombstone, direct-write rejection and quota checks.
- Mocked AI gateway checks pass authentication, validation, quota and sanitized
  configuration/provider boundaries; no live AI request was made.
- Pixel 8 debug integration passes encrypted save/reopen, pending-operation
  persistence, deletion, missing-key fail-closed behavior and restoration of the
  synthetic key, plus native encrypted widget storage/account clearing.
- Android tools installed locally. Verified isolated test package
  `com.expenseai.expense_tracker.stage1test`; existing app/data untouched.

Stage 1 is not yet release-complete. Release APK builds successfully; direct
execution on Pixel 8 reports passing synthetic tests in process-scoped logs.
The desktop Flutter Driver rejects release mode, so that result is not a driver
or Android instrumentation result. The final release run also passed explicit
no-key and wrong-key schema-read rejection checks (Pixel 8 process 2146,
6 September 2026, 00:26 IST). Native instrumentation result reporting is not
configured; the test framework's final pass was observed in that process's logs.
Hosted authenticated sync/AI, lifecycle/notification delivery and backup rehearsal,
diagnostics opt-in, conflict reconciliation and permanent-key-loss recovery remain
open. See [release handoff](Stage-1-Release-Checklist.md). Historical slice notes
below record earlier states and are not the current remaining-work list.

## Second implementation slice — encrypted save path connected

ExpenseProvider now opens an account-specific ExpenseRepository, runs the legacy
migration before enabling writes, and saves into encrypted Drift storage.
Ledger mutations and immutable outbox operations share a SQL transaction. UI state
is published after commit. Deletes retain local tombstones. Sync acknowledges only
the exact operation and does not overwrite later local edits. Remote refresh is
paginated and discarded if local generation changed while fetching.

Startup failures show a dedicated retry screen instead of an empty ledger; files
are preserved. Add/edit/delete failures retain the form or row and use sanitized
messages. Notification subscriptions start after storage is ready and stop on
sign-out. Account epochs reject stale responses, and repository handles close
after admitted local work completes. Existing legacy store utility is deprecated
and no longer used by the production provider.

Verification: all 19 tests pass. New coverage includes SQL failure during edit/delete,
acknowledging an older edit, stale refresh, concurrent writes, isolated repository
handles, closed-handle rejection, and the recovery screen at 2x text on 320px width.
The two-account test intentionally opens two separate in-memory executors, which
triggers Drift's generic multiple-instance debug warning; they do not share a file.

Remaining: server mutation RPC and revision checks, capped retries, durable native
capture acknowledgement/encryption, auxiliary/session storage encryption, AI proxy,
diagnostics, and Android SDK/device validation. The current native bridge can still
lose events after delivery but before persistence; this slice does not claim that
the native capture pipeline is complete. Recovery currently offers retry and
preserves files; destructive reset/cloud reconstruction is not yet exposed.

The historical first-slice note below describes the earlier unwired foundation.

## First implementation slice — 5 September 2026

Implemented the encrypted database foundation and migration engine. This slice
does **not** switch the live provider from SharedPreferences: wiring the repository,
startup gate and recovery UI is the next slice. The installed app's ledger is
therefore not yet encrypted by this work. Do not release as completed Stage 1.

### Changes

- Compatible dependencies resolved: Flutter 3.41.9 / Dart 3.11.5,
  Drift 2.34.4, drift_dev 2.34.0, sqlite3 3.5.2; lockfile updated.
- sqlite3mc native build hook, with a release-mode cipher check and wrong-key
  check before schema access. No obsolete Flutter SQLite library dependency.
- Account-specific database filenames use SHA-256 of the authenticated user ID.
  Planned path: application support/encrypted_ledger/<account hash>.sqlite.
- Random 256-bit keys persisted through existing flutter_secure_storage 9.2.4
  encrypted Android preferences; key name expense_database_v1_<account hash>.
  Readback verifies key persistence. Existing DB with missing/invalid key fails
  closed. Ordinary sign-out has no key deletion operation.
- Generated Drift tables for local transactions (integer paise plus model payload),
  outbox, migration completion records and capture delivery receipts.
- Legacy import validates the envelope, IDs and amounts, overlays queued intent,
  imports rows/operations/marker in one transaction, reads back after commit,
  and cleans legacy storage only afterward. Cleanup failure retries cleanup only.
- Android manifest and legacy/new backup rules exclude app state from cloud and
  device transfer, including direct-boot storage. Android runtime verification pending.

### Storage inventory driving following slices

| Existing storage | Current content | Required follow-up |
|---|---|---|
| expense_local_state_v1:<user> | Ledger and pending operations | Wire migrator and encrypted repository before enabling new writes |
| pending_notifications / queue (native prefs) | Raw notification bodies; currently unscoped | Encrypted native inbox, ownership and durable acknowledgement |
| FlutterSharedPreferences widget keys | today_spend, monthly_spend, budget_remaining, budget_percent, top_category | Encrypted native snapshot and sign-out clearing |
| salary_day_<user> | Coach salary-day preference | Preserve and secure during auxiliary-cache migration |
| net_worth_starting_balance | Unscoped deferred financial data | Preserve; require ownership decision before associating with an account |
| Supabase default SharedPreferencesLocalStorage | Auth session | Secure session adapter and migration |
| Existing secure storage | App-lock PIN | Preserve existing options/key names; validate key-loss recovery together |
| Theme, currency and reminder preferences | Configuration | May remain ordinary preferences |

### Verification and limitations

Baseline: five existing Flutter tests passed before dependency changes.
Final slice verification: all 13 tests passed; targeted Dart analysis of
lib/data/local and test/encrypted_database_test.dart reported no issues.
New tests cover key reuse/loss, account path identity, monetary precision,
duplicate rejection, corrupt input, SQL rollback, crash after commit/before
cleanup, and encrypted-file reopen with correct/incorrect/missing key.
Host encryption tests exercise the actual SQLite3MultipleCiphers library.
They do not validate Android Keystore behavior.

Flutter doctor reports no Android SDK and no Android device. Android release
build, resource compilation, backup/restore and Keystore checks remain blocked
on that environment setup. No backend deployment or credential changes performed.

### Next implementation slice

Build the serialized per-account repository and startup/recovery gate, then
switch ExpenseProvider to committed DB state. Keep network operations outside
local SQL transactions. Close account handles and cancel listeners on sign-out.
Only then invoke migration automatically. Database opening and migrator callers
must be serialized; the low-level constructors intentionally do not own app
auth lifecycle. Server RPC/revisions, retry coordinator, native queue security,
AI gateway and diagnostics remain outstanding after this foundation slice.
