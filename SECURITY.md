# Security Policy

RepairLens is a **private repository** currently in Alpha development.

## Reporting a Vulnerability
Do **not** open a public issue or post credentials/secrets in chat or Pull Requests.

Instead, notify the repository owners directly:
- **Aryan Kashyap** (`@Aryankashyapnit`) — mobile, backend, Supabase, API security
- **Komal Singh** (`@komalsingh1792007-jpg`) — diagnostic engine & rule validation

## Credential Handling
- Never commit `.env` files, `sb_secret_...` keys, `service_role` tokens, or AI API keys.
- Rotate any key immediately if it is accidentally shared outside a secure secret manager.
- Use `.env.example` as the sole tracked configuration template.

## Safety-Critical Issues
If a change or diagnostic rule could encourage unsafe battery handling or DIY disassembly of sealed devices, report it immediately using the **Safety Issue** template and block merges until resolved.
