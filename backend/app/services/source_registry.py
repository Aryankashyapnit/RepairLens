"""Verified official manufacturer documentation source registry."""

from dataclasses import dataclass


@dataclass(frozen=True)
class VerifiedSource:
    source_id: str
    brand: str
    device_category: str
    title: str
    source_url: str
    device_applicability: str
    review_status: str
    last_verified_at: str


VERIFIED_SOURCES: tuple[VerifiedSource, ...] = (
    VerifiedSource(
        source_id="SRC-APPLE-PHONE",
        brand="Apple",
        device_category="smartphones",
        title="Apple iPhone Support",
        source_url="https://support.apple.com/iphone",
        device_applicability="iPhone models running iOS",
        review_status="verified",
        last_verified_at="2026-12-21",
    ),
    VerifiedSource(
        source_id="SRC-SAMSUNG-PHONE",
        brand="Samsung",
        device_category="smartphones",
        title="Samsung Mobile Support",
        source_url="https://www.samsung.com/us/support/mobile/phones/",
        device_applicability="Samsung Galaxy smartphones",
        review_status="verified",
        last_verified_at="2026-12-21",
    ),
    VerifiedSource(
        source_id="SRC-APPLE-MAC",
        brand="Apple",
        device_category="laptops",
        title="Apple Mac Support",
        source_url="https://support.apple.com/mac",
        device_applicability="MacBook Air, MacBook Pro, iMac",
        review_status="verified",
        last_verified_at="2026-12-23",
    ),
    VerifiedSource(
        source_id="SRC-LG-AC",
        brand="LG",
        device_category="air_conditioners",
        title="LG Air Conditioner Help Library",
        source_url="https://www.lg.com/us/support/help-library",
        device_applicability="LG Dual Inverter / Split & Window AC",
        review_status="verified",
        last_verified_at="2026-12-23",
    ),
    VerifiedSource(
        source_id="SRC-SAMSUNG-REF",
        brand="Samsung",
        device_category="refrigerators",
        title="Samsung Refrigerator Support",
        source_url="https://www.samsung.com/us/support/home-appliances/refrigerators/",
        device_applicability="Samsung Digital Inverter & French-Door Refrigerators",
        review_status="verified",
        last_verified_at="2026-12-23",
    ),
    VerifiedSource(
        source_id="SRC-WHIRLPOOL-WM",
        brand="Whirlpool",
        device_category="washing_machines",
        title="Whirlpool Washer Repair Support",
        source_url="https://www.whirlpool.com/services/repair-support.html",
        device_applicability="Whirlpool Front-Load & Top-Load Washers",
        review_status="verified",
        last_verified_at="2026-12-23",
    ),
    VerifiedSource(
        source_id="SRC-SONY-TV",
        brand="Sony",
        device_category="televisions",
        title="Sony Bravia Television Support",
        source_url="https://www.sony.com/electronics/support/televisions-projectors",
        device_applicability="Sony Bravia LED & OLED TVs",
        review_status="verified",
        last_verified_at="2026-12-23",
    ),
)


def lookup_sources(*, brand: str | None = None, device_category: str | None = None) -> list[dict[str, str]]:
    b_low = (brand or "").strip().lower()
    c_low = (device_category or "").strip().lower()
    out: list[dict[str, str]] = []
    for s in VERIFIED_SOURCES:
        if c_low and c_low not in ("auto", "all") and s.device_category != c_low:
            continue
        if b_low and b_low != "unknown" and s.brand.lower() != b_low:
            continue
        out.append(
            {
                "source_id": s.source_id,
                "brand": s.brand,
                "device_category": s.device_category,
                "title": s.title,
                "source_url": s.source_url,
                "device_applicability": s.device_applicability,
                "review_status": s.review_status,
                "last_verified_at": s.last_verified_at,
            }
        )
    return out
