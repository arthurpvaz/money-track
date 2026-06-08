# Money Track

Personal finance tracking app for iOS and web. Built with a Go REST API backend and a Flutter frontend sharing a single codebase across platforms.

---

## Features

### Phase 1 — MVP (current)

**Transaction Management**
- Record income and expenses with amount, date, category, description, and payment method (debit, credit, pix, cash)
- Edit and delete transactions
- Transaction list filtered by month with swipe-to-delete

**Accounts / Wallets**
- Create accounts: checking, savings, cash, and investment
- Individual balance per account, automatically updated on every transaction
- Toggle whether an account is included in the total balance
- Consolidated total balance view

**Categories**
- 12 default categories seeded on first run (food, transport, health, leisure, housing, education, clothing, services, etc.)
- Create, edit, and delete custom categories with a color picker

**Monthly Summary**
- Total income, total expenses, and net balance for the selected month
- Month navigation (previous / next)

**Auth**
- Single-user login with bcrypt-hashed password
- JWT authentication with 7-day expiry
- Token stored securely on device (flutter_secure_storage)

**UX**
- Light and dark theme (follows system setting)
- pt-BR number and date formatting
- Works on iOS 17+, web (Chrome/Safari), and macOS desktop

### Phase 2 — Planned
- Credit card control with monthly invoices and installments
- Recurring bills (rent, subscriptions) with automatic entries
- Charts and reports (pie chart by category, balance evolution)
- Month-over-month comparison

### Phase 3 — Planned
- CSV / PDF export
- Subcategories
- Payment due alerts
- iCloud / Google Drive backup

### Investment module — Planned (end of roadmap)
- Portfolio overview with total invested, current value, and return
- Allocation by asset type (fixed income, stocks, REITs, crypto, pension)
- Manual value updates

---

## Architecture

```
money-track/
├── backend/   # Go REST API
└── app/       # Flutter (iOS, Web, macOS)
```

Single-user, backend-first architecture. All data lives on the server. Both iOS and web sync automatically via the REST API over HTTPS. No local-only mode.

---

## Tech Stack

### Backend
| Technology | Purpose |
|---|---|
| Go 1.22 | Language |
| Fiber v2 | HTTP framework |
| GORM | ORM |
| SQLite | Database (single file, zero setup) |
| golang-jwt/jwt v5 | JWT authentication |
| bcrypt | Password hashing |
| Docker | Containerization |

### Frontend
| Technology | Purpose |
|---|---|
| Flutter 3.x (Dart) | UI framework — iOS, Web, macOS |
| Riverpod 2 | State management |
| Dio | HTTP client with auth interceptor |
| go_router | Navigation |
| flutter_secure_storage | JWT token storage |
| intl | pt-BR date and currency formatting |

---

## Project Structure

### Backend

```
backend/
├── cmd/server/
│   └── main.go                      # Entry point — wires all components
├── internal/
│   ├── domain/
│   │   ├── account.go               # Account struct and types
│   │   ├── category.go              # Category struct
│   │   └── transaction.go           # Transaction struct and types
│   ├── repository/
│   │   ├── account_repository.go    # Account GORM queries
│   │   ├── category_repository.go   # Category GORM queries
│   │   └── transaction_repository.go # Transaction queries + monthly reports
│   ├── service/
│   │   └── transaction_service.go   # Business logic: balance update on create/edit/delete
│   └── handler/
│       ├── auth_handler.go          # POST /auth/login
│       ├── account_handler.go       # CRUD /accounts
│       ├── category_handler.go      # CRUD /categories
│       ├── transaction_handler.go   # CRUD /transactions
│       └── report_handler.go        # GET /reports/monthly, /reports/by-category
├── pkg/
│   ├── database/
│   │   └── database.go              # SQLite init, GORM auto-migrate, default category seed
│   └── auth/
│       ├── jwt.go                   # Token generation and validation
│       └── middleware.go            # Fiber auth middleware
├── scripts/
│   └── gen_password_hash.go         # CLI helper to generate bcrypt password hash
├── Dockerfile
└── .env.example
```

### Frontend

```
app/lib/
├── core/
│   ├── api/
│   │   ├── api_client.dart          # Dio instance with JWT interceptor
│   │   └── endpoints.dart           # API URL constants (configured via --dart-define)
│   ├── models/
│   │   ├── account.dart
│   │   ├── category.dart
│   │   └── transaction.dart         # Transaction + MonthlySummary models
│   ├── providers/
│   │   ├── auth_provider.dart       # Auth state (loading / authenticated / unauthenticated)
│   │   ├── accounts_provider.dart
│   │   ├── categories_provider.dart
│   │   └── transactions_provider.dart # Includes selectedMonthProvider + monthlySummaryProvider
│   ├── theme/
│   │   └── app_theme.dart           # Light and dark Material 3 themes
│   └── router.dart                  # go_router with auth redirect guard
├── features/
│   ├── auth/
│   │   └── login_screen.dart
│   ├── home/
│   │   └── home_screen.dart         # Summary card, accounts scroll, recent transactions, FAB
│   ├── transactions/
│   │   ├── transaction_list_screen.dart  # Full list with month selector and swipe-to-delete
│   │   └── add_transaction_sheet.dart    # Bottom sheet for quick entry (<10 seconds)
│   ├── accounts/
│   │   └── accounts_screen.dart     # Account list + create/edit form as bottom sheet
│   └── categories/
│       └── categories_screen.dart   # Category list + create/edit form with color picker
└── main.dart
```

---

## API Reference

All routes require `Authorization: Bearer <token>` except `/auth/login`.

Base path: `/api/v1`

### Auth
```
POST /auth/login
Body: { "username": "string", "password": "string" }
Response: { "token": "string" }
```

### Accounts
```
GET    /accounts
POST   /accounts         Body: { name, type, balance, include_in_total }
PUT    /accounts/:id     Body: { name, type, include_in_total }
DELETE /accounts/:id
```

Account types: `checking` · `savings` · `cash` · `investment`

### Categories
```
GET    /categories
POST   /categories       Body: { name, icon, color }
PUT    /categories/:id   Body: { name, icon, color }
DELETE /categories/:id   (default categories cannot be edited or deleted)
```

### Transactions
```
GET    /transactions     Query: ?month=YYYY-MM  &account_id=  &category_id=
POST   /transactions     Body: { amount, type, date, description, account_id, category_id, payment_method }
PUT    /transactions/:id Body: same as POST
DELETE /transactions/:id
```

Transaction types: `income` · `expense`  
Payment methods: `debit` · `credit` · `pix` · `cash`

### Reports
```
GET /reports/monthly      Query: ?month=YYYY-MM
Response: { total_income, total_expenses, balance }

GET /reports/by-category  Query: ?month=YYYY-MM
Response: [{ category_id, category_name, color, icon, total }]
```

---

## Running Locally

### Prerequisites

- [Go 1.22+](https://go.dev/dl/)
- [Flutter 3.x](https://docs.flutter.dev/get-started/install)
- Xcode (for iOS target)
- Chrome (for web target)

### 1. Backend

```bash
cd backend

# Install dependencies
go mod tidy

# Configure environment
cp .env.example .env

# Generate a bcrypt hash for your password
go run scripts/gen_password_hash.go yourpassword

# Edit .env with your username and the generated hash
# APP_USERNAME=yourname
# APP_PASSWORD_HASH=$2a$10$...

# Run
go run ./cmd/server
```

The server starts on `http://localhost:8080` by default.

### 2. Flutter app

```bash
cd app

# Install dependencies
flutter pub get

# Run on web (Chrome)
flutter run -d chrome \
  --dart-define=API_BASE_URL=http://localhost:8080

# Run on iOS Simulator
flutter run \
  --dart-define=API_BASE_URL=http://localhost:8080

# Run on macOS desktop
flutter run -d macos \
  --dart-define=API_BASE_URL=http://localhost:8080
```

---

## Environment Variables

Copy `backend/.env.example` to `backend/.env` and fill in the values.

| Variable | Required | Description |
|---|---|---|
| `APP_USERNAME` | yes | Login username |
| `APP_PASSWORD_HASH` | yes | bcrypt hash of the password. Generate with `scripts/gen_password_hash.go` |
| `JWT_SECRET` | yes | Secret key for signing JWTs. Use a long random string in production |
| `PORT` | no | HTTP port (default: `8080`) |
| `DB_PATH` | no | SQLite file path (default: `money-track.db`) |

---

## Deployment

### Backend (Docker)

```bash
cd backend
docker build -t money-track-backend .
docker run -d \
  -p 8080:8080 \
  -e APP_USERNAME=yourname \
  -e APP_PASSWORD_HASH='$2a$10$...' \
  -e JWT_SECRET=your-long-random-secret \
  -v $(pwd)/data:/app/data \
  -e DB_PATH=/app/data/money-track.db \
  money-track-backend
```

The server is a single binary with no external dependencies — it runs on any platform that supports Go or Docker. Compatible with [Railway](https://railway.app), [Fly.io](https://fly.io), and [Render](https://render.com).

### Flutter app (iOS)

```bash
cd app
flutter build ipa \
  --dart-define=API_BASE_URL=https://your-server.com
```

### Flutter app (Web)

```bash
cd app
flutter build web \
  --dart-define=API_BASE_URL=https://your-server.com
# Deploy the build/web/ folder to any static host (Netlify, Vercel, etc.)
```

---

## Default Categories

Seeded automatically on the first server run:

**Expenses:** Alimentação · Transporte · Saúde · Lazer · Moradia · Educação · Vestuário · Serviços · Outros

**Income:** Salário · Freelance · Outras receitas

Default categories cannot be edited or deleted. Custom categories can be created freely.
