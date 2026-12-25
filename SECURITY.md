# Security Policy

## Supported Scope
RepairLens is currently in **Alpha / Controlled Private Beta** on branch `feature/repairlens-v1-completion`.

## Reporting a Vulnerability or Safety Issue
If you discover a security vulnerability, exposed credential, or unsafe diagnostic recommendation:
- **Do not** open a public GitHub issue containing exploit details or secret values.
- Contact the repository maintainer directly via GitHub (`@Aryankashyapnit`).

## Security & Safety Guarantees
- **No Client-Side Secrets:** Supabase service keys, Gemini API keys, and Android release keystores are never embedded in the Flutter application or committed to Git.
- **Session-Scoped Authorization:** Diagnostic sessions require a per-session Bearer token validated via SHA-256 hash comparison.
- **Non-Bypassable Safety Gates:** Electrical shock, smoke/sparks, battery swelling, gas/refrigerant leaks, and water-mains hazards trigger an immediate `CRITICAL_STOP` independently of AI output.
- **Knowledge Review Gate:** Draft records (`ai_draft_pending_review`) cannot be enabled by API clients (`include_unreviewed` is locked server-side).
