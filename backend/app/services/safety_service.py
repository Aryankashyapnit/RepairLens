"""Deterministic safety assessment, free-text hazard scanning, and action filtering."""

from app.schemas.diagnostics import SafetyAssessmentRequest

EMERGENCY_STEPS: list[str] = [
    "Unplug the phone from power and turn it off if safe to do so.",
    "Place it on a non-flammable surface away from bedding, paper, or direct heat.",
    "Do not puncture, compress, bend, or attempt DIY battery removal.",
    "If you see smoke or fire, leave the area and contact local emergency services.",
]

PROFESSIONAL_REFERRAL_MESSAGE = (
    "Avoid opening sealed smartphones or handling the lithium-ion battery. "
    "Visit a certified repair technician or authorized service center for internal inspection."
)

APPROVED_SAFE_GUIDANCE: list[str] = [
    "Back up important data while the phone is responsive.",
    "Test with a certified charging cable and adapter if experiencing power issues.",
    "Stop charging immediately if the phone becomes hot, swollen, or emits an unusual odor.",
]

_HAZARD_KEYWORDS: dict[str, tuple[str, ...]] = {
    "Battery swelling or lifted screen": (
        "swollen",
        "swelling",
        "bulging",
        "bulge",
        "lifted screen",
        "expanding battery",
    ),
    "Smoke, burning smell, or sparks": (
        "smoke",
        "smoking",
        "spark",
        "sparks",
        "fire",
        "burning smell",
        "burnt smell",
    ),
    "Overheating while idle": (
        "hot while idle",
        "overheating while idle",
        "burning hot",
        "too hot to hold",
        "screen off and hot",
    ),
    "Recent liquid exposure": (
        "dropped in water",
        "water damage",
        "spilled liquid",
        "liquid spill",
        "submerged",
    ),
}

_DISALLOWED_ACTION_TERMS: tuple[str, ...] = (
    "pry open",
    "open the back",
    "remove the battery",
    "puncture",
    "heat gun",
    "solder",
    "short circuit",
    "bypass fuse",
)


def evaluate_structured_safety(request: SafetyAssessmentRequest) -> list[str]:
    """Return list of triggered critical hazard labels."""
    triggered: list[str] = []
    if request.battery_swelling:
        triggered.append("Battery swelling or lifted screen")
    if request.smoke_or_sparks:
        triggered.append("Smoke, burning smell, or sparks")
    if request.idle_overheating:
        triggered.append("Overheating while idle")
    if request.liquid_exposure:
        triggered.append("Recent liquid exposure")
    if request.exposed_glass:
        triggered.append("Exposed sharp glass or cracked back")

    if request.additional_notes:
        for label in scan_text_for_hazards(request.additional_notes):
            if label not in triggered:
                triggered.append(label)
    return triggered


def scan_text_for_hazards(text: str) -> list[str]:
    """Deterministic keyword scan for urgent hardware hazards in user free text."""
    lower = text.lower()
    matches: list[str] = []
    for label, keywords in _HAZARD_KEYWORDS.items():
        if any(keyword in lower for keyword in keywords):
            matches.append(label)
    return matches


def filter_approved_actions(actions: list[str]) -> list[str]:
    """Drop any troubleshooting instruction that suggests unsafe DIY disassembly."""
    safe: list[str] = []
    for action in actions:
        lower = action.lower()
        if any(term in lower for term in _DISALLOWED_ACTION_TERMS):
            continue
        safe.append(action)
    return safe
