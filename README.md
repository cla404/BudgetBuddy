# BudgetBuddy

A personal expense tracking app that helps you log daily spending, set budgets, and understand your habits through dashboards and smart insights.

## Overview

BudgetBuddy is built for a single user to track day-to-day expenses, stay within budget, and review spending patterns over time. Data is stored in the cloud so your account syncs across sessions and devices.

### Architecture

- **Flutter app** — Clean Architecture (domain → data → presentation), Riverpod, go_router
- **Node.js API** — Express, Drizzle ORM, JWT authentication
- **PostgreSQL** — users, expenses, categories, budgets

## Features

### Authentication

- Register with name, email, and password
- Sign in and sign out
- JWT stored securely on device
- Default categories seeded on signup: Food, Transport, Shopping, Bills, Entertainment, Health, Other

### Expense tracking

- Add expenses with amount, category, date, and optional note
- Edit and delete expenses
- **Home** — today's total, recent transactions, budget progress, quick-add
- **History** — last 30 days grouped by date, swipe to delete

### Budgets

- Set weekly or monthly budgets per category or overall
- Progress bars on home show spent vs limit
- Manage budgets in Settings

### Insights

- Week and month views
- Category breakdown (pie chart) and spending trend (line chart)
- Comparison vs previous period
- Budget over-limit alerts
- AI narrative insights via OpenAI (optional); rule-based fallback when no API key is set

## User flow

1. Sign in or create an account
2. Log expenses as they happen
3. Check home for today's spending and budget progress
4. Open Insights for trends and recommendations
5. Adjust budgets in Settings as needed

## Getting started

### Prerequisites

- Flutter SDK
- Node.js 18+
- PostgreSQL with database `budgetting_app`

### Backend

```bash
cd backend
cp .env.example .env   # set DATABASE_URL, JWT_SECRET; optional AI vars below
npm install
npm run dev
```

API runs at `http://localhost:3000`.

**AI insights (optional)**

Smart Insights use an OpenAI-compatible chat API. Without configuration, the app uses rule-based fallback text.

OpenAI cloud — set in `backend/.env`:

```env
OPENAI_API_KEY=sk-your-key
OPENAI_MODEL=gpt-4o-mini
```

Local Ollama (open source) — install the [Ollama app](https://ollama.com) (recommended on macOS; avoid Homebrew if inference fails), pull a model, then set:

```bash
ollama pull llama3.2
```

Ensure Ollama is running (open the Ollama app or run `ollama serve`).

```env
OPENAI_BASE_URL=http://localhost:11434/v1
OPENAI_MODEL=llama3.2
```

No API key is required for Ollama when `OPENAI_BASE_URL` is set. Restart the backend after changing `.env`.

Run migrations against Postgres (if not already applied):

```bash
psql -h localhost -U postgres -d budgetting_app -f drizzle/0000_initial.sql
```

### Flutter app

```bash
flutter pub get
flutter run
```

**API base URL**

- iOS simulator / macOS / web: `http://localhost:3000`
- Android emulator: `http://10.0.2.2:3000`

Configured in `lib/core/config/api_config.dart`.

## Theme

Material 3 with an emerald green palette (`#10B981`). Defined in `lib/core/theme/app_theme.dart`.

## What it does not include (yet)

- Bank or card linking
- Receipt scanning
- Shared / household budgets
- Dark mode
- Full offline sync
