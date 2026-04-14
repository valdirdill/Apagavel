from __future__ import annotations

import json
from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path
from threading import Lock
from typing import Any


class GFILSalesStore:
    def __init__(self, path: str) -> None:
        self.path = Path(path)
        self.path.parent.mkdir(parents=True, exist_ok=True)
        self._lock = Lock()
        if not self.path.exists():
            self.path.write_text("[]", encoding="utf-8")

    def _read(self) -> list[dict[str, Any]]:
        raw = self.path.read_text(encoding="utf-8").strip()
        return json.loads(raw) if raw else []

    def _write(self, payload: list[dict[str, Any]]) -> None:
        self.path.write_text(json.dumps(payload, indent=2, ensure_ascii=True), encoding="utf-8")

    def list_sales(self) -> list[dict[str, Any]]:
        with self._lock:
            return self._read()

    def upsert_from_meli_order(self, order_payload: dict[str, Any]) -> dict[str, Any]:
        order_id = str(order_payload.get("id"))
        order_items = order_payload.get("order_items", [])
        computed_total = Decimal("0")
        for item in order_items:
            quantity = int(item.get("quantity", 1))
            unit_price = Decimal(str(item.get("unit_price", 0)))
            computed_total += unit_price * Decimal(quantity)

        total_amount = order_payload.get("total_amount")
        if total_amount is None:
            total_amount = float(computed_total.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP))

        sale_payload = {
            "gfil_sale_id": f"GFIL-ML-{order_id}",
            "source": "mercado_livre",
            "meli_order_id": order_id,
            "status": order_payload.get("status", "unknown"),
            "currency_id": order_payload.get("currency_id", "BRL"),
            "total_amount": float(total_amount),
            "date_created": order_payload.get("date_created"),
            "buyer": {
                "id": order_payload.get("buyer", {}).get("id"),
                "nickname": order_payload.get("buyer", {}).get("nickname"),
                "first_name": order_payload.get("buyer", {}).get("first_name"),
                "last_name": order_payload.get("buyer", {}).get("last_name"),
                "email": order_payload.get("buyer", {}).get("email"),
            },
            "items": [
                {
                    "external_item_id": item.get("item", {}).get("id"),
                    "title": item.get("item", {}).get("title"),
                    "quantity": item.get("quantity", 1),
                    "unit_price": item.get("unit_price", 0),
                }
                for item in order_items
            ],
            "shipping": order_payload.get("shipping", {}),
            "raw_order": order_payload,
        }

        with self._lock:
            records = self._read()
            for index, existing in enumerate(records):
                if existing.get("meli_order_id") == order_id:
                    records[index] = sale_payload
                    self._write(records)
                    return sale_payload

            records.append(sale_payload)
            self._write(records)
            return sale_payload
