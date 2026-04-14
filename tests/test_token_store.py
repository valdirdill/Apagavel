import tempfile
import unittest
from pathlib import Path

from app.services.token_store import TokenStore


class TokenStoreTests(unittest.TestCase):
    def test_save_and_load_token_data(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            store_path = Path(tmp_dir) / "tokens.json"
            store = TokenStore(str(store_path))

            payload = {
                "access_token": "token-1",
                "refresh_token": "refresh-1",
                "expires_in": 10800,
                "user_id": 123,
            }
            store.save(payload)
            loaded = store.load()

            self.assertIsNotNone(loaded)
            self.assertEqual(payload["access_token"], loaded["access_token"])
            self.assertEqual(payload["refresh_token"], loaded["refresh_token"])
            self.assertEqual(payload["user_id"], loaded["user_id"])
            self.assertIn("created_at", loaded)

    def test_missing_store_returns_none(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            store_path = Path(tmp_dir) / "tokens.json"
            store = TokenStore(str(store_path))
            self.assertIsNone(store.load())


if __name__ == "__main__":
    unittest.main()
