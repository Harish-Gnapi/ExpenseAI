<div align="center">

# ExpenseAI

### AI-Powered Personal Finance & Wealth Management Platform

Track • Analyze • Optimize • Grow

<br>

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-181818?style=for-the-badge&logo=supabase&logoColor=3ECF8E)
![Gemini](https://img.shields.io/badge/Gemini-AI-blueviolet?style=for-the-badge)

<br>

Built with Flutter, Supabase, Gemini AI, offline-first syncing, advanced analytics, AI coaching, and premium UI systems.

</div>

---

---
# 📸 App Preview

## 🏠 Dashboard

<p align="center">
  <img src="assets/screenshots/home.png" width="250"/>
</p>

---

## 📊 AI Analytics & Insights

<p align="center">
  <img src="assets/screenshots/analytics.png" width="250"/>
  <img src="assets/screenshots/analytics2.png" width="250"/>
  <img src="assets/screenshots/analytics3.png" width="250"/>
</p>

---

## 🤖 AI Savings Coach

<p align="center">
  <img src="assets/screenshots/coach.png" width="250"/>
  <img src="assets/screenshots/coach2.png" width="250"/>
</p>

---

## 🎯 Financial Goals

<p align="center">
  <img src="assets/screenshots/goals.png" width="250"/>
</p>

---

## 👥 Group Expense Splitting

<p align="center">
  <img src="assets/screenshots/group.png" width="250"/>
</p>

---
## ✨ Core Features & Domain Map

### 1. AI Insights & Financial Coaching
* **Gemini-2.5-Flash Integration:** Generates hyper-specific spending insights, actionable savings recommendations, and optimized budget limits based on historical data.
* **Smart Analytics Caching:** Minimizes AI API token consumption and stays within free-tier limits by caching generated metrics in Supabase (`ai_insights` table) with a **strict 24-hour TTL (Time-To-Live)**.
* **Speedometer Financial Health Score:** Measures financial health (0–100) using custom UI canvasses (`financial_health_card.dart` and `insights_painters.dart`) that paint speed-arc dials reflecting budget adherence, salary-to-expense ratios, and savings milestones.

### 2. SMS Transaction Parsing Engine (`NotificationParserService`)
* **Real-time Local Hooks:** Automatically intercepts transaction-related SMS notifications from common banking clients.
* **Advanced Regex Classifiers:** Parses transacted amounts, extracts merchant names, suggests expense categories, detects income (e.g. salary payroll) versus debits, and filters out OTP/verification pins or self-transfers to eliminate redundant entries.
* **Duplicates Protection:** Blocks double-entries by discarding duplicate transaction inputs logged with the same merchant and amount within a rolling 5-minute window.

### 3. Reactive Budgets & Custom Categories
* **Category Limits:** Enables users to establish monthly caps across core expense categories.
* **Dynamic Custom Categories:** Empowers users to create categories with personalized hex colors and Material Icons stored dynamically in Supabase.
* **Visual Gauges:** Provides smooth color-transitioning progress indicators and active remaining balances to enforce spend discipline.

### 4. Goals Tracker & Gamification
* **Milestone Progressions:** Tracks targeted savings goals using nested payments/contributions histories.
* **Level & Badges System:** Promotes healthy financial behaviors through gamified XP thresholds. Users earn achievement badges and experience points (XP) based on actions like logging consecutive expenses, staying within budget limits, and completing savings goals, celebrated on the UI with confetti micro-interactions.

### 5. Equated Monthly Installments (EMI) Scheduler
* **Debt Calendars:** Manages EMIs, calculating interest rates, remaining tenure months, and outstanding loan values.
* **Automated Payments Integration:** Generates single-tap options to log individual EMI terms as actual transaction items inside the spending log.

### 6. Section 80C Tax-Saving Optimizer
* **Fiscal Target Gauges:** Compares cumulative tax-deductible investments (such as ELSS, NPS, EPF, Life Insurance) against standard Indian Section 80C thresholds (₹1,50,000 cap).
* **AI Recommendations:** Suggests investment amounts to minimize net tax obligations.

### 7. Shared Groups Bill Splits
* **Multiplayer Split Options:** Simplifies shared expenditures (e.g. house bills, trips) through custom percentages, unequal amounts, or equal divisions.
* **Debt Settlement Graph:** Automatically calculates minimized transactional settlements to resolve group debts.

### 8. Premium Secure Auth Lock
* **Local Biometrics:** Integrates local authentication locks using fingerprints/FaceID.
* **Hardware Storage Keys:** Stores secure local pins using secure encrypted registers (`flutter_secure_storage`) to prevent physical data tampering.

### 9. Export Statements Engine
* **PDF Invoicing:** Renders multi-page, formatted financial reports containing spending breakdowns, data summaries, and monthly trends.
* **Share Sheet Interactivity:** Uses Native Printing libraries to share and print PDF records directly.

### 10. AI Savings Coach & Streak Progression
* **Personalized Month-wise Plans:** Leverages `gemini-2.5-flash` to calculate month-by-month savings breakdowns, custom budget guidelines, and dynamic safety margins based on target amounts and deadlines.
* **Smart Mid-Month Proration:** Detects mid-month setups and automatically scales down the initial month's savings target to ensure expectations remain realistic and achievable.
* **Adaptive Multi-Tier Data Engine:** Tailors AI coaching context dynamically by classifying users into three data tiers (`actual` for 3+ months, `partial` for 1 week to 3 months, and `self_reported` for new users).
* **Auto-Upgrade & Deletion Guard:** Automatically upgrades the coaching context to `actual` data analysis once the user logs 4+ weeks of real transactions (celebrated with a premium UI banner), and gracefully rolls back to `self_reported` via a deletion guard if transactions are purged.
* **Granular Weekly AI Nudges:** Synthesizes weekly spending patterns to deliver highly targeted merchant-level and category-level alerts, identifying specific areas where spending exceeds typical weekly averages.
* **Timezone-Aware Savings Streaks:** Evaluates savings goals at the end of each week (adjusted accurately using the user's local timezone via the `timezone` library) against prorated targets.
* **Gamification & Confetti Celebrations:** Rewards consistent savings streaks with XP increments (50 XP weekly) and milestone rewards (up to 1000 XP) that unlock exclusive badges (`consistent_saver`) and trigger high-fidelity confetti animations.

---

## 🛠️ Technical Stack & Dependencies

The system stack is structured on Flutter, utilising Provider state containers and Supabase serverless databases. Below is a specification of active dependencies declared in [pubspec.yaml](file:///d:/CODE/Expense/pubspec.yaml):

| Dependency Package | Active Version | Architectural Role |
| :--- | :--- | :--- |
| **`flutter`** | *SDK dependent* | Multiplatform visual render framework. |
| **`provider`** | `^6.1.1` | Unified, multi-provider state management. |
| **`uuid`** | `^4.3.3` | Generates RFC4122 UUIDs for offline-first optimistic ID declarations. |
| **`fl_chart`** | `^0.68.0` | Powers highly interactive sparkline charts and monthly financial dashboards. |
| **`supabase_flutter`** | `^2.3.4` | Connects backend PostgreSQL database, user authentication sessions, and real-time tables. |
| **`shared_preferences`** | `^2.2.2` | Local non-volatile key-value cache (biometrics state, settings, general UI locks). |
| **`intl`** | `^0.19.0` | Formats local Indian Rupee currencies (₹) and calendar dates. |
| **`google_fonts`** | `^6.2.1` | Renders clean typography (e.g., *Outfit*, *Inter*) for a high-end feel. |
| **`path_provider`** | `^2.1.4` | Provides local directory handles for local file caching. |
| **`google_generative_ai`** | `^0.4.6` | Direct REST SDK client wrapper connecting to Google's Generative AI `gemini-2.5-flash` API. |
| **`image_picker`** | `^1.1.2` | Facilitates local receipts/screenshots capture for Gemini OCR processing. |
| **`animations`** | `^2.0.11` | Provides Material motion patterns and micro-page routes transitions. |
| **`shimmer`** | `^3.0.0` | Standard shimmer placeholder layouts for loading states. |
| **`firebase_core`** / **`firebase_messaging`** | `^2.27.0` / `^14.7.10` | Manages server push alerts and background system triggers. |
| **`flutter_local_notifications`** | `^17.0.0` | Emits local transaction warnings, custom budget thresholds, and background notices. |
| **`pdf`** / **`printing`** | `^3.10.8` / `^5.12.0` | Standard libraries formatting financial spreadsheets and triggering Native print sharing. |
| **`local_auth`** | `^2.1.8` | Hooks native fingerprint scanner, FaceID, or fallback pin pad. |
| **`flutter_secure_storage`** | `^9.0.0` | Keychain-wrapped storage for database authentication secrets. |
| **`confetti`** | `^0.7.0` | Celebratory canvas confetti painter for gamification triggers. |
| **`timezone`** | `^0.9.2` | Translates chronological local zones for exact budget triggers. |
| **`table_calendar`** | `^3.1.2` | Comprehensive interactive calendar layouts for EMI projections. |
| **`url_launcher`** | `^6.2.5` | Launches external browsers for banking utilities. |

---

## 📂 Folder Worktree & Source Map

The following visual directory map details the architectural location and responsibilities of the `lib/` directory contents:

```text
lib/
├── app_theme.dart               # Core design system configurations, defining palettes, visual tokens & fonts
├── main.dart                    # Application entry point; initializes Supabase, Firebase, and registers 12 Providers
│
├── models/                      # Type-safe data schema structures (Serialization & Deserialization)
│   ├── achievement.dart         # Represents gamification levels, badge metrics, and progress thresholds
│   ├── budget.dart              # Month-wise category limit schemas
│   ├── category.dart            # Native pre-defined categories (Food, Bills, etc.) with icons & colors
│   ├── coach_goal.dart          # Represents the savings goal, deadline, current streak, checked timestamps, and source tier
│   ├── coach_profile.dart       # User profile containing self-reported monthly estimates and upgrade statuses
│   ├── custom_category.dart     # User-defined category overrides
│   ├── emi.dart                 # EMI terms calculation models
│   ├── expense.dart             # Core transactional record database entity schema (offline optimistic sync support)
│   ├── goal.dart                # Financial target parameters with objective milestones
│   ├── goal_contribution.dart   # Nested individual milestone logs towards targets
│   ├── group.dart               # Split group entity structures
│   ├── salary_history.dart      # Historical registers tracking client base payouts
│   ├── split_expense.dart       # Debt distribution mappings
│   ├── split_member.dart        # Group member definitions
│   └── tax_saving.dart          # Tax investment types (80C, NPS, etc.)
│
├── providers/                   # Unified state managers (Extending ChangeNotifier for reactive UI bindings)
│   ├── app_lock_provider.dart   # Manages biometric auth locking cycles & secure storage pins state
│   ├── budget_provider.dart     # Monitors reactive category budgets and warning boundaries
│   ├── coach_provider.dart      # State manager for savings goal setups, proration calculations, and weekly nudges
│   ├── custom_category_provider.dart # Synchronizes dynamic category registers
│   ├── emi_provider.dart        # Manages loan tables, repayment notifications, and logs installments
│   ├── expense_provider.dart    # Optimistic local state syncing controller; handles timeouts & database fallbacks
│   ├── gamification_provider.dart # Manages badges achievements and numerical player levels
│   ├── goal_provider.dart       # Tracks progress towards savings targets
│   ├── group_provider.dart      # Manages group expenses, unequal divisions, and debt graphs settlement
│   ├── settings_provider.dart   # Controls generic currency layouts and system parameters
│   ├── tax_provider.dart        # Tracks Section 80C levels
│   └── theme_provider.dart      # Toggles between Light, Slate, and Premium Dark Modes
│
├── screens/                     # UI Views (Scaffolds and state consumption layers)
│   ├── achievements_screen.dart # Gamification display showcasing badges and levels progress
│   ├── add_expense_screen.dart  # Contextual transaction inputs, receipt capture OCR triggers, and SMS parses
│   ├── budget_screen.dart       # Dashboard controlling active budget structures and limits
│   ├── categories_screen.dart   # Interface creating custom spending categories
│   ├── edit_expense_screen.dart # Form validating updates to existing transactions
│   ├── emi_screen.dart          # View adding, paying, and tracking debt instruments
│   ├── goals_screen.dart        # Dashboard visualizing goal milestones and contributions
│   ├── groups_screen.dart       # Interactive board managing group split records and minimal debt settlements
│   ├── home_screen.dart         # Main hub featuring summary dashboards, cards, quick logs, and nav bars
│   ├── insights_screen.dart     # Premium analytics panel; handles speedometer gauge charts, AI advice & predictions
│   ├── lock_screen.dart         # Screen intercepting app opens, prompting biometric locks or secure pins
│   ├── onboarding_screen.dart   # Dynamic walkthrough introducing system features to new users
│   ├── settings_screen.dart     # Configures dark modes, security preferences, and system parameters
│   ├── split_bill_screen.dart   # Bill splitter tool
│   ├── tax_screen.dart          # Displays Section 80C progression bars and tax advice
│   ├── transactions_screen.dart # Log of historical transactions with search, category filtering, and export triggers
│   └── auth/                    # Supabase user authentication flows
│       ├── login_screen.dart    # Login validation & security locks
│       └── signup_screen.dart   # New account signup workflow
│
├── services/                    # Infrastructure Layers, Supabase Client APIs & AI Integrations
│   ├── ai_service.dart          # Connects to gemini-2.5-flash with structured prompts and a 24-hour cache
│   ├── app_lock_service.dart    # Calls local biometrics and registers secured keypads
│   ├── budget_service.dart      # Synchronizes monthly budget goals to database
│   ├── coach_service.dart       # Manages database CRUD for goals/profiles, data tiering, auto-upgrade engine, and timezone-aware streak checks
│   ├── csv_export_service.dart  # Formats transactions log into raw CSV text
│   ├── custom_category_service.dart # CRUD operations for custom transaction items
│   ├── emi_service.dart         # EMI transaction integrations
│   ├── expense_service.dart     # Database CRUD for transactions; governs 5s timeouts
│   ├── goal_service.dart        # Synchronizes goals and contribution sub-logs
│   ├── group_service.dart       # Syncs split records and balances
│   ├── home_widget_service.dart # Updates local home widgets
│   ├── insights_service.dart    # Calculates category metrics
│   ├── net_worth_service.dart   # Combines assets, EMIs, and savings to track net worth
│   ├── notification_bridge_service.dart # Interfaces background Android listener and notification parses
│   ├── notification_parser_service.dart # Direct SMS parsing engine containing financial regex models
│   ├── pdf_report_service.dart  # Generates styled tax summaries and spending sheets in PDF formats
│   ├── push_notification_service.dart # Hooks external FCM setups
│   ├── salary_service.dart      # Records historical salary data
│   ├── split_service.dart       # Settles split calculations
│   ├── subscription_service.dart# Manages subscriptions
│   ├── supabase_service.dart    # Instantiates the global Supabase client
│   └── tax_service.dart         # Tracks investment entries
│
├── utils/                       # Common utilities and validators
│   ├── constants.dart           # Global constants (Gemini API keys, visual themes, gradient configurations)
│   ├── formatters.dart          # Converts dates and currency displays (₹)
│   └── transitions.dart         # Provides clean Material animations page routing transitions
│
└── widgets/                     # Reusable UI widgets
    ├── animated_counter.dart    # Interpolates text values to animate financial counters
    ├── bottom_nav.dart          # Custom glassmorphic nav bar with micro-icons
    ├── category_chip.dart       # Filtering chips
    ├── coach_goal_setup_widget.dart # Configuration form for saving targets and self-reported estimations
    ├── coach_nudges_widget.dart # Renders actionable weekly tips, category trends, and merchant warning flags
    ├── coach_plan_widget.dart   # Paints structured monthly target breakdowns and dynamic safety margin projections
    ├── coach_streak_widget.dart # Displays timezone-aware streak metrics and milestone reward configurations
    ├── expense_card.dart        # Renders a transaction row with category icons, notes, and values
    ├── financial_health_card.dart # UI card displaying speedometer arc dial rating gauges
    ├── insights_painters.dart   # CustomPainter canvas drawing circular speedometer gauges and dial needles
    ├── insights_widgets.dart    # Summary bars
    ├── notification_widgets.dart# Inline banners warning users of parsed pending SMS transactions
    ├── savings_advice_card.dart # Glassmorphic cards rendering AI coaching text
    ├── shimmer_loading.dart     # Skeletons mapping active components
    ├── spending_prediction_card.dart # AI spending predictions layout
    └── summary_card.dart        # Displays monthly spending ratios and income metrics
```

---

## 🤖 AI-Agent Developer Guidelines (KT Reference)

When modifying or expanding this codebase, strictly adhere to the following architectural guidelines to preserve system integrity and performance:

### 1. Database Architecture & Supabase Schemas
The remote database is powered by Supabase. Ensure you maintain compliance with Row Level Security (RLS) policies. Every table contains a `user_id` referencing `auth.users(id) on delete cascade` and must enforce user-specific isolation.

Below are the primary tables active in the system:
* **`profiles`**: Links user emails and names to system auth profiles.
* **`transactions`**: Primary log containing transactional values. Contains an optional `merchant` keyword text, `category` label, and `custom_category_id` references.
* **`custom_categories`**: Custom category overrides including font details and BigInt colors.
* **`budgets`**: Tracks spending limits, uniquely constrained by `unique (user_id, category, month, year)`.
* **`merchant_rules`**: A global and user-specific dictionary mapping lowercase merchant keywords (e.g. `'zomato'` $\rightarrow$ `'food'`) to primary expense categories. Pre-seeded with top Indian brands (Swiggy, Ola, Blinkit, Nykaa, Airtel, etc.).
* **`subscriptions`**: Stores recurring bills detected by the system, constrained by `unique (user_id, merchant, amount)`.
* **`emis`**: Loan details including `principal`, `interest_rate`, `tenure_months`, `paid_months`, and `active` status.
* **`financial_goals`** & **`goal_contributions`**: Milestones tracking active savings progress.
* **`coach_goals`**: Stores the user's active savings coach targets, current weekly streaks, source tier classifications, and timestamp markers.
* **`coach_profile`**: Profiles the user's monthly income and category estimates for initial AI onboarding and tier transitions.
* **`tax_savings`**: Investment logs matching specific financial years (e.g. `'2026-2027'`).
* **`salary_history`**: Tracks monthly earnings, constrained by `unique (user_id, month, year)`.
* **`ai_insights`**: AI results cache containing `insight_text` (JSON), `type`, and `created_at` records.

### 2. Offline-First Optimistic Syncing Pattern
To guarantee an ultra-responsive interface, the `ExpenseProvider` employs a robust optimistic updating flow. **Do not modify this pattern.** It follows a strict sequence:
1. **Local Action First:** The system generates a fresh client-side RFC4122 UUID (`Uuid().v4()`), builds an optimistic model instance, prepends it to the active memory array, recalculates derived values (such as spending sums), and immediately triggers `notifyListeners()` to update the UI.
2. **Network Syncing:** The system invokes the service database handler (e.g. `ExpenseService.addExpense()`), which runs the remote Postgres operation.
3. **Timeout Safeguards:** All network transactions are constrained by a **strict 5-second timeout limit** (`.timeout(Duration(seconds: 5))`).
4. **Error Handling & State Recovery:**
   * If a `TimeoutException`, `SocketException`, or related network latency error is caught, the optimistic update is kept in memory. The system logs the latency event and completes the operation gracefully without blocking the user.
   * If a hard constraint failure (e.g. database schema check violation or authorization error) occurs, the optimistic entry is rolled back. The provider removes the item from memory, recalculates state values, calls `notifyListeners()`, and rethrows the error for visual snackbar reporting.

### 3. SMS Transaction Parser Architecture
The `NotificationParserService` extracts transactional details from incoming notification strings using precise regular expressions. Key rules to remember:
* **Skip OTP/Auth Codes:** Ignores any messages matching `_otpPattern` (e.g. password, pin, auth code) to prevent parsing secure verification codes.
* **Skip Self Transfers:** Ignores credit card payments or transfer transfers matching `_selfTransferPattern` (e.g. card payment, transfer to self, CC bill).
* **Handle Income Verb Priority:** Matches credit-specific strings (e.g. `credited`, `refund`, `cashback`, `salary`) to label them as income. A `_strongCreditPattern` ensures salary deposits are correctly classified as income even if bank alerts contain debit-like keywords (such as "debit card").
* **Filter Noun Debits:** Before checking transaction verbs, the parser strips out structural phrases like "debit card" or "debit account" using `_nounDebitPattern`. This ensures the main verb is parsed correctly.
* **Extract Merchants:** Employs progressive matching (`_merchantPatterns`) checking boundaries around triggers like `at`, `to`, `paid to`, `sent to`, or `VPA` markers.

### 4. Gemini AI Integration Flow (`AIService`)
The system routes data queries through `gemini-2.5-flash` using custom JSON prompt payloads. Keep these rules in mind:
* **Token Reduction:** Spending details are summarized into a compact, low-token context string via `buildContext()` before calling the AI API. This summary includes the last 30 days of transactions, 3-month category averages, and the 10 most recent transactions.
* **Strict Schema Outputs:** The system requires valid JSON outputs without markdown fences. Prompts explicitly specify the expected schema (e.g., `insights` list under 70 characters, specific `savings_advice` strings, and category-level `budget_suggestions`).
* **Caching Strategy:** Insights are cached in the `ai_insights` table. Before sending calls to Google, the system checks this table for a record created within the last 24 hours. This minimizes API costs and avoids rate limits.

### 5. Layout and Visual Overflow Guidelines
The UI utilizes high-fidelity custom painters and components. To prevent rendering overflows under varying device dimensions:
* **Speedometer Painters:** Custom arcs (painted in `insights_painters.dart`) must wrap canvas parameters securely within dedicated `LayoutBuilder` blocks or fixed constraints to prevent text scaling issues.
* **Data Sparklines:** Always wrap `LineChart` and custom graphs inside responsive containers (e.g. `SizedBox` with defined height, nested under `Expanded` or `Flexible` structures).
* **Text Safeguards:** For cards displaying transaction details or AI recommendations, wrap text widgets with `Expanded`/`Flexible` and apply appropriate `maxLines` and `TextOverflow.ellipsis` rules to prevent horizontal layout overflows.

### 6. PDF Rendering and Sharing
When generating financial PDF statements (`pdf_report_service.dart`), the system creates standard document flows using safe fonts. Renders must always use unique table column widths and wrap complex widgets inside `pdf.KeepTogether` blocks to prevent page-break rendering errors.

### 7. AI Savings Coach & Streak Architecture
The AI Savings Coach module combines dynamic model configurations, contextual data tiering, auto-upgrade triggers, deletion safety guards, and gamified streak evaluations. Key rules to remember:
* **Context-Driven Data Tiering (`classifyDataTier`):** Classifies the user's transactional context into `actual` (3+ months span), `partial` (1 week to 3 months span), or `self_reported` (less than 1 week span). The UI and AI insights adapt seamlessly depending on this tier.
* **Auto-Upgrade Trigger:** Automatically upgrades the data source to `actual` once the user reaches 4+ weeks of real data, prompting a premium upgrade banner and re-fetching the Gemini-generated plan using actual spending context instead of estimates.
* **Deletion Revert Guard:** If the user deletes historical transactions such that they no longer qualify for an upgraded tier, the system immediately downgrades the state back to `self_reported` to avoid null rendering states or context inaccuracies.
* **Smart Mid-Month Proration:** When setting up a savings target mid-month, the system dynamically calculates the remaining days and prorates the first month's savings goal so that the user's targets are realistic.
* **Timezone-Aware Streak Checks:** Savings streaks are validated using the user's local timezone via the `timezone` package to prevent multi-timezone synchronization issues. It evaluates the prior week's actual expenses against the prorated weekly savings target.
* **Gamification Hook & Confetti Celebrations:** Increments of valid weekly streaks automatically allocate experience points (50 XP standard, with milestones of 200, 500, or 1000 XP) and award the `consistent_saver` badge through the `GamificationProvider`, triggering a local confetti celebration animation.

---

This documentation should provide any onboarding AI model or developer with the comprehensive context needed to understand, run, and scale this personal finance platform. Maintain this high standard of system architecture and coding style across all future enhancements.
=======
# ExpenseAI
AI-powered personal finance &amp; wealth management platform built with Flutter, Supabase, and Gemini AI.

