# DietLog

A Flutter meal-logging prototype. Users can sign in through Supabase, select a food image, request a Gemini estimate and record a meal. The nutrition repository writes to Supabase first and uses Hive for cached reads. These estimates have no measured dietary accuracy.

## Local development

1. Use Flutter with Dart 3.11 or compatible 3.x. Run `flutter pub get`, then `dart run build_runner build --delete-conflicting-outputs` to generate the Hive and JSON adapters.
2. Use an isolated development Supabase project. Review and apply [the initial schema](supabase/migrations/001_initial_schema.sql) and verify owner-only access with two test accounts.
3. Create a local .env using .env.example. Supply SUPABASE_URL, SUPABASE_ANON_KEY and GEMINI_API_KEY. Never commit this file. Flutter bundles assets, so a provider key in this app can be extracted. Use restricted disposable development access only. Move provider calls behind a trusted server before distributing builds.
4. Run `dart tool/check_guardrails.dart`, `flutter analyze` and `flutter test`. Then run `flutter run` on a configured device and grant image access when prompted.

## Verification boundary

The Flutter suite exercises account changes against temporary Hive boxes. The small Dart check exercises the actual JSON parser, numeric validation and owner predicate. A failed estimate must not become an empty meal. The file path checks extension and size, which do not establish actual image content.

Before release, test sign-out and offline reads across two accounts, denied camera access, malformed provider replies, expired sessions and failed writes. Verify policies on the deployed database separately. A cache read may still be stale. Editing meals, email support and bug reporting are marked as coming soon in the UI.

## Credits

Osam Sami's recorded responsibilities were application structure, the image inference path and database setup. The [project history](https://github.com/Osamsami/dietlog/pull/1) and source show integration work. Individual ownership of every screen and operating the hosted service have not been established. Treat the integrated application as team work.
