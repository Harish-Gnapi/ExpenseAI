# ExpenseAI High-Level Design

Status: evolving target architecture  
Last updated: 6 September 2026  
Platform: Android application built with Flutter

Implementation update (6 September 2026): the live expense provider uses the
encrypted Drift repository, automatic legacy migration, atomic ledger/outbox writes,
revision-checked server RPC, capped retries and a startup recovery gate. Native
capture has an encrypted inbox and explicit acknowledgement after ledger commit.
AI calls use an authenticated server gateway; diagnostics are opt-in and sanitized.
These describe implemented code, not a validated hosted deployment. See [Stage 1 progress](Stage-1-Progress.md) for exact implementation and
verification status. The [Stage 1 implementation plan](Stage-1-Implementation-Plan.md)
supersedes older sequencing, optional-encryption and client-secret guidance below.

## 1. Purpose

ExpenseAI helps people early in their financial lives:

1. capture spending with minimal effort;
2. understand what happened and correct uncertain records;
3. coordinate shared expenses; and
4. make measurable progress toward planned purchases.

Automatic transaction capture is the product anchor. AI supports decisions but
is not a separate product or the source of truth for financial records.

## 2. Scope

### Core product

- Automatic notification-based transaction capture
- Manual and receipt-assisted expense entry
- Activity ledger, search, filters, and focused spending insights
- Monthly and category budgets
- Shared-expense groups, balances, and settlement history
- Purchase savings goals, contributions, and contextual coaching
- Authentication, secure local storage, and optional app lock
- CSV/PDF export as secondary utilities

### Outside the active product surface

- EMI tracking
- Section 80C tax tracking
- XP, levels, and a dedicated achievements center
- Net-worth tracking
- Investment and cryptocurrency tracking
- Standalone AI Coach navigation

Existing data for deferred features must not be deleted without a separate
migration and retention decision.

## 3. System context

```mermaid
flowchart LR
    User[ExpenseAI user]
    Android[Android notification listener]
    App[Flutter application]
    Local[(Encrypted local data + sync outbox)]
    Supabase[(Supabase Auth + Postgres)]
    Gemini[Gemini API]
    Exports[Android share sheet]

    User --> App
    Android -->|candidate payment notifications| App
    App <--> Local
    App <--> Supabase
    Gateway[Authenticated Edge Function + quota]
    App -->|minimal goal or receipt context| Gateway
    Gateway -->|server-held credential| Gemini
    App --> Exports
```

The notification listener and local ledger must continue to be useful when
Supabase or Gemini is unavailable. Gemini must never be required to view,
create, edit, delete, or settle financial records.

## 4. Application architecture

```mermaid
flowchart TB
    subgraph Presentation
      Home
      Activity
      Groups
      Goals
      Settings
      AddExpense[Add / edit expense]
    end

    subgraph State
      ExpenseProvider
      BudgetProvider
      GroupProvider
      GoalProvider
      SettingsProvider
      AppLockProvider
    end

    subgraph Domain
      Capture[Capture classification]
      Sync[Sync coordinator]
      InsightsEngine[Deterministic insights]
      Settlement[Settlement calculation]
      GoalPlanner[Goal calculations]
    end

    subgraph Data
      LocalStore[Local stores + outbox]
      Services[Supabase services]
      AI[Optional AI gateway]
    end

    Presentation --> State
    State --> Domain
    Domain --> LocalStore
    Domain --> Services
    Domain -. optional .-> AI
```

### Responsibilities

| Layer | Owns | Must not own |
|---|---|---|
| Presentation | Layout, interaction, navigation, accessible status | Database calls or financial rules |
| Providers | Observable state and use-case coordination | Raw widget styling or SQL details |
| Domain | Classification, reconciliation, calculations, validation | Flutter widgets |
| Local data | Cached records, tombstones, pending operations | Product decisions |
| Remote services | Authenticated API and row mapping | UI state |
| AI gateway | Optional receipt extraction and plain-language suggestions | Authoritative totals or irreversible actions |

The existing Provider architecture remains suitable at the current scale. A
state-management rewrite would add risk without solving the primary product
problems.

## 5. Navigation and information architecture

Primary destinations:

```text
Home | Activity | [Add expense] | Groups | Goals
```

- **Home** answers “What needs my attention?”
- **Activity** contains the ledger, search, filters, review queue, and spending
  insights.
- **Groups** owns shared balances, expenses, members, and settlements.
- **Goals** owns purchase goals, recorded contributions, projections, and
  optional coaching.
- **Add expense** is an action rather than a destination.
- **Settings** contains preferences, security, category management, budgets,
  and exports.

## 6. Transaction lifecycle

### Local-first write path

```mermaid
sequenceDiagram
    actor U as User
    participant UI
    participant P as ExpenseProvider
    participant L as Local store
    participant Q as Durable outbox
    participant S as Supabase

    U->>UI: Add, edit, or delete
    UI->>P: Validated command
    P->>L: Begin transaction; persist ledger or tombstone
    P->>Q: Persist immutable operation in same transaction; commit
    P-->>UI: Saved on this device
    P->>S: RPC with operation UUID and frozen expected revision
    alt sync succeeds
      S-->>P: Server record / acknowledgement
      P->>Q: Remove acknowledged operation
      P-->>UI: Synced
    else unavailable or rejected
      P-->>UI: Saved locally; retry available
    end
```

### Reconciliation rules

1. Transaction UUID is generated on-device and remains stable.
2. Each mutation has a separate immutable operation UUID. Server receipts validate
   identical retries and reject reuse with a different payload.
3. Deletes retain tombstones; persistent server heads prevent stale resurrection.
4. Operations for one entity run in order; a blocked entity does not block others.
   Acknowledging an older operation never removes a newer local edit.
5. Remote refresh is merged with pending local operations before display.
6. A refresh failure preserves the cached ledger and surfaces an offline state.
7. Cache and outbox keys are scoped by authenticated user ID.

### Conflict approach

Current implementation uses expected server revisions. Stale writes remain local
and enter needs-attention instead of silently overwriting another device. The
sync-health sheet shows the blocked operation. Explicit user reconciliation is
still open; automatic field-level merging remains deferred.

## 7. Automatic capture pipeline

```mermaid
flowchart LR
    N[Android notification] --> Guard[OTP and irrelevant-event guards]
    Guard --> Direction[Debit / credit / transfer classification]
    Direction --> Extract[Amount and merchant extraction]
    Extract --> Dedup[Duplicate detection]
    Dedup --> Categorize[Merchant/category suggestion]
    Categorize --> Confidence{Confident?}
    Confidence -->|yes| Ledger[Confirmed transaction]
    Confidence -->|no| Review[Needs-review queue]
    Review --> Correct[User corrects merchant/category]
    Correct --> Ledger
```

Transaction provenance values:

- `manual`
- `notification`
- `receipt`

Review values:

- `confirmed`
- `needsReview`

Permission status and capture health are different signals. The UI should show
notification permission, listener state, last successful capture, and parsing
failures independently.

Raw notification content should not be uploaded or retained longer than needed
for parsing and diagnosis. Any future diagnostic logging must redact account
numbers, UPI identifiers, and message bodies.

## 8. Budgets

ExpenseAI supports two related concepts:

- one overall monthly spending limit; and
- optional category limits used as guardrails.

The overall limit is authoritative for Home progress and spending pace. If an
older account has no overall limit, the app may temporarily fall back to the
sum of category limits. Category limits must not be added to the overall limit.

Budget recommendations should be deterministic when possible. AI may explain a
recommendation but must not fabricate income or recurring obligations.

## 9. Goals and coaching

The Goals domain is the single source of truth for:

- target and deadline;
- recorded contributions;
- remaining amount;
- required weekly or monthly contribution; and
- completion status.

AI coaching is an optional projection attached to a goal. The current separate
Coach goal, manual-saving, streak, and salary-day models should be migrated into
Goals before their provider and tables are retired.

Recorded savings and projected savings must always be visually and
semantically distinct.

## 10. Shared expenses

Groups owns:

- membership;
- shared expenses and allocation method;
- per-member shares;
- net balances;
- settlement records; and
- an immutable audit trail for consequential changes.

Settlement calculations should remain deterministic and covered by unit tests.
UPI launch is a convenience action; ExpenseAI must only mark a balance settled
after explicit user confirmation or verifiable payment acknowledgement.

## 11. Insights

Insights should be computed locally from trusted ledger data whenever possible:

- category breakdown;
- budget versus actual;
- six-month trend;
- high-confidence recurring payments; and
- a small number of actionable observations.

An opaque “financial health score” is not part of the target product. If a score
is retained later, its inputs and weighting must be visible and testable.

## 12. UI architecture and quality bar

Midnight Cobalt is the canonical visual direction. A light accessibility theme
may remain, but additional branded themes are not part of the active scope.

Shared UI primitives should cover:

- app bars and page gutters;
- surface cards and attention banners;
- transaction rows and provenance badges;
- amount, merchant, category, and metadata hierarchy;
- primary, secondary, destructive, and icon actions;
- form fields, sheets, dialogs, and confirmation states;
- loading skeletons, empty states, offline states, errors, and success; and
- minimum 48dp touch targets and large-text resilience.

Screen widgets should compose these primitives rather than define new colors,
radii, gradients, and shadows independently.

## 13. Security and privacy

- Supabase row-level security restricts data to `auth.uid()`.
- Ledger and outbox are account-scoped encrypted Drift databases. Keys are held
  in Keystore-backed storage; missing keys never cause silent database replacement.
- App lock is defense in depth and does not replace encrypted storage.
- Provider secrets stay server-side. Only public client configuration ships in
  the app. Previously shipped secret keys must be rotated separately.
- AI requests should contain the smallest context needed for the requested
  result.
- Financial changes initiated by AI always require explicit user confirmation.

## 14. Storage alternatives

| Approach | Strengths | Weaknesses | Decision |
|---|---|---|---|
| SharedPreferences JSON | Simple legacy format | Whole-document writes, not encrypted | Migration source only for ledger/outbox |
| SQLite/Drift with sqlite3mc | Encrypted transactions, indexes, migrations | Key lifecycle and repository complexity | Implemented for ledger/outbox |
| Isar/ObjectBox | Fast object persistence and simple APIs | Additional tooling and migration considerations | Viable alternative |
| Supabase only | Minimal local code | Loses offline reliability and trustworthy error states | Rejected |

Legacy import and its completion marker commit atomically. Readback precedes
plaintext cleanup; interrupted cleanup does not re-import. Other product domains
must not be assumed migrated simply because the expense ledger is migrated.

## 15. Reliability and observability

Track operational events without sensitive payloads:

- local write succeeded/failed;
- outbox depth and oldest-operation age;
- sync attempt and error class;
- capture parsed/rejected/reviewed;
- duplicate prevented;
- refresh served from cache;
- goal contribution and group settlement failure; and
- app startup duration and uncaught exceptions.

User-facing messages should remain actionable. Internal diagnostics should use
error categories rather than displaying raw backend exceptions.

## 16. Delivery stages

1. Stage 1: encrypted persistence, safe migration, synchronization, recovery,
   secure AI boundary and privacy-safe diagnostics.
2. Stage 2: fast manual entry and Android quick-add entry point.
3. Stage 3: capture classification, reconciliation and review. Installment
   transaction classification does not reopen the deferred EMI-tracking feature.
4. Stage 4: manual-first onboarding and affirmative notification permission flow.
5. Stage 5: finish the screen revamp and consolidate Groups/Goals experiences.

UI quality and relevant validation are gates in every stage. The detailed
[Stage 1 plan](Stage-1-Implementation-Plan.md) is the implementation contract.

## 17. Acceptance scenarios

1. Add, edit, and delete expenses in airplane mode, restart, reconnect, and
   reconcile without duplicates.
2. Lose connectivity during refresh and continue seeing the saved ledger.
3. Capture a confident payment automatically with its provenance visible.
4. Route an uncertain capture to review and confirm it through editing.
5. Complete onboarding and see the entered monthly limit on Home.
6. Find an outstanding group balance and settle it without ambiguity.
7. Record a goal contribution and distinguish actual from projected progress.
8. Complete all core tasks with large text on a small Android screen.

## 18. Open decisions

- Complete user-authorized lost-key recovery and conflict reconciliation flows.
- Define confidence thresholds for notification capture.
- Decide whether income records belong in the same ledger or a separate domain.
- Define retention for raw capture diagnostics.
- Confirm whether light mode is a supported release theme.
- Define migration and eventual deletion timing for Coach, EMI, tax, and
  gamification data.
- Establish the product-specific accessibility and privacy baselines.
