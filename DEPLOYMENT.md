# Free Deployment and Mobile Installation Guide

This guide deploys all three parts on free tiers:

- **Supabase Free** — database, login, Edge Functions.
- **Cloudflare Pages Free** — web admin (Next.js static export).
- **Android APK** — police app and citizen app, installed on phones. Build locally or with GitHub Actions, then distribute free with Firebase App Distribution, GitHub Releases or a direct file link.

SMS and Chapa payment both start in **simulation mode**. No SMS or payment account is needed to pilot the system. Real AfroMessage SMS and real Chapa payments are optional steps at the end.

---

## 0. What you need

- A GitHub account (free) — recommended for Cloudflare Pages and APK builds.
- A Supabase account (free).
- A Cloudflare account (free).
- For local APK builds: Flutter 3.44+, JDK 17, Android SDK Platform 36, Android SDK Build-Tools 36 (Android Studio SDK Manager or `sdkmanager`).
- Node.js 22 for the web admin and demo seed script.

Files you will need from Supabase (Project Settings > API):

| Value | Used by | Secret? |
|---|---|---|
| Project URL (`https://<ref>.supabase.co`) | Web admin, both mobile apps | No |
| Anon / publishable key | Web admin, both mobile apps | No (RLS protects data) |
| Service role key | `npm run seed:demo` only | **Yes — never put it in an app or commit it** |

---

## 1. Create the free Supabase project

1. Go to <https://supabase.com/dashboard> and create a new project on the **Free** plan.
2. Choose a region close to Ethiopia (for example `eu-central-1`) and save the database password.
3. Wait until the project is ready, then open **Project Settings > API** and copy:
   - Project URL
   - Anon (publishable) key
   - Service role key (keep private)

---

## 2. Create the database (schema, RLS, functions, seed)

Use **one** of the two options below. The migration files must run in this order:

1. `supabase/migrations/20261227000100_schema.sql`
2. `supabase/migrations/20261227000200_rls.sql`
3. `supabase/migrations/20261227000300_functions.sql`
4. `supabase/migrations/20261227000400_seed.sql`

### Option A — Supabase CLI (recommended)

```bash
npm install -g supabase
supabase login
supabase link --project-ref <your-project-ref>
supabase db push
```

`supabase db push` applies every migration in `supabase/migrations/` in order. If the CLI asks for the database password, use the password from step 1.

### Option B — SQL Editor (no local tools)

1. Open your Supabase project > **SQL Editor** > **New query**.
2. Open `supabase/migrations/20261227000100_schema.sql`, paste its full text, and click **Run**.
3. Repeat for `20261227000200_rls.sql`, then `20261227000300_functions.sql`, then `20261227000400_seed.sql`.

The seed file inserts 6 categories, 86 bilingual offences, 18 Annex B rules and 3 demo drivers (`AA-100001`, `AA-100002`, `OR-200003`). Fine amounts are editable defaults — validate them against the current Federal Traffic Penalty Schedule before any real use.

### Auth settings

In **Authentication > URL Configuration**:

- Set **Site URL** to your web admin URL later (for example `https://efp-traffic-admin.pages.dev`).
- Add the same URL with `/**` to **Redirect URLs**.

Email confirmation is **not** required for the pilot: the demo script, the web admin's `admin-users` function and the public `citizen-register` function all create confirmed accounts.

---

## 3. Deploy the Edge Functions

Simulation mode needs **no secrets**. Deploy the six functions:

```bash
supabase functions deploy send-sms --project-ref <your-project-ref>
supabase functions deploy generate-reference-number --project-ref <your-project-ref>
supabase functions deploy admin-users --project-ref <your-project-ref>
supabase functions deploy initiate-chapa-payment --project-ref <your-project-ref> --no-verify-jwt
supabase functions deploy verify-chapa-payment --project-ref <your-project-ref> --no-verify-jwt
supabase functions deploy citizen-register --project-ref <your-project-ref> --no-verify-jwt
```

Why the flags:

- `send-sms`, `generate-reference-number`, `admin-users` require a signed-in user's JWT.
- `initiate-chapa-payment`, `verify-chapa-payment` and `citizen-register` must be callable before a user signs in (public reference lookup payment and citizen self-registration).

Check deployed functions in **Edge Functions** in the Supabase dashboard. No CORS configuration is needed.

Current defaults with no secrets:

- **SMS**: simulation. The message is stored in `sms_logs` with status `simulated` and appears in the web admin **SMS** page and the citizen app **Messages** tab.
- **Payment**: simulation. `initiate-chapa-payment` creates a `PENDING` payment and returns a transaction reference; `verify-chapa-payment` marks it paid using the server-side `record_chapa_payment` function.

---

## 4. Create the demo users (admin, officers, citizens)

### Option A — Demo seed script (fastest)

Run this on your computer from the project folder (Git Bash, Linux or macOS):

```bash
export SUPABASE_URL="https://<your-project-ref>.supabase.co"
export SUPABASE_SERVICE_ROLE_KEY="<your-service-role-key>"
npm run seed:demo
```

No `npm install` is needed at the repo root — the script only uses Node 22's built-in `fetch`.

The script creates or refreshes these accounts:

| Where | Login | Password |
|---|---|---|
| Web admin (admin) | `admin@efp.local` | `Admin@1234` |
| Web admin (office staff) | `office@efp.local` | `Office@1234` |
| Police app — Police ID `FP-001` | `FP-001` | `Officer@1234` |
| Police app — Police ID `FP-002` | `FP-002` | `Officer@1234` |
| Citizen app — phone `0911000101` (driver Abebe Kebede, `AA-100001`) | `0911000101` | `Citizen@1234` |
| Citizen app — phone `0911000102` (driver Hanna Tesfaye, `AA-100002`) | `0911000102` | `Citizen@1234` |

> The service role key bypasses RLS. Keep it private. Do **not** run `seed:demo` against a production project — it resets the demo passwords.

### Option B — Manual first admin

1. Supabase dashboard > **Authentication > Users > Add user**:
   - Email: `admin@efp.local`
   - Password: choose a strong password
   - Enable **Auto Confirm User**
2. Supabase dashboard > **SQL Editor** > run:

```sql
update public.profiles
set role = 'admin',
    full_name = 'System Administrator',
    phone = '+251911000001',
    preferred_language = 'en',
    is_active = true
where id = (select id from auth.users where email = 'admin@efp.local');
```

3. Log in to the web admin (step 5) as that admin.
4. Open **Users** and create officers and office staff from the UI.
5. Citizens create their own account in the citizen app **Register** tab.

---

## 5. Deploy the web admin to Cloudflare Pages (free)

The admin is a static Next.js export (`output: 'export'`, output folder `out`).

### Option A — Connect GitHub (automatic deploy on push)

1. Push this project to a GitHub repository.
2. Cloudflare dashboard > **Workers & Pages > Create > Pages > Connect to Git**.
3. Select your repository and use these build settings:

| Setting | Value |
|---|---|
| Framework preset | None (or Next.js static export, if listed) |
| Root directory | `web-admin` |
| Build command | `npm run build` |
| Build output directory | `out` |
| Environment variable | `NEXT_PUBLIC_SUPABASE_URL` = `https://<ref>.supabase.co` |
| Environment variable | `NEXT_PUBLIC_SUPABASE_ANON_KEY` = `<anon-key>` |
| Environment variable (optional) | `NEXT_PUBLIC_SMS_MODE` = `simulation` |
| Environment variable | `NODE_VERSION` = `22` |

4. Click **Save and Deploy**. The site will be available at `https://<project-name>.pages.dev`.
5. Return to Supabase **Authentication > URL Configuration** and set **Site URL** to this address.

### Option B — Deploy from the command line (Wrangler)

```bash
cd web-admin
npm ci
NEXT_PUBLIC_SUPABASE_URL="https://<ref>.supabase.co" \
NEXT_PUBLIC_SUPABASE_ANON_KEY="<anon-key>" \
NEXT_PUBLIC_SMS_MODE="simulation" \
npm run build
npx wrangler@latest pages project create efp-traffic-admin --production-branch main
npx wrangler@latest pages deploy out --project-name efp-traffic-admin --branch main
```

Wrangler opens a browser to log in to Cloudflare the first time.

### Open the admin

- URL: `https://<project-name>.pages.dev/login/`
- Admin login: `admin@efp.local` / `Admin@1234`
- Office staff login: `office@efp.local` / `Office@1234`

Change these demo passwords before any real pilot. The **Language** switch in the header changes the full UI between English and Amharic.

---

## 6. Build and install the two Android apps

Package names (application IDs):

- Police app: `et.gov.efp.traffic.police_app`
- Citizen app: `et.gov.efp.traffic.citizen_app`

Both apps use the official EFP crest as the launcher icon (already generated in the repo).

Every build must receive the two Supabase values:

```bash
--dart-define=SUPABASE_URL="https://<ref>.supabase.co"
--dart-define=SUPABASE_ANON_KEY="<anon-key>"
```

### Option A — Build APKs with GitHub Actions (no Android setup on your PC)

1. Push the project to GitHub.
2. In the repository: **Settings > Secrets and variables > Actions > New repository secret**. Add:
   - `SUPABASE_URL` = `https://<ref>.supabase.co`
   - `SUPABASE_ANON_KEY` = `<anon-key>`
3. Open the **Actions** tab > **Build Android APKs** > **Run workflow**.
4. When the run finishes, open it and download the artifact **efp-traffic-apks** (a ZIP).
5. Extract it. It contains:
   - `mobile/police_app/build/app/outputs/flutter-apk/app-release.apk`
   - `mobile/citizen_app/build/app/outputs/flutter-apk/app-release.apk`

> The workflow is provided in `.github/workflows/build-apk.yml`. If the Android SDK setup step reports a missing package, update the `packages:` line with the current Android 36 package names from `sdkmanager --list`.

### Option B — Build APKs on your computer

First check the toolchain:

```bash
flutter doctor -v
```

`Android toolchain` must show a green check. If it reports missing Java or SDK components:

1. Install JDK 17 (for example Eclipse Temurin 17) and set `JAVA_HOME`.
2. In Android Studio **SDK Manager** (or `sdkmanager`) install **Android SDK Platform 36** and **Android SDK Build-Tools 36**.
3. Run `flutter doctor --android-licenses` and accept the licences.

Build the police app:

```bash
cd mobile/police_app
flutter pub get
flutter build apk --release \
  --dart-define=SUPABASE_URL="https://<ref>.supabase.co" \
  --dart-define=SUPABASE_ANON_KEY="<anon-key>"
# APK: build/app/outputs/flutter-apk/app-release.apk
```

Build the citizen app:

```bash
cd ../citizen_app
flutter pub get
flutter build apk --release \
  --dart-define=SUPABASE_URL="https://<ref>.supabase.co" \
  --dart-define=SUPABASE_ANON_KEY="<anon-key>"
# APK: build/app/outputs/flutter-apk/app-release.apk
```

The Flutter template signs release APKs with the debug key. That is fine for pilot sideloading. For Google Play production, create an upload keystore and configure release signing in `android/app/build.gradle.kts` (do not commit the keystore).

### Install on Android phones

1. Copy each APK to a phone (USB, Google Drive, Telegram or a download link).
2. On the phone, allow **Install unknown apps** for the file manager or browser.
3. Open the APK and tap **Install**.
4. With USB debugging enabled you can also run:

```bash
adb install -r mobile/police_app/build/app/outputs/flutter-apk/app-release.apk
adb install -r mobile/citizen_app/build/app/outputs/flutter-apk/app-release.apk
```

### Free distribution to testers

- **GitHub Releases (free, simplest):** create a release, attach both APKs, and share the release link. Testers download the APK and install it.
- **Firebase App Distribution (free testers):** create a Firebase project, register the two Android apps with the package names above, open **App Distribution**, upload each APK, add tester emails and send invitations. Testers install the **App Tester** app or accept the invitation and install the build.
- **Google Play:** $25 one-time registration for production distribution.
- **iOS:** requires a Mac with Xcode and an Apple Developer account ($99/year). The free route is Android APK.

---

## 7. Pilot test: simulated SMS and simulated payment

Run this end-to-end check after deploying the web admin and installing the apps.

1. **Police app:** sign in with Police ID `FP-001` and password `Officer@1234`.
2. Tap **Find driver**, search `Abebe` or licence `AA-100001`, select **Abebe Kebede**.
3. Choose **6th Category**, then offence **Violated a red traffic light.**, keep the default amount `500.00`, and tap **Issue penalty**.
4. The result screen shows a reference number like `ET-TP-2026-000001` and SMS status **Simulated SMS (demo)**.
5. **Citizen app:** sign in with phone `0911000101` / `Citizen@1234`. Open **Messages** — the simulated SMS with the reference number is listed. You can also use **Look up** with the reference number without signing in.
6. Open the penalty and tap **Pay with Chapa**. Select **Telebirr** (or CBE Birr, M-Pesa, Ebirr).
7. In simulation mode the app shows "Simulating Telebirr payment...", completes the simulated payment automatically, and verifies it on the server. A success receipt appears, and the penalty status becomes **Paid online** with the transaction reference.
8. **Web admin:** sign in as `admin@efp.local` / `Admin@1234`. Check **Dashboard**, **Penalties**, **SMS** and **Audit**.
9. **Cash reconciliation:** in **Reconcile**, search a reference number, confirm cash payment and record a receipt number → status becomes **Paid at office**.
10. **Offline test:** turn on airplane mode in the police app, issue a penalty → the result says **Saved to offline queue**. Turn airplane mode off → the penalty syncs automatically (same UUID prevents duplicates) and appears in **Recent penalties** and the web admin.

### Optional: real AfroMessage SMS

> Real SMS is implemented for **AfroMessage**. GeezSMS is not implemented; use simulation or AfroMessage.

```bash
supabase secrets set \
  SMS_PROVIDER=afromessage \
  AFROMESSAGE_API_KEY="<your-afromessage-api-key>" \
  AFROMESSAGE_SENDER="<approved-sender-name>" \
  --project-ref <your-project-ref>
```

- `AFROMESSAGE_FROM` can be set instead of `AFROMESSAGE_SENDER` if your account uses a `from` value.
- No redeploy is needed after changing secrets.
- Issue a new penalty and check the result status **SMS sent** and the `sms_logs` row (provider `afromessage`).
- Return to simulation at any time: `supabase secrets set SMS_PROVIDER=simulation --project-ref <your-project-ref>`.

### Optional: real Chapa payments

```bash
supabase secrets set \
  CHAPA_SECRET_KEY="<chapa-secret-key>" \
  CHAPA_CALLBACK_URL="https://<your-project-ref>.supabase.co/functions/v1/verify-chapa-payment" \
  CHAPA_RETURN_URL="https://<your-pages-domain>.pages.dev/" \
  --project-ref <your-project-ref>
```

- Get test keys from your Chapa dashboard (live keys require Chapa KYC/business approval).
- Optional secret `CHAPA_API_BASE` defaults to `https://api.chapa.co/v1`.
- In live mode the app opens the Chapa checkout in the browser. After paying, return to the app and tap **Check payment**. The server calls Chapa's verify endpoint, checks the reference, currency (`ETB`) and amount, and only then marks the penalty paid.
- The payment method chosen in the app is used by the simulated checkout. In live mode the Chapa page lets the payer pick the final channel (Telebirr, CBE Birr, M-Pesa, Ebirr, card).
- Return to simulation: `supabase secrets unset CHAPA_SECRET_KEY --project-ref <your-project-ref>`.

---

## 8. Go-live checklist

- [ ] Change every demo password, or do not run `seed:demo` on the real project.
- [ ] Validate fine amounts, amount ranges and Annex B rules against the current Federal Traffic Penalty Schedule in the web admin **Catalogue** page.
- [ ] Keep `SUPABASE_SERVICE_ROLE_KEY` offline; never ship it in web or mobile builds.
- [ ] Confirm RLS policies with real accounts: officer `FP-001` must not see `FP-002`'s penalties; a citizen must not see another phone's penalties; admin sees all.
- [ ] Set Supabase **Site URL** and redirect URLs to the deployed Cloudflare Pages domain.
- [ ] Keep the Supabase project active: Free projects pause after 1 week without activity. Open the dashboard or make a small request weekly, or move to Pro for a real pilot.
- [ ] Add monitoring/backups; Supabase Free has daily backups with limited retention — export important data before big changes.
- [ ] Confirm legal approval and official permission to use the EFP name and crest (the crest asset was sourced from Wikimedia Commons).
- [ ] For real money, test with Chapa test keys first, then complete Chapa KYC before switching to live keys.

### Free tier limits (pilot)

| Service | Free tier | Notes |
|---|---|---|
| Supabase Free | 500 MB DB, 50k MAU, 2 projects | Pauses after 1 week inactivity; upgrade to Pro for production/pilot guarantees. |
| Cloudflare Pages Free | Unlimited bandwidth, 500 builds/month | Commercial use allowed. |
| GitHub Actions | 2,000 minutes/month private repos | Builds web, tests Flutter, builds APKs on manual run. |
| Firebase App Distribution | Free testers | Distribution only; not required. |
| Chapa | Test mode free | Live mode needs KYC. |
| AfroMessage | Beta/free plan if available | Check current limits; 100 SMS/day beta was noted in planning. |

---

## 9. CI checks

- `.github/workflows/ci.yml` runs on push/PR: web typecheck + lint + tests + static build, Flutter analyze + tests for core and both apps, ARB key check, and Supabase migrations against a local Supabase instance (needs Docker on the runner, which GitHub provides).
- `.github/workflows/build-apk.yml` is a manual workflow that builds both release APKs and uploads them as artifacts.

---

## 10. Troubleshooting

| Problem | Fix |
|---|---|
| Web login says "Supabase is not configured" | Set `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` in Cloudflare Pages, then redeploy. |
| Web login says "This account is not staff" | The profile role must be `admin` or `office_staff` and `is_active = true`. Run `npm run seed:demo` or fix the profile in SQL. |
| Mobile app shows "Supabase is not configured" | Rebuild with `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`; `--dart-define` values are compile-time for Flutter. |
| Officer login fails | Use the Police ID without the email suffix (`FP-001`). The app maps it to `fp001@officer.efp.local`. Confirm the user exists and `role = 'officer'`. |
| Citizen login fails | Use the phone number in local format (`0911000101`). The app maps it to `0911000101@citizen.efp.local`. |
| Edge Function returns "Failed to send a request to the Edge Function" | Check the function is deployed, and that public functions were deployed with `--no-verify-jwt`. |
| Payment simulation does not complete | Ensure `initiate-chapa-payment` and `verify-chapa-payment` are deployed without JWT verification, and that the SQL function `record_chapa_payment` exists (run migration 3). |
| SMS does not appear in citizen Messages | The citizen must sign in with the same phone number entered on the penalty (for example `0911000101`). The penalty SMS is tied to the driver's phone. |
| `flutter build apk` fails on Android toolchain | Install JDK 17, Android SDK Platform 36 and Build-Tools 36; run `flutter doctor --android-licenses`; or use the GitHub Actions APK workflow. |
| Supabase paused | Open the Supabase dashboard and restore the project. |
