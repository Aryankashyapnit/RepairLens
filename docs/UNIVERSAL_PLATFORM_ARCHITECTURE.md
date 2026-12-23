# RepairLens — Universal Device Diagnostic Platform Architecture

**Tagline:** *Scan Anything. Understand the Problem.*  
**Branch:** `feature/repairlens-v1-completion` (PR [#5](https://github.com/Aryankashyapnit/RepairLens/pull/5))

---

## 1. Universal Device Ecosystem

RepairLens has evolved from a smartphone-only diagnostic tool into a category-aware universal electrical and electronic device diagnostic platform:

| Domain Group | Category ID | Support Status | Knowledge Base | Safety Screening Focus |
| :--- | :--- | :--- | :--- | :--- |
| Consumer Electronics | `smartphones` | **Supported** | 32 reviewed records (`repairlens_faults.json`) | Battery swelling, smoke/sparks, idle heat, liquid, exposed glass |
| Consumer Electronics | `laptops` | **Experimental** (`ai_draft_pending_review`) | 30 draft records (`categories/laptops.json`) | Battery swelling, smoke/sparks, idle heat, liquid, electric shock |
| Home Appliances | `air_conditioners` | **Experimental** (`ai_draft_pending_review`) | 30 draft records (`categories/air_conditioners.json`) | Electric shock, smoke/sparks, gas/refrigerant leak, water+mains |
| Home Appliances | `refrigerators` | **Experimental** (`ai_draft_pending_review`) | 30 draft records (`categories/refrigerators.json`) | Electric shock, smoke/sparks, gas/refrigerant leak, water+mains |
| Home Appliances | `washing_machines` | **Experimental** (`ai_draft_pending_review`) | 30 draft records (`categories/washing_machines.json`) | Electric shock, smoke/sparks, water+mains, moving parts |
| Consumer Electronics | `televisions` | **Experimental** (`ai_draft_pending_review`) | 30 draft records (`categories/televisions.json`) | Electric shock, smoke/sparks, liquid exposure, wall-mount hazard |
| Home Appliances | `kitchen_appliances` | **Unsupported (Safety-Gated)** | 0 records | Immediate electrical/liquid/moving-parts safety screening |
| Electrical Equipment | `electrical_equipment` | **Unsupported (Safety-Gated)** | 0 records | Immediate shock/sparks/battery/moving-parts safety screening |

> **Review Policy:** All 150 newly added records in `engine/knowledge_base/categories/` are explicitly tagged `"review_status": "ai_draft_pending_review"` and are NOT marked professionally reviewed.

---

## 2. Layer-by-Layer Changes

1. **C++17 Diagnostic Engine (`engine/`):**
   - `SymptomInput` & `FaultRecord` support `device_category` (default `"auto"` / `"smartphones"` for backward compatibility).
   - `KnowledgeBase::appendFromFile` loads `repairlens_faults.json` (32 smartphone records) plus all 5 category modules (150 records = **182 total**).
   - `SafetyClassifier` detects universal hazards (electric shock, frayed/exposed wiring, gas/refrigerant leaks, jammed/exposed moving parts, microwave/capacitor/live-circuit DIY prohibitions) and blocks unsafe repair steps.
2. **FastAPI + Gemini + Supabase (`backend/`):**
   - Added `GET /api/v1/categories` (`backend/app/api/v1/categories.py` & `category_registry.py`).
   - Expanded `AIService.extract_visual_cues` to perform universal multimodal device recognition (`device_category`, `possible_device_type`, `visible_brand_or_model`, `image_quality`, `observations`, `missing_information`, `safety_concern`) without assuming every photo is a smartphone.
   - Added backward-compatible Supabase migration `backend/supabase/migrations/003_universal_devices.sql` (`device_categories`, `device_brands`, `device_safety_rules`, category columns, indexes, and RLS).
3. **Flutter Mobile App (`mobile/`):**
   - Warm orange-and-ivory V3 theme (`#FAF7F2`, `#C34F24`, Plus Jakarta Sans, Lucide icons) with 3-tab navigation (**Home**, **Scan**, **History**) + top-right **Settings**.
   - Universal Home (`"What's not working?"`, `"Describe your device problem or upload a photo."`, 9-tile device category grid).
   - Category-adaptive safety questions in `ConversationalDiagnosticScreen` and category-filtered brands/models in `DeviceSelectionSheet`.

---

## 3. Verified Test & Build Status

- **C++17 (`ctest`):** `1/1` (`engine_test`) passed — 182 records loaded, all 32 smartphone records + 5 new category checks + shock/refrigerant safety stops + unsupported category handling verified.
- **FastAPI (`pytest`):** `32/32` passed (`test_universal_categories.py` + all existing safety, security, contract, and AI tests).
- **Flutter (`flutter analyze` / `flutter test` / `assembleDebug`):** `0` analyze issues, `9/9` tests passed (including universal AC safety check test), `app-debug.apk` built (`220,954,861` bytes).
- **Pending:** Apply `003_universal_devices.sql` to live Supabase, install the updated universal APK on `10BD9N1RCN00057`, and have qualified technicians review the 150 `ai_draft_pending_review` records before enabling them in production.
