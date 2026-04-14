from __future__ import annotations

from typing import Any
from urllib.parse import urlencode

import requests


class MercadoLivreClient:
    def __init__(
        self,
        client_id: str,
        client_secret: str,
        redirect_uri: str,
        auth_base_url: str,
        api_base_url: str,
    ) -> None:
        self.client_id = client_id
        self.client_secret = client_secret
        self.redirect_uri = redirect_uri
        self.auth_base_url = auth_base_url.rstrip("/")
        self.api_base_url = api_base_url.rstrip("/")

    def build_authorize_url(self, state: str | None = None) -> str:
        params = {
            "response_type": "code",
            "client_id": self.client_id,
            "redirect_uri": self.redirect_uri,
        }
        if state:
            params["state"] = state
        return f"{self.auth_base_url}/authorization?{urlencode(params)}"

    def exchange_code_for_token(self, code: str) -> dict[str, Any]:
        payload = {
            "grant_type": "authorization_code",
            "client_id": self.client_id,
            "client_secret": self.client_secret,
            "code": code,
            "redirect_uri": self.redirect_uri,
        }
        response = requests.post(f"{self.api_base_url}/oauth/token", data=payload, timeout=30)
        response.raise_for_status()
        return response.json()

    def refresh_token(self, refresh_token: str) -> dict[str, Any]:
        payload = {
            "grant_type": "refresh_token",
            "client_id": self.client_id,
            "client_secret": self.client_secret,
            "refresh_token": refresh_token,
        }
        response = requests.post(f"{self.api_base_url}/oauth/token", data=payload, timeout=30)
        response.raise_for_status()
        return response.json()

    def publish_item(self, access_token: str, item_payload: dict[str, Any]) -> dict[str, Any]:
        headers = {"Authorization": f"Bearer {access_token}"}
        response = requests.post(
            f"{self.api_base_url}/items",
            headers=headers,
            json=item_payload,
            timeout=30,
        )
        response.raise_for_status()
        return response.json()

    def get_order(self, access_token: str, order_id: int) -> dict[str, Any]:
        headers = {"Authorization": f"Bearer {access_token}"}
        response = requests.get(
            f"{self.api_base_url}/orders/{order_id}",
            headers=headers,
            timeout=30,
        )
        response.raise_for_status()
        return response.json()
