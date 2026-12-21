# RepairLens Team Workflow

## Two-Person Ownership Model
- **Aryan Kashyap** (`@Aryankashyapnit`) — `mobile/`, `backend/`
- **Komal Singh** (`@komalsingh1792007-jpg`) — `engine/`
- **Shared** — `docs/`, `.github/` (cross-module contracts require both owners' review)

## Branch Strategy
- `main` — always runnable; protected via GitHub PR review rules.
- Feature branches: `<type>/<scope>/<short-description>` (e.g., `feat/engine/rule-loader`, `fix/mobile/theme-contrast`, `docs/github-excellence`).

## Working Agreements
1. Never push directly to `main`.
2. Open Pull Requests targeting `main` and complete the PR checklist.
3. Never modify another owner's directory without prior coordination.
4. Keep commits focused using Conventional Commits (`feat`, `fix`, `docs`, `refactor`, `test`, `chore`).
5. Never commit `.env`, API keys, build outputs, or unreviewed diagnostic rules.
