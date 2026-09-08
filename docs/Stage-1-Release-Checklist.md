# Stage 1 release handoff

Status: implementation and local validation in progress; not approved for production rollout.

## Backend deployment is required before this client

The client now uses `apply_expense_operation`; it does not fall back to unsafe
direct writes. Without the migration, records remain saved locally and sync
enters needs-attention. The older client loses write access after the trust
migration, so coordinate a required client upgrade before applying it to production.

Use a dedicated Supabase test project first. No hosted project was provisioned
or modified during this work. Apply the existing base schema and provenance
migration, then these migrations in order:

1. `supabase/migrations/20260906000100_trust_sync.sql`
2. `supabase/migrations/20260906000200_ai_quota.sql`

Deploy `supabase/functions/ai-gateway/index.ts` with JWT verification enabled.
Set `GEMINI_API_KEY` and `GEMINI_MODEL` in server secrets, not Dart build arguments.
Supabase supplies its URL and public API key to the function environment.
Use a model available to the configured Gemini account. Rotate any Gemini key
previously shipped in an APK using the provider dashboard; source removal alone
cannot revoke a previously exposed credential.

Validate real authenticated users A/B, denied cross-user mutations, response-loss
replay, stale revision conflicts, deleted rows, and Edge Function quota/auth.
Local PostgreSQL tests emulate the database/auth contract; they do not establish
that a hosted project's grants, schema or gateway configuration are correct.

## Local verification commands

- Flutter: `flutter test`
- SQL harness: install `@electric-sql/pglite@0.5.8` under `.local-tools/sql-test`,
  then run `node test/sync_backend_test.mjs` (Node 24).
- AI handler with mocked upstream calls: `node test/ai_gateway_test.mjs` (Node 24).
- Android synthetic integration: set `ORG_GRADLE_PROJECT_STAGE1TEST=true`, then
  `flutter test integration_test/stage1_test.dart -d <device>`.

Android test builds use `com.expenseai.expense_tracker.stage1test`. Verify the
APK application ID before installing. Never uninstall or clear data for the
user's existing `com.expenseai.expense_tracker` app as part of testing.

Build tools were installed under `.local-tools` (gitignored). Java 17 is under
`.local-tools/java/jdk-17.0.20.1+1`; Android SDK under `.local-tools/android-sdk`.
Pass JAVA_HOME and ANDROID_HOME when invoking Flutter on this machine.

## Remaining release checks

- Completed: Pixel 8 debug integration and direct release-mode synthetic test
  execution, including no-key/wrong-key read rejection. Release results were
  observed in process-scoped test logs, not an instrumentation report (the
  desktop Flutter Driver does not support release mode).
- Restart/force-stop, native queue redelivery, key-loss and backup/restore rehearsal
  using only the isolated test application. No real expense data in fixtures.
- Hosted Supabase deployment and authenticated end-to-end sync.
- An explicit diagnostics opt-in test against the intended Firebase project.
  `android/app/google-services.json` exists locally; delivery has not been verified.
  The isolated test variant excludes production Firebase build plugins.
- Production signing configuration. Existing Gradle release builds use a debug
  signing key; do not distribute that as a production release.
- Manual UI verification of sync-health, key/migration error, offline and large-text
  states on Android; targeted widget tests do not replace the device review.

## Known implementation boundaries

- Conflicts are detected and retained, with needs-attention feedback. Automatic
  merging remains deferred. A user-facing conflict reconciliation action is not
  yet implemented; do not claim conflict recovery is complete.
- Retry-only storage recovery preserves inaccessible files. User-authorized
  archive/reset and cloud reconstruction of a permanently lost key remain open.
- Legacy unscoped notification and widget content is quarantined encrypted rather
  than assigned to whichever user next signs in. No raw content enters telemetry.
  A review/retention decision for that quarantine remains open.
- Native inbox is bounded at 200 events and reports overflow. End-to-end capture
  completeness requires the Android event/acknowledgement checks above.
- The device must be unlocked once after reboot for credential-encrypted app
  storage; temporary unavailability must not be treated as empty records.
- Crash diagnostics default off. Only allowlisted codes are reported by the app;
  Firebase still supplies app/device metadata as described in the opt-in UI.

## Rollout / rollback

Retain server receipts and tombstones during Stage 1. Do not prune them until a
retention policy accounts for long-offline clients. Use a staged client rollout
after test-project validation. If migration or integrity checks fail, stop rollout
and ship a compatible forward fix. Never roll back by deleting the encrypted
database or reinstalling a plaintext-only client over migrated records.
