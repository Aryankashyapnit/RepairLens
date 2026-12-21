# RepairLens AI Architecture *(Planned)*

> **Status:** Planned — Gemini multimodal AI and OpenCV pipelines are **not enabled** in the current Alpha codebase.

## Design Philosophy
AI in RepairLens will **explain and summarize**, never invent root causes or bypass safety checks:

1. **Deterministic Safety First:** Hard-coded hazard rules always run *before* any AI call.
2. **Grounded Explanations Only:** Planned Gemini integration will only receive structured findings from Komal's C++17 rule engine plus confirmed user observations.
3. **No Fabricated Percentages:** Prompts and schemas explicitly forbid generating numeric diagnostic confidence scores.
4. **Optional Vision Input:** Planned OpenCV quality checks (blur/brightness) and multimodal visual cues will remain strictly opt-in; text-only parity is mandatory.
5. **Approved-Action Filtering:** Every user-facing troubleshooting instruction passes through `filter_approved_actions()` to strip unsafe DIY disassembly suggestions.

## Current Code Boundary
- `backend/app/services/ai_service.py` — unconfigured placeholder (`is_configured()` returns `False`).
- `mobile/lib/core/services/vision_analysis_service.dart` — `UnavailableVisionAnalysisService`.
