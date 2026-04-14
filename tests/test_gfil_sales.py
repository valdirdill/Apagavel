import tempfile
import unittest
from pathlib import Path

from app.services.gfil_sales import GFILSalesStore


class GFILSalesStoreTests(unittest.TestCase):
    def test_upsert_from_meli_order_creates_and_updates(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            store_path = Path(tmp_dir) / "sales.json"
            store = GFILSalesStore(str(store_path))

            base_order = {
                "id": 10101,
                "status": "payment_required",
                "currency_id": "BRL",
                "buyer": {"first_name": "Ana", "last_name": "Silva", "email": "ana@xpto.com"},
                "order_items": [
                    {
                        "item": {"id": "MLB123", "title": "Produto 1"},
                        "quantity": 2,
                        "unit_price": 74.95,
                    }
                ],
            }
            created = store.upsert_from_meli_order(base_order)
            self.assertEqual("GFIL-ML-10101", created["gfil_sale_id"])
            self.assertEqual("payment_required", created["status"])
            self.assertEqual(149.9, created["total_amount"])
            self.assertEqual(1, len(created["items"]))

            updated_order = dict(base_order)
            updated_order["status"] = "paid"
            updated = store.upsert_from_meli_order(updated_order)
            self.assertEqual("paid", updated["status"])
            self.assertEqual(1, len(store.list_sales()))


if __name__ == "__main__":
    unittest.main()
