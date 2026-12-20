## Summary
<!-- Briefly describe what this PR changes and why. -->

## Scope
- [ ] `mobile/` (Flutter app)
- [ ] `backend/` (FastAPI API / AI integration)
- [ ] `engine/` (C++ diagnostic engine / knowledge base)
- [ ] `docs/` or repo config

## Verification
- [ ] Mobile: `flutter analyze` / `flutter test`
- [ ] Backend: `pytest`
- [ ] Engine: `cmake --build build` / `ctest --test-dir build --output-on-failure`
- [ ] Not applicable (docs/config only)

## Checklist
- [ ] Branch follows `<type>/<scope>/<short-description>`
- [ ] No secrets, `.env` files, or API keys included
- [ ] Cross-module contract changes documented in `docs/architecture.md`
