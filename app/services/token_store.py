from __future__ import annotations

import json
from datetime import datetime, timezone
from pathlib import Path
from threading import Lock
from typing import Any


class TokenStore:
    def __init__(self, path: str) -> None:
        self.path = Path(path)
        self.path.parent.mkdir(parents=True, exist_ok=True)
        self._lock = Lock()

    def load(self) -> dict[str, Any] | None:
        with self._lock:
            if not self.path.exists():
                return None
            raw = json.loads(self.path.read_text(encoding="utf-8"))
            if "created_at" not in raw:
                raw["created_at"] = datetime.now(timezone.utc).isoformat()
            return raw

    def save(self, token: dict[str, Any]) -> None:
        with self._lock:
            payload = dict(token)
            payload.setdefault("created_at", datetime.now(timezone.utc).isoformat())
            self.path.write_text(
                json.dumps(payload, indent=2, ensure_ascii=True),
                encoding="utf-8",
            )
