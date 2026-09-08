<div align="center">
  <img src="assets/banner.png" width="100%" />
</div>

<br>

<div align="center">

# 🚀 ExpenseAI

### Automatic spending, shared expenses, and purchase goals

Capture • Understand • Settle • Save

<br>

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-181818?style=for-the-badge&logo=supabase&logoColor=3ECF8E)
![Gemini](https://img.shields.io/badge/Gemini-AI-blueviolet?style=for-the-badge)

</div>

---

# ✨ Core Features

- 🔔 Automatic Android Transaction Capture
- 💸 Local-First Expense Ledger
- 🔎 Transaction Search, Filters & Review Queue
- 📊 Monthly and Category Budgets
- 👥 Group Expenses and Settlements
- 🎯 Purchase Savings Goals
- 🧾 Receipt-Assisted Expense Entry
- 🔒 Biometric Security
- 📄 PDF Statement Exports

AI is used as optional support for receipt extraction and contextual goal
guidance. It is not required for the core ledger.

See [the high-level design](docs/ExpenseAI-HLD.md) for architecture, tradeoffs,
and the staged delivery plan.

---

# 📸 App Preview

## 🏠 Dashboard

<p align="center">
  <img src="assets/screenshots/home.png" width="300"/>
</p>

---

## 📊 AI Analytics & Insights

<p align="center">
  <img src="assets/screenshots/analytics.png" width="300"/>
  <img src="assets/screenshots/analytics2.png" width="300"/>
</p>

<p align="center">
  <img src="assets/screenshots/analytics3.png" width="300"/>
</p>

---

## 🤖 AI Savings Coach

<p align="center">
  <img src="assets/screenshots/coach.png" width="300"/>
  <img src="assets/screenshots/coach2.png" width="300"/>
</p>

---

## 🎯 Financial Goals

<p align="center">
  <img src="assets/screenshots/goals.png" width="300"/>
</p>

---

## 👥 Group Expense Splitting

<p align="center">
  <img src="assets/screenshots/group.png" width="300"/>
</p>

---

# ✨ Core Features & Domain Map

## 🤖 Supportive AI

- Receipt field extraction
- Contextual savings-goal guidance
- Deterministic fallbacks when AI is unavailable

## 💬 SMS Transaction Parsing Engine

- Real-time Banking SMS Detection
- Regex-Based Merchant Classification
- Income vs Expense Detection
- Duplicate Transaction Prevention
- OTP & Self-Transfer Filtering

## 💸 Smart Budgeting System

- Reactive Monthly Budgets
- Dynamic Custom Categories
- Spending Gauges & Visual Analytics
- Real-time Remaining Balance Tracking

## 🎯 Purchase Goals

- Recorded contribution history
- Remaining amount and deadline tracking
- Required weekly or monthly contribution
- Optional milestone celebration

## 🤝 Group Expense Splitting

- Equal / Unequal Splits
- Debt Settlement Calculations
- Shared Group Management
- Split History Tracking

## 🔐 Security & Privacy

- Local Biometrics
- Secure Pin Lock
- Encrypted Secure Storage
- Durable local expense cache and sync outbox

---

# 🛠️ Technical Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform frontend |
| Supabase | Backend & Realtime Database |
| Gemini AI | AI Insights & Coaching |
| Provider | State Management |
| Firebase Messaging | Push Notifications |
| fl_chart | Analytics Visualizations |
| local_auth | Biometrics |
| pdf & printing | Financial Reports |

---

# 📂 Project Structure

```text
lib/
├── models/
├── providers/
├── screens/
├── services/
├── widgets/
├── utils/
└── main.dart
```

---

# ⚡ Architecture Highlights

- Offline-First Optimistic Syncing
- AI Insight Caching Layer
- Gemini Structured JSON Responses
- Timeout Recovery Handling
- Supabase Realtime Synchronization
- Timezone-Aware Savings Streaks
- High-Performance Custom Painters

---

# 🔮 Future Roadmap

- 🔐 Encrypted structured local database
- 📱 Refined Home Screen Widgets
- 🌍 Multi-Currency Support
- 🏦 Bank API Integrations
- 📅 Smart Subscription Detection

---

# 📜 License

MIT License

---

<div align="center">

### Built with ❤️ using Flutter, Supabase & Gemini AI

</div>
