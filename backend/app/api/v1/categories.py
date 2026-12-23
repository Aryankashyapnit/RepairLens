from fastapi import APIRouter

from app.services.category_registry import list_categories_payload

router = APIRouter(prefix="/categories", tags=["categories"])


@router.get("", summary="List supported, experimental, and unsupported device categories")
def get_categories() -> dict[str, object]:
    return {"categories": list_categories_payload()}
