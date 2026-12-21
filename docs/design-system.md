# RepairLens Mobile Design System & Tokens

> **Stitch Project ID:** `12827865632309624001` (`RepairLens Mobile App`)  
> **Stitch Design System Asset:** `assets/13752608935587620684`  
> **Branch:** `feature/mobile-app` (design review stage — no backend/AI integration or full Flutter implementation yet)

## 1. Brand & Product Principles

1. **Safety first:** Mandatory hazard screening precedes troubleshooting. Critical hazards interrupt the flow immediately with no bottom navigation bar.
2. **Honesty over false precision:** Never show fabricated accuracy percentages or confidence scores (e.g., no `"92% match"`).
3. **Observations vs. hypotheses:** Visually and verbally separate **Confirmed observations** (user-reported / directly verified) from **Possible faults** (rule-based hypotheses to verify).
4. **Text-only parity:** The camera scanner is strictly optional; every diagnostic flow can be completed via text-only selection and Q&A.
5. **Professional referral:** Avoid encouraging users to open sealed devices or puncture lithium-ion batteries.
6. **Calm, clinical tone:** Generous whitespace, muted mint-neutral canvas, crisp teal brand accent, and restrained semantic alerts.

---

## 2. Color Tokens

### Light Theme (`ThemeMode.light`)

| Token | Hex | Usage |
| --- | --- | --- |
| `color.primary` | `#176B61` | Primary CTAs, active nav tab, selected borders, progress fill |
| `color.primaryPressed` | `#11524A` | Pressed / hover state for primary buttons |
| `color.primarySoft` | `#E6F2F0` | Selected card tint, confirmed-observation badge bg, info callout |
| `color.background` | `#F5F8F6` | Scaffold / page background canvas |
| `color.surface` | `#FFFFFF` | Cards, bottom bar, modals, inputs |
| `color.surfaceElevated` | `#F0F4F2` | Subtle nested blocks, inactive segmented pills |
| `color.border` | `#DCE4E1` | Hairline 1px card and input borders, dividers |
| `color.textPrimary` | `#182A2C` | Headlines, titles, primary labels |
| `color.textSecondary` | `#526669` | Body text, subtitles, helper copy |
| `color.textMuted` | `#7A8D90` | Placeholders, captions, inactive icons |
| `color.warning` | `#E9B949` | Safety caution border, amber icons, possible-fault accent |
| `color.warningSurface` | `#FDF6E2` | Caution banners, offline banners, possible-fault chip bg |
| `color.warningOnSurface` | `#4A3500` | Text on warning surface (high contrast) |
| `color.critical` | `#DC2626` | Critical safety stop CTA, hazard borders, destructive actions |
| `color.criticalSurface` | `#FEECEB` | Critical alert hero background, error state banner |
| `color.criticalOnSurface` | `#991B1B` | Headline text inside critical banners |
| `color.neutralBadgeBg` | `#E8EFF0` | Text-only / metadata chips |
| `color.neutralBadgeText` | `#2D4245` | Text inside neutral chips |

### Dark Theme (`ThemeMode.dark`)

| Token | Hex | Usage |
| --- | --- | --- |
| `color.dark.background` | `#0F1717` | Scaffold canvas (also used for Camera Scanner viewfinder) |
| `color.dark.surface` | `#162222` | Cards, bottom bar, modals |
| `color.dark.surfaceElevated` | `#1E2E2E` | Inputs, nested cards, inactive pills |
| `color.dark.border` | `#2B3E3E` | Card and divider borders |
| `color.dark.primary` | `#3BA396` | Primary CTAs, active nav, selected borders |
| `color.dark.primarySoft` | `#163632` | Selected card tint, confirmed badge bg |
| `color.dark.textPrimary` | `#E9F0EF` | Headlines and primary labels |
| `color.dark.textSecondary` | `#A3B7B8` | Body copy and subtitles |
| `color.dark.warning` | `#F0C65E` | Warning accent and icons |
| `color.dark.warningSurface` | `#332910` | Warning / offline card bg |
| `color.dark.critical` | `#F87171` | Critical stop and error accents |
| `color.dark.criticalSurface` | `#3B1616` | Critical / error card bg |

---

## 3. Typography (`Inter`)

| Token | Size | Weight | Line Height | Letter Spacing | Usage |
| --- | --- | --- | --- | --- | --- |
| `type.display` | `24px` | `700` | `1.25` | `-0.02em` | Splash wordmark, Onboarding title |
| `type.pageTitle` | `22px` | `700` | `1.28` | `-0.02em` | Critical alert headline, AppBar primary title |
| `type.sectionTitle` | `18px` | `600` | `1.3` | `-0.01em` | Section headers on Home/Report/Settings |
| `type.cardTitle` | `16px` | `600` | `1.35` | `-0.01em` | Card titles, option headlines |
| `type.body` | `14px` | `400` | `1.5` | `0` | Descriptions, instructions, banners |
| `type.button` | `14px` | `600` | `1.2` | `0` | Primary / secondary buttons |
| `type.label` | `12px` | `600` | `1.2` | `0.01em` | Filter chips, status badges, nav labels |
| `type.overline` | `11px` | `600` | `1.2` | `0.06em` | Uppercase card eyebrows (e.g., `CONFIRMED OBSERVATION CHECK`) |
| `type.caption` | `11px` | `500` | `1.35` | `0` | Meta timestamps, privacy notes |

---

## 4. Spacing, Shape & Touch Targets

- **Grid unit:** `4px` base / `8px` layout cadence (`4, 8, 12, 16, 20, 24, 32`).
- **Horizontal screen margin:** `16px` (baseline width `390px`).
- **Card padding:** `16px` (`20px` for hero / alert cards).
- **Corner radii:**
  - `radius.md` = `12px` (buttons, inputs, standard cards, checklist rows)
  - `radius.lg` = `16px` (hero cards, question cards, alert blocks, settings groups)
  - `radius.xl` = `20px` (onboarding illustration container, bottom sheets)
  - `radius.pill` = `999px` (chips, status badges, step dots)
- **Elevation:** Flat border-first aesthetic (`1px` `border` token) with minimal soft shadows only on sticky bottom bars and floating controls.
- **Minimum touch target:** `48px` height (`48×48` for icon buttons).

---

## 5. Iconography (`Lucide`)

Use `lucide_icons` in Flutter with `1.75px` stroke weight and rounded caps/joins:
- Navigation: `Home`, `Stethoscope`, `History`, `Settings`
- Safety: `ShieldAlert`, `ShieldCheck`, `OctagonAlert`, `AlertTriangle`, `Flame`, `Droplets`
- Diagnostics: `Smartphone`, `BatteryWarning`, `Thermometer`, `Camera`, `Image`, `MessageSquareText`, `ClipboardList`, `CheckCircle2`, `HelpCircle`
- Handover & Privacy: `FileText`, `Share2`, `Copy`, `Lock`, `Trash2`, `WifiOff`, `RotateCcw`
