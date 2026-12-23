"""Modular device category registry for RepairLens universal diagnostics."""

from dataclasses import dataclass
from typing import Literal

SupportStatus = Literal["supported", "experimental", "unsupported"]


@dataclass(frozen=True)
class DeviceCategoryInfo:
    id: str
    display_name: str
    domain_group: str
    support_status: SupportStatus
    kb_record_count: int
    description: str
    safety_focus: tuple[str, ...]


DEVICE_CATEGORIES: tuple[DeviceCategoryInfo, ...] = (
    DeviceCategoryInfo(
        id="smartphones",
        display_name="Smartphones",
        domain_group="consumer_electronics",
        support_status="supported",
        kb_record_count=32,
        description="Android and iOS smartphones.",
        safety_focus=("battery_swelling", "smoke_or_sparks", "idle_overheating", "liquid_exposure", "exposed_glass"),
    ),
    DeviceCategoryInfo(
        id="laptops",
        display_name="Computers & Laptops",
        domain_group="consumer_electronics",
        support_status="experimental",
        kb_record_count=30,
        description="Windows, macOS, and Linux laptops and desktops.",
        safety_focus=("battery_swelling", "smoke_or_sparks", "idle_overheating", "liquid_exposure", "electrical_shock"),
    ),
    DeviceCategoryInfo(
        id="air_conditioners",
        display_name="Air Conditioners",
        domain_group="home_appliances",
        support_status="experimental",
        kb_record_count=30,
        description="Split, window, and inverter air conditioners.",
        safety_focus=("electrical_shock", "smoke_or_sparks", "gas_or_refrigerant", "water_and_electricity"),
    ),
    DeviceCategoryInfo(
        id="refrigerators",
        display_name="Refrigerators",
        domain_group="home_appliances",
        support_status="experimental",
        kb_record_count=30,
        description="Single-door, double-door, and side-by-side refrigerators.",
        safety_focus=("electrical_shock", "smoke_or_sparks", "gas_or_refrigerant", "water_and_electricity"),
    ),
    DeviceCategoryInfo(
        id="washing_machines",
        display_name="Washing Machines",
        domain_group="home_appliances",
        support_status="experimental",
        kb_record_count=30,
        description="Front-load and top-load automatic washing machines.",
        safety_focus=("electrical_shock", "smoke_or_sparks", "water_and_electricity", "moving_parts"),
    ),
    DeviceCategoryInfo(
        id="televisions",
        display_name="Televisions & Monitors",
        domain_group="consumer_electronics",
        support_status="experimental",
        kb_record_count=30,
        description="LED, QLED, OLED TVs and external displays.",
        safety_focus=("electrical_shock", "smoke_or_sparks", "liquid_exposure", "physical_mount"),
    ),
    DeviceCategoryInfo(
        id="kitchen_appliances",
        display_name="Kitchen Appliances",
        domain_group="home_appliances",
        support_status="unsupported",
        kb_record_count=0,
        description="Microwaves, mixer grinders, kettles, induction cooktops, water purifiers.",
        safety_focus=("electrical_shock", "smoke_or_sparks", "water_and_electricity", "moving_parts"),
    ),
    DeviceCategoryInfo(
        id="electrical_equipment",
        display_name="Electrical Equipment",
        domain_group="electrical_equipment",
        support_status="unsupported",
        kb_record_count=0,
        description="Fans, motors, pumps, inverters, UPS, batteries, solar equipment.",
        safety_focus=("electrical_shock", "smoke_or_sparks", "battery_swelling", "moving_parts"),
    ),
)

_CATEGORY_MAP = {c.id: c for c in DEVICE_CATEGORIES}


def get_category(category_id: str | None) -> DeviceCategoryInfo | None:
    if not category_id:
        return None
    return _CATEGORY_MAP.get(category_id.strip().lower())


def list_categories_payload() -> list[dict[str, object]]:
    return [
        {
            "id": c.id,
            "display_name": c.display_name,
            "domain_group": c.domain_group,
            "support_status": c.support_status,
            "kb_record_count": c.kb_record_count,
            "description": c.description,
            "safety_focus": list(c.safety_focus),
        }
        for c in DEVICE_CATEGORIES
    ]
