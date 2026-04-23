# FarmTrack Backend API

Node.js + Express + PostgreSQL REST API for the FarmTrack Malawi system.

## Setup

```bash
cd farmtrack_backend
npm install
cp .env.example .env
# Edit .env with your database credentials
```

## Database

```bash
# Create the database
createdb farmtrack

# Run migrations (creates all tables)
npm run migrate

# Seed with initial data
npm run seed
```

## Run

```bash
npm run dev   # development (nodemon)
npm start     # production
```

## API Endpoints

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| POST | `/api/auth/admin/login` | — | Admin / district officer login |
| POST | `/api/auth/dealer/login` | — | Dealer login |
| POST | `/api/auth/farmer/request-otp` | — | Send OTP to farmer phone |
| POST | `/api/auth/farmer/verify-otp` | — | Verify OTP, get token |
| GET  | `/api/auth/me` | JWT | Get current user |
| GET  | `/api/farmers` | JWT | List farmers (search/filter) |
| POST | `/api/farmers` | Admin/Officer | Register farmer |
| PATCH| `/api/farmers/:id/status` | Admin/Officer | Update farmer status |
| GET  | `/api/coupons` | JWT | List coupons |
| GET  | `/api/coupons/:code` | JWT | Verify coupon (dealer scan) |
| POST | `/api/coupons/redeem` | Dealer | Redeem coupon |
| POST | `/api/coupons/issue` | Admin/Officer | Issue coupons to farmer |
| PATCH| `/api/coupons/:code/block` | Admin | Block coupon |
| GET  | `/api/dealers` | JWT | List dealers |
| POST | `/api/dealers` | Admin | Add dealer |
| PATCH| `/api/dealers/:id/status` | Admin | Update dealer status |
| GET  | `/api/dealers/:id/history` | JWT | Dealer redemption history |
| GET  | `/api/districts` | JWT | District summary stats |
| GET  | `/api/districts/:name` | JWT | District detail |
| GET  | `/api/villages` | JWT | Village stats for a district |
| GET  | `/api/stock` | JWT | Stock levels |
| PATCH| `/api/stock/:id` | Admin | Update stock |
| GET  | `/api/fraud` | JWT | Fraud alerts |
| POST | `/api/fraud` | Admin/Officer | Create fraud alert |
| PATCH| `/api/fraud/:id/resolve` | Admin/Officer | Resolve alert |
| GET  | `/api/audit` | Admin/Officer | Audit log |
| GET  | `/api/analytics/dashboard` | Admin/Officer | Dashboard stats |
| GET  | `/api/analytics/districts` | Admin/Officer | Per-district analytics |

## Default Credentials (after seed)

| Role | Login | Password/PIN |
|------|-------|-------------|
| Admin | admin@moa.gov.mw | Admin@1234 |
| District Officer | sarah.banda@moa.gov.mw | Officer@1234 |
| Dealer | MZ-0041 | 123456 |
| Farmer | any Malawi phone | OTP from `/request-otp` (dev: returned in response) |

## Flutter App Configuration

Change `_base` in each app's `lib/services/api_service.dart`:
- Android emulator: `http://10.0.2.2:3000/api`
- iOS simulator: `http://localhost:3000/api`
- Physical device: `http://<your-machine-ip>:3000/api`
- Production: `https://api.farmtrack.mw/api`
