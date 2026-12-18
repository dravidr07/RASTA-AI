from pathlib import Path
import json

from fastapi import APIRouter, HTTPException, Query

router = APIRouter(prefix="/tenders", tags=["Government Tenders"])

DATA_FILE = Path(__file__).resolve().parents[1] / "data" / "tenders.json"


def load_tenders():
    if not DATA_FILE.exists():
        return []

    try:
        content = DATA_FILE.read_text(encoding="utf-8-sig")
        data = json.loads(content)

        if not isinstance(data, list):
            raise ValueError("Tender data must be a JSON list.")

        return data

    except (json.JSONDecodeError, ValueError) as error:
        raise HTTPException(
            status_code=500,
            detail=f"Tender data file is invalid: {error}",
        )


@router.get("/")
def get_tenders(
    village: str = Query(default="Poonthandalam"),
    block: str = Query(default="Kundrathur"),
    verification_status: str | None = Query(default=None),
):
    records = load_tenders()

    results = [
        item for item in records
        if item.get("village", "").lower() == village.lower()
        and item.get("block", "").lower() == block.lower()
    ]

    if verification_status:
        results = [
            item for item in results
            if item.get("verification_status", "").lower()
            == verification_status.lower()
        ]

    return {
        "success": True,
        "coverage": {
            "village": village,
            "block": block,
            "district": "Kancheepuram",
            "state": "Tamil Nadu",
        },
        "count": len(results),
        "tenders": results,
        "notice": (
            "Records must be checked against original government "
            "documents before being marked officially verified."
        ),
    }
