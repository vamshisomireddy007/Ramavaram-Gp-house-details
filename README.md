# Ramavaram GP Household Survey – starter implementation

This is a Flutter starter project for the Ramavaram Gram Panchayat household survey.
It contains the Android app shell, phone OTP login, local SQLite tables, a basic
sync queue, and a starter Supabase schema.

## Current implementation status

Included:
- Flutter project structure
- Supabase phone OTP request and verification screen
- Local SQLite schema for households, family members and sync queue
- Connectivity-triggered sync worker skeleton
- Supabase SQL starter schema

Not yet production-ready:
- Admin approval/invitation flow for the five staff mobile numbers
- Final Row Level Security policies and role enforcement
- Household/member forms wired to SQLite
- Conflict resolution and safe retry/idempotency
- Excel export and scheduled backup
- Android APK signing and release testing

## Setup

1. Install Flutter SDK and Android Studio.
2. Create a Supabase project.
3. In Supabase Authentication, enable Phone OTP and configure an SMS provider.
4. Run `supabase/schema.sql` in the Supabase SQL Editor.
5. Configure RLS policies before adding real household data. The supplied schema
   intentionally fails closed; do not make tables publicly readable/writable.
6. Run:

```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

The anon/publishable key is intended for client use with correctly configured RLS.
Never include the Supabase service_role key in the app.

## Staff onboarding model

- Administrator creates/approves staff records.
- Staff signs in with their approved mobile number using OTP.
- A database trigger or trusted server-side function should reject inactive
  users and users not present in `survey_staff`.
- Do not rely on hiding buttons in Flutter as security. Enforce every permission
  in PostgreSQL RLS policies or trusted server-side functions.

## Offline sync design

- Write each new/updated record to SQLite first.
- Add a corresponding operation to `sync_queue` in the same SQLite transaction.
- When online and authenticated, upload queued records in order.
- Delete queue item only after server acknowledgement.
- Add conflict policy using `updated_at` and server revision; never silently
  overwrite a newer verified record.
- Store only the minimum necessary personal data and encrypt sensitive local
  data at rest before production deployment.

## Build APK

After completing the missing production controls and testing:

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

This starter source is not itself an installed APK or a live hosted service.
