# Contributing to RepairLens

Welcome! RepairLens is developed collaboratively by:
- **Aryan** — Flutter mobile application (`mobile/`), FastAPI backend (`backend/`), and AI integration.
- **Komal** — C++17 rule-based diagnostic engine and knowledge base (`engine/`).

## Ground Rules

1. Never push directly to `main`.
2. Create a short-lived branch from `main` using the naming conventions in [docs/git-workflow.md](docs/git-workflow.md).
3. Keep pull requests focused on a single module when possible (`mobile/`, `backend/`, or `engine/`).
4. Cross-boundary changes (e.g., changing the JSON contract between `backend/` and `engine/`) require review from **both** Aryan and Komal.
5. Never commit secrets, `.env` files, API keys, or build artifacts.
6. Run relevant checks before opening a PR:
   - Mobile: `flutter analyze` and `flutter test`
   - Backend: `pytest`
   - Engine: `cmake --build build` and `ctest --test-dir build --output-on-failure`

## Commit Messages

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```text
<type>(<scope>): <short summary>
```

Examples:
- `feat(mobile): add symptom selection screen skeleton`
- `feat(backend): add diagnostic session endpoint`
- `feat(engine): implement rule loader for json knowledge base`
- `docs(arch): clarify engine-to-backend json contract`
- `chore(repo): update gitignore rules`
