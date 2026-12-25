"""Deterministic safety assessment, free-text hazard scanning, and action filtering."""

from app.schemas.diagnostics import SafetyAssessmentRequest

EMERGENCY_STEPS: list[str] = [
    "Unplug or disconnect the device from power if safe to do so.",
    "Move away from heat, smoke, water, gas/refrigerant odor, or flammable materials.",
    "Do not open enclosures, touch exposed wiring, puncture batteries, or bypass safety switches.",
    "If you see smoke, fire, or smell gas, leave the area and contact emergency services.",
]

PROFESSIONAL_REFERRAL_MESSAGE = (
    "Avoid opening sealed enclosures, touching live electrical circuits, or handling refrigerants. "
    "Consult a certified technician, licensed electrician, or authorized service center."
)

APPROVED_SAFE_GUIDANCE: list[str] = [
    "Check external power cords, wall outlets, and washable filters only when unplugged.",
    "Note any error codes or indicator blinks to share with a qualified technician.",
    "Stop use immediately if the device becomes hot, sparks, leaks, or emits an unusual odor.",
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
    "Electrical shock or exposed live wiring": (
        "electric shock",
        "shocked me",
        "tingling",
        "exposed wire",
        "exposed wiring",
        "frayed cord",
        "bare wire",
        "trips breaker",
        "melted plug",
    ),
    "Gas or refrigerant leak hazard": (
        "gas leak",
        "smell gas",
        "rotten egg",
        "refrigerant leak",
        "hissing pipe",
        "freon",
    ),
    "Moving component or pressurized hazard": (
        "jammed blade",
        "spins with lid open",
        "microwave sparking",
        "steam valve stuck",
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
    "discharge capacitor",
    "touch capacitor",
    "handle refrigerant",
    "bypass interlock",
    "bypass thermostat",
    "live circuit",
    "high voltage",
    "open microwave",
    "open inverter",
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
    if request.electrical_shock or request.exposed_wiring:
        triggered.append("Electrical shock or exposed live wiring")
    if request.gas_or_refrigerant:
        triggered.append("Gas or refrigerant leak hazard")
    if request.moving_parts:
        triggered.append("Moving component or pressurized hazard")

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
