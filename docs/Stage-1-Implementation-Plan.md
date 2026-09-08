# ExpenseAI implementation plan — Stage 1

Status: implementation started; see Stage-1-Progress.md for completed work and outstanding gates.  
Date: 5 September 2026.  
Scope: Android trust foundation, with existing Midnight Cobalt UI preserved.

## 1. Delivery order

1. Stage 1: encrypted persistence, safe migration, reliable synchronization,
   recovery UI, secure AI boundary and privacy-safe diagnostics.
2. Stage 2: fastest practical manual entry and Android quick-add entry point.
3. Stage 3: capture classification, reconciliation and review.
4. Stage 4: manual-first onboarding and affirmative notification permission flow.
5. Stage 5: complete the screen revamp and consolidate Groups/Goals experiences.

UI quality is a gate in every stage. Stage 5 completes the remaining screens;
it does not postpone design quality in earlier work. HLD and decision records
are updated with each completed implementation slice.

## 2. Repository baseline and boundaries

Read-only inspection found existing, uncommitted work on navigation, budget
onboarding, provenance, a SharedPreferences outbox and an HLD. Preserve it;
Stage 1 builds on that work. Existing tests are not evidence of Stage 1 readiness.
No Android runtime validation was performed during this planning pass.

Observed implementation issues:

- `expense_local_store.dart` converts malformed JSON into empty state, including
  the pending outbox. Migration must read the raw value directly.
- `expense_provider.dart` changes in-memory data before durable writes succeed;
  its sync loop stops at the first failure and has no persisted attempt policy.
- Remote service methods derive ownership from the current session, so ongoing
  operations need explicit account binding and protection against account changes.
- `expense_service.dart` performs physical remote deletes and broadly matches
  strings to fall back when provenance columns appear unavailable.
- Native notification delivery removes queued items after sending to Flutter,
  without waiting for durable acknowledgement; live events are not buffered first.
- Native notification bodies and widget financial summaries use plaintext prefs.
- AI calls run in the client. The existing HLD's build-configuration advice is
  insufficient for a secret API key.

Do not rewrite Provider, remove deferred-feature data, deploy backend changes,
or rotate production credentials as part of planning. Do not claim every domain
is offline-first after migrating only the expense ledger.

## 3. Implementation slices, in dependency order

| Slice | Work and primary files | Completion evidence |
|---|---|---|
| 1A Baseline | Inventory preference keys, DB/auth persistence, SDK/dependency compatibility, backend schema and existing tests; record baseline failures | Reproducible environment and exact storage inventory |
| 1B Encryption | `pubspec.yaml`, new `lib/data/local/app_database.dart`, `database_key_store.dart`, Android backup XML and manifest | Release build uses cipher library; wrong/missing key cannot read data |
| 1C Migration | New `legacy_expense_migrator.dart`; transitional `expense_local_store.dart` becomes migration-only | Crash/restart migration tests pass with unchanged IDs and pending intent |
| 1D Local writes | New `lib/data/expense_repository.dart`; adapt `expense_provider.dart`, `expense.dart` | Ledger change and outbox operation commit atomically |
| 1E Remote protocol | New additive Supabase migration/RPC; adapt `expense_service.dart` | Replay after lost acknowledgement cannot duplicate or overwrite newer intent |
| 1F Sync | New `lib/domain/sync/sync_coordinator.dart`, retry policy and injectable clock/transport | Retry, auth transition and in-flight edit tests pass |
| 1G Native storage | Notification listener, bridge, `MainActivity.kt`, widget service/provider; shared native encrypted storage helper | Persist-before-delivery and acknowledge-after-commit verified |
| 1H Recovery UI | `expense_sync_banner.dart`, new sync-health/recovery screens, Settings and auth lifecycle | Clear, accessible local-save, pending, blocked and recovery states |
| 1I AI + diagnostics | `ai_service.dart`, new Supabase Edge Function, `main.dart`, diagnostics adapter | No Gemini secret in client; sanitized error reporting exercised |
| 1J Release rehearsal | Integration tests, build verification, HLD and rollout instructions | Full Stage 1 gate below passes on Android |

Each slice should be a reviewable change with its tests and HLD update. Commit
boundaries must preserve the user's existing changes without sweeping them into
unrelated work.

## 4. Database and key contract

Use Drift 2.32.0+ and sqlite3 3.x with compatible Flutter/Dart versions verified
in 1A, then pin the resolved lockfile. Add Drift generation/build dependencies.
Do not add `sqlcipher_flutter_libs` or `sqlite3_flutter_libs`.

```yaml
hooks:
  user_defines:
    sqlite3:
      source: sqlite3mc
```

Use one encrypted database per authenticated account, with a random 256-bit key
held by Keystore-backed secure storage. Verify cipher availability in release
code (an assertion alone disappears in release), then apply `PRAGMA key` in
`NativeDatabase.setup` before schema access. Never log keys or interpolate
unvalidated external strings into SQL.

Opening states: new account, ready, migrating, locked/unavailable, corrupt,
key unrecoverable. Existing DB plus absent key is an error, never permission to
generate a new key over it. Distinguish temporary device-lock unavailability
from permanent loss. Specify key aliases and exact filesystem locations in 1A.

Tables:

- `transactions`: stable ID, owner, existing transaction fields and provenance,
  amount in integer paise, currency INR, created/updated timestamps, local
  generation, acknowledged server revision, nullable deletion timestamp.
- `outbox`: stable operation ID, entity ID, immutable payload, operation kind,
  local generation, expected server revision, queue time, attempt count,
  next-attempt time, status and sanitized failure code.
- `migration_runs`: unique migration version, source digest, imported counts,
  completion timestamp; no raw legacy JSON in the marker.
- `capture_receipts`: unique native event ID and processing outcome, for safe
  bridge replay. This is delivery deduplication; fuzzy financial matching is Stage 3.

Validate decimal-to-paise conversion explicitly. Do not silently round malformed
or excessive-precision legacy amounts. Keep compatibility conversion at the
existing model/remote boundary until all consumers use the money value type.

## 5. Migration protocol

1. Serialize initialization per account. Pause legacy writers, refresh, sync and
   capture processing; native events remain in their durable encrypted queue.
2. Open the encrypted DB and check its `shared_prefs_v1` completion marker.
3. If present, skip import and retry only pending legacy cleanup.
4. Otherwise read `expense_local_state_v1:<userId>` directly and validate the
   entire snapshot. Preserve IDs, timestamps, source/review fields and operation IDs.
5. Reconcile pending upserts/deletes over the cached ledger, including operations
   whose entity is absent from the visible cache. Do not enqueue already-synced
   cached rows as new writes. Preserve duplicate-operation ordering or stop on
   an unresolved inconsistency; never discard intent by guessing.
6. In one SQL transaction, import the reconciled state and pending operations,
   verify ID sets, operation payloads, counts and monetary totals, and insert
   the completion marker. Unique IDs are the second duplication guard.
7. After commit, reopen/read back and verify before deleting the legacy key.
   A crash here resumes cleanup only. A failed transaction rolls back the marker too.
8. Start repository subscriptions, capture consumption and sync.

Malformed input produces a recoverable migration error with the original data
retained. Row count alone is not a migration guard. Never use plaintext SQLite
as an intermediate or fall back to plaintext writes after failure. Other users'
legacy data is migrated only within their authenticated account context.

## 6. Local write and remote acknowledgement contract

Repository commands return success only after transaction and outbox commit.
The UI reads committed DB streams. Failed local writes leave the prior visible
ledger intact and explain that saving failed.

Keep an in-flight operation immutable. Later edits receive a new operation ID
and local generation. Unsent operations may be compacted only when that preserves
intent. A response acknowledges its exact operation, never all operations for
the entity; it cannot replace a newer local value.

Prepare an authenticated server mutation RPC with an operation receipt table:
check ownership, recognize already-applied operation IDs, compare expected
revision, apply the write/tombstone, increment revision, record acknowledgement
in one transaction. Repeated delivery returns the existing acknowledgement.
Use server timestamps. RLS and RPC ownership checks must both be tested.

Use additive `updated_at`, `revision`, `deleted_at` and provenance schema changes.
Remote deletes become tombstones; normal reads exclude them. Do not purge
tombstones during Stage 1. Read refreshes must be complete/paginated and merge
with pending local intent; a partial or failed fetch cannot erase cached records.

A revision conflict enters needs-attention; full multi-device merge remains
deferred. Explain that this version assumes one editing device. Do not promise
second-device detection without a separately implemented session registry.

## 7. Sync policy

One coordinator per account; inject repository, remote transport and clock.
Bind requests to the account and auth generation captured at dispatch. Cancel
subscriptions/timers at sign-out; stale responses cannot mutate another account.

- Trigger after local commit, startup/resume, successful reauthentication,
  connectivity recovery and user retry. Connectivity is a hint, not proof of access.
- Initial automatic retry budget: five actual transient request failures, with
  exponential backoff and jitter, capped at five minutes between attempts.
  Persist deadlines across restart. Offline waiting does not consume attempts.
- Rate limiting honors server retry guidance. Authentication errors pause for
  reauthentication. Permission/validation errors need attention immediately.
- One failed entity must not block unrelated entities; preserve order within
  each entity. Cap request concurrency and avoid continuous background loops.
- Exhausted retries retain the operation. Retry caps do not shorten dwell time;
  timely triggers, successful delivery and visible failure handling do.

Show count and oldest pending age. Offer Retry and relevant correction actions.
Do not implement a generic destructive Discard button in Stage 1: removing a
queue item while retaining its visible effect falsely suggests synchronization.
Any future undo-local-change action must reconcile with acknowledged server
state and explain the exact consequence, especially for a delete.

## 8. Native storage, backup and recovery

Use native Keystore-backed authenticated encryption for the notification inbox
and widget snapshot so Kotlin does not need to open Flutter's database. Persist
events before emitting, assign stable event IDs, and remove only after Flutter
commits a processing outcome. Bound retention/size and surface overflow health;
do not silently describe capture as complete after dropping queued events.
Filter irrelevant sources before persistence. Do not store notifications while
signed out or attribute an old account's events to a newly signed-in account.
Migrate existing unscoped buffered events only when ownership can be established;
otherwise require explicit review. No raw notification content in diagnostics.

Widget snapshots retain existing summaries through encrypted native storage,
clear displayed values on sign-out, and show a neutral state when inaccessible.
Audit Coach/net-worth caches and Supabase session persistence too: secure any
sensitive local payload without deleting deferred-domain records or expanding
those features. Cosmetic settings may remain in ordinary preferences.

Set `allowBackup=false`; also supply Android <=11 full-backup rules and Android
12+ data-extraction rules excluding device-bound encrypted state from both
cloud and device transfer. Resolve exact paths from the selected storage backend;
excluding only the secure-storage file leaves an orphaned encrypted database.

Keep encrypted per-account state on ordinary sign-out to preserve pending work;
close it, detach listeners and clear UI/native summaries. Reopen only for the
same authenticated account. Warn about pending changes before an intentional
sign-out. Never delete keys on ordinary sign-out while retained data needs them.

After unrecoverable key loss, retain inaccessible files until the user chooses
reset/recovery, reauthenticate and reconstruct available server records. The app
may be unable to determine the old pending count because it was encrypted:
say that changes not synced before loss cannot be recovered, without inventing
their count. Cloud sync protects only data already acknowledged by the server.

## 9. UI, AI and diagnostics

Create shared Midnight Cobalt state components as needed. Sync-health UI must
distinguish saved locally, syncing, synced, sign-in required and needs attention.
Use human-readable causes and specific actions; raw SQL/auth exceptions stay out
of the interface. Recovery and migration failures cannot masquerade as empty data.
Verify populated/loading/empty/offline/error states where applicable, 48dp
targets, small screens, keyboard behavior and large text for every touched screen.

Route existing AI methods through an authenticated Supabase Edge Function with
server-held Gemini credentials, input limits, timeouts, rate limits and minimal
payloads. Preserve existing public client methods where practical. AI failures
must not block financial commands. Remove client secret usage; separately list
any required production credential rotation and deployment in the handoff.

Use a diagnostics adapter with Crashlytics as the planned backend, subject to
existing Firebase configuration compatibility. Allowlist operation/error codes
and timing/count metrics. Exclude merchant, amount, notes, notification content,
tokens, SQL parameters and user identifiers. Verify consent/privacy settings
before enabling production collection. No raw exception forwarding by default.

## 10. Stage 1 acceptance and rollout

Required automated tests:

- Atomic local add/edit/delete failure and restart; migration crash before commit,
  after commit and before cleanup; corrupt JSON; preserved pending deletes.
- Migration amount conversion, exact IDs/payload preservation and account isolation.
- Lost remote acknowledgement, repeated delivery, edit/delete during in-flight
  upsert, stale refresh and account switch during requests.
- Persisted retry schedule, permanent failure, auth pause, unrelated queue progress,
  conflict handling, paginated refresh and no silent cache clearing.
- RLS/RPC isolation, revision checks, idempotent operation receipts and tombstones.
- Native replay after Flutter crash, acknowledgement after DB commit, wrong account
  routing, encrypted snapshot failure and redacted telemetry.

Required Android release/device checks:

- Cipher present in release; ordinary SQLite/no key/wrong key cannot read the DB.
- Airplane-mode add/edit/delete, force-stop, reopen, reconnect: correct local and
  remote results without duplicate operations or lost changes.
- Keystore temporary unavailability, reinstall/restore, key loss, backup exclusions
  and device transfer behavior; report untested device-specific cases honestly.
- Notification persistence while Flutter is stopped; widget state on sign-out.
- UI accessibility/state review and a release build with no client Gemini secret.

Deployment sequence: validate additive backend migration/RPC in a test environment,
then deploy compatible backend before the client rollout. Rehearse fresh install,
legacy upgrade and restart after interrupted migration. Stop rollout on migration
or integrity failures. Recovery uses a compatible forward fix; do not downgrade
to a plaintext-only binary or delete the encrypted store to make rollback work.

Stage 1 is complete only when these checks pass or a specific external validation
is explicitly reported as outstanding. Update the HLD to the implemented design,
record remaining limitations, and provide exact test/build results. Local unit
tests alone do not establish Android encryption or restore behavior.

## 11. Contracts handed to later stages

- Stage 2: amount is the only required input; date defaults to today, category is
  suggested with safe fallback, optional fields under More details. Widget tap
  opens amount-focused entry. True one-tap saving requires a user-configured
  amount/category preset and undo; arbitrary expenses still require an amount.
- Stage 3: separate transaction kind from category and spending from cash movement.
  Card purchases plus savings-account autopay count as spending once. Include
  autopay-only history, partial payments, refunds/reversals and installment cases.
  EMI classification is in scope; EMI tracking screens and schedules stay deferred.
- Stage 4: let users experience manual entry before optional capture education;
  permission requires a separate affirmative action and a clear manual continuation.
- Stage 5: finish Home/Activity/Groups/Goals and supporting screens using shared
  primitives, real recorded goal contributions and deterministic settlement math.
  Preserve useful Home revamp work; review actual running screens before redesign.

## References and document precedence

This plan incorporates the accepted discussion and supersedes conflicting stage
numbers, deferred-encryption advice and client-secret advice in the existing HLD
and external master prompt. Those documents remain historical context until
updated with implementation; the external master prompt was not modified here.

- [Drift encryption](https://drift.simonbinder.eu/platforms/encryption/)
- [Android backup configuration](https://developer.android.com/identity/data/autobackup)
- [Encrypted preferences backup warning](https://developer.android.com/reference/androidx/security/crypto/EncryptedSharedPreferences)
