# COCO Auth (Flutter + Supabase)

Authentication screens and profile bootstrap for the COCO Flutter application.

## Included

- Arabic/English UI direction and strings
- Email and phone/password sign-in and registration
- Six-digit OTP verification screens
- Email and phone password-recovery entry points
- Supabase profile table, row-level security, and automatic profile creation trigger
- Existing COCO account screen (left unchanged in design)

## Setup

1. Install Flutter (Dart 3.3 or newer).
2. Run `flutter pub get` from this folder.
3. Start the app with your Supabase project URL and publishable/anon key:

   ```bash
   flutter run \
     --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY
   ```

4. Run `supabase/migrations/001_profiles_rls.sql` in the Supabase SQL Editor.
5. Run `flutter analyze` and test every auth flow against your Supabase project.

## Supabase configuration required

- Enable email and/or phone authentication as needed.
- Configure an email OTP template that prints `{{ .Token }}` for recovery codes.
- Configure an SMS provider and an OTP template for phone authentication.
- Ensure the Supabase Auth OTP expiry and rate limits suit your application.

Phone password recovery in this project authenticates the existing phone account
with an SMS OTP (`shouldCreateUser: false`) and then changes the password in the
authenticated session. This is not a separate Supabase phone-recovery endpoint.

## Verification status

The source and SQL were reviewed, and the ZIP archive integrity was checked. This
package has not been compiled with Flutter or executed against a live Supabase
project in this environment. Run `flutter pub get` and `flutter analyze`, then
test each authentication flow against your Supabase configuration before
production use. Never put a Supabase service-role key in the Flutter application.

## Corrections in this package

- Email sign-up OTP now uses `OtpType.signup` consistently for verification and resend.
- The profiles migration backfills profile rows for users that already existed before the trigger was installed.
- After a successful password reset, the recovery flow returns to the login screen; it does not open the home screen.
- The home/profile screen remains unchanged in scope.
