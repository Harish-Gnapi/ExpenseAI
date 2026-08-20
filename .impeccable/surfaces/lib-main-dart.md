---
version: 1
slug: "lib-main-dart"
primary_target: "lib/main.dart"
related_targets: []
---

# ExpenseAI Android app

## Scope

The entire authenticated Android application. The dominant mode is **Operate**: users scan their financial position, verify automatically captured activity, and take a focused action.

## Audience and job

Students, fresh graduates, and early-career employees use ExpenseAI to understand where their money went, trust automatic expense capture, settle shared spending, and make progress toward purchases without becoming finance experts.

## Approved direction

Use `.impeccable/mocks/calm-ledger-midnight-cobalt.png` as the visual source of truth. The product is a calm, information-rich ledger with restrained liquid glass—not a neon crypto dashboard.

## Semantic color roles

- Canvas: `#090D14`
- Base surface: `#101722`
- Liquid glass: `#182233` at roughly 72–82% opacity
- Glass border: `#334155`
- Primary action and selection: `#6C8CFF`
- Goal and warning accent: `#FFB86B`
- Success only: `#35C58A`
- Error: `#FF6B78`
- Primary text: `#F7F9FC`
- Secondary text: `#A7B0BF`
- Dividers: `#273244`

## Surface inventory

| Surface | Role | Treatment |
| --- | --- | --- |
| App canvas | Quiet background | Midnight canvas, no atmospheric green or decorative gradient |
| Monthly summary | Primary orientation | Restrained liquid glass, cobalt chart/action accents |
| Transaction activity | Core ledger | Continuous matte list with hairline dividers; no card per row |
| Goal progress | Secondary commitment | Compact glass band; apricot progress only |
| Shared balance | Collaborative finance | Neutral surface; cobalt actions, semantic status colors |
| Bottom navigation | Persistent wayfinding | Five-item glass dock, central Add action, cobalt selection |
| App bars and headers | Orientation | Compact, plain, content-led; consistent safe-area handling |
| Cards and sheets | Grouping | Matte by default; glass reserved for high-value summary surfaces |
| Loading, empty, error | Product states | Calm inline feedback with a clear next action |
| Icons | Recognition | Consistent outline family, 20–24dp, semantic color only |
| Brand mark | Identity | Midnight Cobalt circuit/leaf mark with true transparency |

## Constraints

- Preserve Android system insets, system back behavior, and minimum 48dp touch targets.
- Preserve all current product capabilities while simplifying their presentation.
- Automatic capture leads; goals and shared expenses remain first-class; AI coaching stays supportive.
- Avoid purple gradients, neon glows, excessive glass, card grids, oversized titles, and childish gamification.
- Dark mode is the authoritative visual world. Light mode may remain functional but must not weaken the Midnight Cobalt identity.
