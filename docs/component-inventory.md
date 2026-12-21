# RepairLens Component Inventory

Reusable Flutter widgets to implement in `mobile/lib/shared/widgets/` once the UI design is approved.

## 1. Layout & Navigation Components

| Component | Purpose | Key Props / Variants | Used On |
| --- | --- | --- | --- |
| `RepairLensAppBar` | Consistent top bar with optional back button, title, and trailing action icon(s) | `title`, `onBack`, `actions`, `showBorder` | Screens 4–10, 12–14 |
| `RepairLensBottomNav` | Persistent 4-tab navigation bar (`Home`, `Diagnose`, `History`, `Settings`) | `currentIndex`, `onTap` | Screens 3, 13, 14 |
| `StepProgressBar` | Linear step indicator with label (`Step X of 4`) and optional mandatory tag | `currentStep`, `totalSteps`, `label`, `isMandatory` | Screens 4, 5, 6, 9 |
| `StickyActionBar` | Safe-area-aware bottom container with primary/secondary actions | `primaryButton`, `secondaryButton`, `helperLink` | Screens 4, 5, 6, 8, 9, 10, 11, 12 |

## 2. Buttons & Controls

| Component | Purpose | Variants | Used On |
| --- | --- | --- | --- |
| `PrimaryButton` | Full-width 48px primary CTA | `default` (`#176B61`), `critical` (`#DC2626`), `disabled`, `loading` | Most screens |
| `SecondaryButton` | Outlined 48px secondary CTA | `default`, `withIcon`, `compact` | Screens 3, 6, 8, 9, 10, 11, 12 |
| `SegmentedChoicePill` | 2- or 3-option segmented selector (Yes/No hazards, Light/Dark/System theme) | `yesNo`, `themeMode` | Screens 5, 14 |
| `FilterChipStrip` | Horizontal scrollable category/filter pills | `All`, `Power`, `Display`, `Charging`, `Thermal`, `Audio`, or history filters | Screens 6, 13 |

## 3. Cards, Badges & Feedback

| Component | Purpose | Key Notes | Used On |
| --- | --- | --- | --- |
| `SafetyBanner` | Non-dismissible amber caution banner with link to safety guide | `#FDF6E2` / `#E9B949` border, `ShieldAlert` icon | Screens 3, 5, 10 |
| `CriticalAlertHero` | High-severity red stop block for active battery/thermal hazards | `#FEECEB` / `2px #DC2626` border, `OctagonAlert` icon | Screen 11 |
| `StatusChip` | Compact semantic pill badge | `confirmed` (teal soft), `possible` (amber soft), `critical` (red soft), `neutral` (gray-mint). **Never renders percentages.** | Screens 3, 6, 10, 12, 13 |
| `DeviceBadge` | Compact pill displaying selected device & safety-check status | e.g., `Google Pixel 8 · Safety check passed` | Screens 6, 9, 10 |
| `SelectableOptionCard` | 48px+ card for radio or checkbox selection (brands, models, symptoms, Q&A) | `singleSelect` (radio), `multiSelect` (checkbox), `priorityHint` | Screens 4, 6, 9 |
| `HazardChecklistCard` | Mandatory safety item card with icon, description, and `Yes`/`No` pill | Default unset or `No`; tapping `Yes` routes immediately to Screen 11 | Screen 5 |
| `DiagnosticReportSection` | Clear visual grouping distinguishing `Confirmed Observations` vs. `Possible Faults` | `type: confirmed \| possible` | Screens 10, 12 |
| `HistorySessionCard` | Summary card showing device, symptom, date, input mode, and status chips | Navigates to report or critical warning summary | Screens 3, 13 |
| `SettingsGroupCard` | Grouped rounded-16 list card with dividers, switches, and destructive rows | `toggle`, `locked`, `navigation`, `destructive` | Screen 14 |

## 4. System State Components (Reference Sheet)

| Component | State | Behavior & Copy Direction |
| --- | --- | --- |
| `LoadingSkeletonCard` | Loading | Shimmer placeholders + subtle teal spinner (`"Preparing diagnostic checklist..."`). No fake percentages. |
| `EmptyStateCard` | Empty | Icon in soft teal circle, concise title, helper line, and primary CTA (`"Start Diagnosis"`). |
| `OfflineBanner` | Offline | Soft amber banner (`WifiOff` icon) reassuring users that text-only checklists work locally while AI pauses. |
| `ErrorStateCard` | Error | Soft red card (`AlertCircle` icon) confirming safety check & history remain unaffected; offers `Retry` and `Use Text-Only`. |

## 5. Implementation Notes
- Do **not** couple these widgets directly to HTTP calls or AI responses.
- Keep copy and state models ready to accept Komal's C++ diagnostic engine JSON contract once integrated through Aryan's FastAPI backend (`docs/architecture.md`).
