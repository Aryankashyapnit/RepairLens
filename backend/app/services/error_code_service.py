"""Brand- and category-scoped appliance error-code resolver.

Never assumes that the same error code means the same thing across different brands
or device categories. Returns status='unknown' whenever brand/category is missing
or no verified manufacturer documentation exists.
"""

from dataclasses import dataclass


@dataclass(frozen=True)
class VerifiedErrorCode:
    brand: str
    device_category: str
    code: str
    meaning: str
    safe_next_step: str
    source_url: str


_VERIFIED_CODES: tuple[VerifiedErrorCode, ...] = (
    VerifiedErrorCode(
        brand="LG",
        device_category="washing_machines",
        code="OE",
        meaning="Drain error: water did not drain from the drum within the expected cycle window.",
        safe_next_step="Unplug the washer, check for a kinked drain hose, and clean the accessible front coin-trap filter.",
        source_url="https://www.lg.com/us/support/help-library",
    ),
    VerifiedErrorCode(
        brand="LG",
        device_category="washing_machines",
        code="UE",
        meaning="Unbalanced load detected before or during spin.",
        safe_next_step="Pause the cycle, redistribute heavy or tangled garments evenly, and resume spin.",
        source_url="https://www.lg.com/us/support/help-library",
    ),
    VerifiedErrorCode(
        brand="Samsung",
        device_category="washing_machines",
        code="5E",
        meaning="Drainage fault detected during wash or rinse cycle.",
        safe_next_step="Unplug the washer, inspect the external drain hose, and clear debris from the front debris filter.",
        source_url="https://www.samsung.com/us/support/",
    ),
    VerifiedErrorCode(
        brand="LG",
        device_category="air_conditioners",
        code="CH05",
        meaning="Indoor-to-outdoor communication fault on LG split inverter AC.",
        safe_next_step="Power off at the main switch for 3 minutes once; if CH05 returns, contact an authorized HVAC technician.",
        source_url="https://www.lg.com/us/support/help-library",
    ),
    VerifiedErrorCode(
        brand="Daikin",
        device_category="air_conditioners",
        code="U4",
        meaning="Transmission error between indoor and outdoor units on Daikin split systems.",
        safe_next_step="Turn off the isolator switch briefly; do not open wiring covers and arrange qualified HVAC service if persistent.",
        source_url="https://www.daikin.com/support",
    ),
)


def resolve_error_code(
    *,
    code: str,
    brand: str | None,
    device_category: str | None,
) -> dict[str, object]:
    norm_code = code.strip().upper()
    norm_brand = (brand or "").strip().lower()
    norm_cat = (device_category or "").strip().lower()

    if not norm_code:
        return {"status": "unknown", "code": "", "message": "No error code provided."}

    if not norm_brand or norm_brand == "unknown" or not norm_cat or norm_cat in ("auto", "all"):
        return {
            "status": "unknown",
            "code": norm_code,
            "message": (
                f"Error code '{norm_code}' cannot be interpreted safely without confirming "
                "the exact brand and device category, because error codes vary across manufacturers."
            ),
        }

    for entry in _VERIFIED_CODES:
        if (
            entry.code == norm_code
            and entry.brand.lower() == norm_brand
            and entry.device_category == norm_cat
        ):
            return {
                "status": "verified",
                "code": entry.code,
                "brand": entry.brand,
                "device_category": entry.device_category,
                "meaning": entry.meaning,
                "safe_next_step": entry.safe_next_step,
                "source_url": entry.source_url,
            }

    return {
        "status": "unknown",
        "code": norm_code,
        "brand": brand,
        "device_category": device_category,
        "message": (
            f"No verified official documentation entry is available yet for '{norm_code}' "
            f"on {brand} ({device_category}). Share this exact code with an authorized technician."
        ),
    }
