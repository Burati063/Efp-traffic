# Ethiopian Federal Police — Traffic Penalty Management System

A bilingual (English / አማርኛ) traffic penalty system for the Ethiopian Federal Police Traffic Police:

| Part | Stack | Path |
|---|---|---|
| Traffic Police mobile app | Flutter + Riverpod + SQLite offline queue | `mobile/police_app/` |
| Citizen mobile app | Flutter + Riverpod + Chapa payment flow | `mobile/citizen_app/` |
| Shared mobile core | Dart package (auth, catalogue, penalties, payments, i18n, theme, widgets, EFP logo) | `mobile/packages/efp_core/` |
| Web admin (not Flutter) | Next.js 15 + React 19 + TypeScript + Tailwind (static export) | `web-admin/` |
| Database, Auth, Edge Functions | Supabase (PostgreSQL, RLS, Deno Edge Functions) | `supabase/` |
| CI / APK builds | GitHub Actions | `.github/workflows/` |
| Demo account seed | Node script using Supabase Admin API | `scripts/bootstrap-demo.mjs` |
| Deployment guide | Free-tier deployment and installation steps | [`DEPLOYMENT.md`](DEPLOYMENT.md) |

## What is implemented

### Police app (`mobile/police_app`)
- Officer sign-in with **Police ID + password** (maps to `<id>@officer.efp.local`), session restore, sign-out.
- Home dashboard: issued today, pending sync count, online/offline status, recent penalties, sync banner.
- **Manual penalty**: driver details, category, offence, editable amount bounded by category min/max, date, vehicle type, SMS language, notes.
- **Automatic penalty**: fuzzy driver search by name, licence number or phone → select driver → auto-filled form.
- Reads categories, offences, fines and ranges from Supabase (no hard-coded amounts); caches the catalogue for offline use.
- **Offline-first queue**: unsent penalties are stored in SQLite with the draft UUID as primary key and idempotency key. A connectivity listener syncs automatically; duplicates are impossible on retry.
- Result screen shows reference number, SMS status (`simulated`/`sent`/`failed`) and Annex B warnings.
- Annex B thresholds are evaluated in the database on each new penalty; the app displays the triggered licence actions.
- Full Amharic/English UI, EFP crest, navy + Ethiopian green–yellow–red gradient theme.

### Citizen app (`mobile/citizen_app`)
- Reference lookup works **without an account**.
- Optional phone + password account; self-registration via the public `citizen-register` Edge Function.
- Tabs: **Look up**, **My penalties**, **Messages**, **Account**.
- Penalty details: driver, offence, category, amount, date, status, payment receipt, Annex B warning.
- **Pay with Chapa**: the driver first selects a payment method — **Telebirr, CBE Birr, M-Pesa or Ebirr**. In simulation mode (no `CHAPA_SECRET_KEY`) the selected method is simulated automatically, then verified on the server, and the penalty becomes `PAID` with a receipt. In live mode the Chapa checkout opens and "Check payment" verifies server-side.
- **Messages** tab shows simulated SMS logs sent to the signed-in phone number.
- Full Amharic/English UI, EFP crest, same brand gradient theme.

### Web admin (`web-admin`)
- Next.js + React + TypeScript + Tailwind, exported as a static site for Cloudflare Pages.
- Pages: **Dashboard**, **Penalties**, **Reconcile** (cash payment confirmation + receipt), **Catalogue** (bilingual categories, offences, fines, editable min/max, Annex B rules), **Drivers**, **Users** (create/deactivate/reset staff, roles), **Reports** (CSV export + print/PDF), **Audit**, **SMS logs**.
- Bilingual (English/Amharic) with header language switcher and EFP crest.
- Admin/office-staff sign-in with email + password through Supabase Auth.

### Supabase (`supabase/`)
- Migrations: schema, RLS policies, RPC functions, authoritative seed data.
  - `20261227000100_schema.sql` — enums, tables, triggers, reference number sequence.
  - `20261227000200_rls.sql` — RLS on all client tables (officers see their own penalties; citizens see their own phone's penalties and SMS; admins see all).
  - `20261227000300_functions.sql` — `issue_penalty`, `evaluate_annex_b`, `lookup_penalty`, `search_drivers`, `record_cash_payment`, `cancel_penalty`, `record_chapa_payment`, admin dashboard RPCs.
  - `20261227000400_seed.sql` — 6 categories, 86 bilingual offences, 18 Annex B rules, 3 demo drivers.
- Edge Functions (Deno/TypeScript): `send-sms`, `generate-reference-number`, `admin-users`, `initiate-chapa-payment`, `verify-chapa-payment`, `citizen-register`.
- **SMS**: starts in **simulation mode** by default. Each SMS is logged to `sms_logs` and appears in the web SMS log and the citizen app's Messages tab. Real AfroMessage sending is enabled by setting `SMS_PROVIDER=afromessage` and `AFROMESSAGE_API_KEY` (optional `AFROMESSAGE_SENDER` / `AFROMESSAGE_FROM`).
- **Payments**: starts in **simulation mode** when `CHAPA_SECRET_KEY` is not set. The selected method is shown in the simulated checkout and receipt; the server verifies and settles the payment. Real Chapa test/live mode is enabled by setting `CHAPA_SECRET_KEY` and verifying on the server only.

## Demo accounts

Run `npm run seed:demo` after applying migrations (see `DEPLOYMENT.md`), then use:

| Where | Login | Password |
|---|---|---|
| Web admin (admin) | `admin@efp.local` | `Admin@1234` |
| Web admin (office staff) | `office@efp.local` | `Office@1234` |
| Police app (Police ID) | `FP-001` | `Officer@1234` |
| Police app (Police ID, second officer) | `FP-002` | `Officer@1234` |
| Citizen app (phone) | `0911000101` | `Citizen@1234` |
| Citizen app (phone) | `0911000102` | `Citizen@1234` |

Citizens can also create their own account in the app. The demo passwords are public — change or delete demo accounts before any real pilot.

## Project structure

```
.
├─ .github/workflows/ci.yml            # web + Flutter + Supabase migration checks
├─ .github/workflows/build-apk.yml     # manual Android APK build with artifacts
├─ mobile/
│  ├─ packages/efp_core/               # shared Dart package, ARB files, EFP logo asset, tests
│  ├─ police_app/                      # Flutter police app, SQLite queue
│  └─ citizen_app/                     # Flutter citizen app, Chapa + SMS inbox
├─ web-admin/                          # Next.js static-export admin
├─ supabase/
│  ├─ config.toml
│  ├─ migrations/                      # schema, RLS, functions, seed
│  └─ functions/                       # Edge Functions
├─ scripts/bootstrap-demo.mjs          # creates demo auth users + profiles
├─ tools/check_mobile_l10n.mjs         # ARB key parity and missing-key check
├─ DEPLOYMENT.md                       # free deployment + APK install steps
└─ README.md
```

## Local development

Requirements: Node 22+, Flutter 3.44+ (Dart 3.12+), Supabase CLI (optional, needs Docker), Java 17 + Android SDK 36 for APK builds.

```bash
# Web admin
cd web-admin
cp .env.example .env.local             # set NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY
npm install
npm run dev                            # http://localhost:3000

# Police app (replace with your Supabase values)
cd mobile/police_app
flutter pub get
flutter run --dart-define=SUPABASE_URL="https://<ref>.supabase.co" \
            --dart-define=SUPABASE_ANON_KEY="<anon-key>"

# Citizen app
cd mobile/citizen_app
flutter pub get
flutter run --dart-define=SUPABASE_URL="https://<ref>.supabase.co" \
            --dart-define=SUPABASE_ANON_KEY="<anon-key>"
```

The mobile apps show a clear "Supabase is not configured" message when built without the two `--dart-define` values.

## Checks and tests

Locally verified in this workspace:

- `web-admin`: `npm run typecheck`, `npm run lint`, `npm test` (6 tests), `npm run build` (static export to `out/`).
- `mobile/packages/efp_core`: `flutter analyze` clean, `flutter test` 18 tests pass.
- `mobile/police_app`: `flutter analyze` clean, `flutter test` 3 tests pass.
- `mobile/citizen_app`: `flutter analyze` clean, `flutter test` 2 tests pass (includes an end-to-end widget test: select **Telebirr** → simulated payment completes automatically → receipt → status `Paid online`).
- `node tools/check_mobile_l10n.mjs`: 213 keys, English/Amharic parity, no unknown keys.

Not run here: live Supabase migrations/functions, live Cloudflare deployment, real SMS/Chapa calls, and APK builds (this machine has no Java and is missing Android SDK Platform 36 / Build-Tools required by `flutter doctor`). Use the GitHub Actions `Build Android APKs` workflow or fix the local Android toolchain as described in `DEPLOYMENT.md`.

## Notes and guardrails

- "Use logo of EFP and Ethiopia Federal Police color gradient": the official EFP crest (sourced from Wikimedia Commons) is embedded in the web admin (`web-admin/public/efp-logo.png`), both mobile app icons, and in-app brand badges; the theme uses police navy with the Ethiopian green–yellow–red tricolour.
- All fines and Annex B thresholds come from the database and are editable in the admin panel. Seed amounts are suggested defaults and must be validated against the current Federal Traffic Penalty Schedule before production.
- Screenshots were not taken and the apps were not run on a device or emulator in this environment. Verified behaviour is limited to static analysis, unit tests, widget tests and the static web build.
- The official EFP crest may require permission for public use; confirm authorisation with the Federal Police before a public launch.
- No secrets are stored in the repository; use `.env.local`, GitHub secrets and `supabase secrets set`.
- See **[DEPLOYMENT.md](DEPLOYMENT.md)** for all free-tier deployment and mobile installation steps.
