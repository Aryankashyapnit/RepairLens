# RepairLens Mobile (`mobile/`)

**Owner:** [@Aryankashyapnit](https://github.com/Aryankashyapnit)  
**Stack:** Flutter 3.47.6 · Dart 3.13.5 · Riverpod 3.5 · GoRouter 18.2 · Dio 5.11 · Freezed

## Responsibilities
- Problem-input-first conversational smartphone diagnostic UI (V2).
- Unbypassable client-side mandatory safety gate and Critical Safety Stop screen.
- Optional camera/gallery photo capture with graceful permission-denial fallback and text-only parity.
- Local settings, onboarding persistence, light/dark themes, and privacy-safe plain-text handover copy.

## Structure
- `lib/app/` — `RepairLensApp` and `GoRouter` route table + safety-gate redirect guard
- `lib/core/` — `config/`, `network/` (`api_client.dart`), `storage/`, `theme/`, `widgets/`, `services/`
- `lib/features/` — `splash`, `onboarding`, `home`, `assistant`, `diagnostics`, `handover`, `history`, `settings`
- `test/widget_test.dart` — 8 unit & 390×844 mobile viewport widget tests

## Setup & Verification
```powershell
cd mobile
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
flutter run --dart-define=REPAIRLENS_API_BASE_URL=http://127.0.0.1:8000
```

## Notes
- Never embed Supabase service keys or AI API keys in Flutter.
- Physical Android USB dev uses `adb reverse tcp:8000 tcp:8000`.
