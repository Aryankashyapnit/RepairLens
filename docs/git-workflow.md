# Git Workflow & Branch Conventions

## Branching Model

We use a lightweight **trunk-based / GitHub Flow** model around `main`:

- `main` — always runnable and protected from direct pushes (configure branch protection rules on GitHub once collaborators are added).
- Feature branches — short-lived, branched from `main`, merged back via Pull Request.

## Branch Naming Convention

```text
<type>/<scope>/<short-description>
```

Allowed `<type>` values:
- `feat` — new feature
- `fix` — bug fix
- `docs` — documentation only
- `refactor` — internal restructuring without behavior change
- `test` — adding or fixing tests
- `chore` — tooling, dependencies, repo config

Allowed `<scope>` values:
- `mobile` (Aryan)
- `backend` (Aryan)
- `ai` (Aryan)
- `engine` (Komal)
- `kb` (Komal — knowledge base)
- `repo` (shared)

Examples:
- `feat/mobile/symptom-checklist`
- `feat/backend/diagnose-endpoint`
- `feat/engine/rule-parser`
- `feat/kb/battery-rules`
- `fix/backend/cors-origins`
- `docs/repo/update-contract`

## Typical Workflow

```powershell
git checkout main
git pull origin main
git checkout -b feat/engine/rule-parser

# Make focused changes, run local tests, then commit
git add .
git commit -m "feat(engine): add initial json rule loader"
git push -u origin feat/engine/rule-parser
```

Open a Pull Request into `main` using the PR template and request review from the relevant owner (see `.github/CODEOWNERS`).
