from __future__ import annotations

from datetime import datetime, timedelta, timezone
from typing import Any

from fastapi import FastAPI, HTTPException
from fastapi.responses import JSONResponse

from app.clients.mercadolivre import MercadoLivreClient
from app.config import get_settings
from app.schemas import (
    ItemPublishRequest,
    OAuthCallbackResponse,
    OAuthURLResponse,
    SyncOrderResponse,
    WebhookNotification,
)
from app.services.gfil_sales import GFILSalesStore
from app.services.token_store import TokenStore

settings = get_settings()
app = FastAPI(title="GFIL + Mercado Livre Integration", version="1.0.0")

token_store = TokenStore(settings.meli_token_store_path)
gfil_sales_store = GFILSalesStore(settings.gfil_sales_store_path)
meli_client = MercadoLivreClient(
    client_id=settings.meli_client_id,
    client_secret=settings.meli_client_secret,
    redirect_uri=settings.meli_redirect_uri,
    auth_base_url=settings.meli_auth_base_url,
    api_base_url=settings.meli_api_base_url,
)


def _token_or_401() -> dict[str, Any]:
    token_data = token_store.load()
    if not token_data:
        raise HTTPException(status_code=401, detail="Token Mercado Livre nao configurado.")
    return token_data


def _maybe_refresh_token(token_data: dict[str, Any]) -> dict[str, Any]:
    expires_at = token_data.get("expires_at")
    refresh_token = token_data.get("refresh_token")
    if not expires_at or not refresh_token:
        return token_data

    expires_at_dt = datetime.fromisoformat(expires_at)
    if expires_at_dt - datetime.now(timezone.utc) > timedelta(minutes=2):
        return token_data

    refreshed = meli_client.refresh_token(refresh_token)
    updated = {
        "access_token": refreshed["access_token"],
        "refresh_token": refreshed.get("refresh_token", refresh_token),
        "expires_at": (
            datetime.now(timezone.utc) + timedelta(seconds=refreshed.get("expires_in", 21600))
        ).isoformat(),
        "scope": refreshed.get("scope"),
        "user_id": refreshed.get("user_id"),
        "token_type": refreshed.get("token_type"),
    }
    token_store.save(updated)
    return updated


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/oauth/authorize-url", response_model=OAuthURLResponse)
def oauth_authorize_url() -> OAuthURLResponse:
    if not settings.meli_client_id or not settings.meli_redirect_uri:
        raise HTTPException(status_code=400, detail="Configure MELI_CLIENT_ID e MELI_REDIRECT_URI.")
    return OAuthURLResponse(url=meli_client.build_authorize_url())


@app.get("/oauth/callback", response_model=OAuthCallbackResponse)
def oauth_callback(code: str) -> OAuthCallbackResponse:
    if not settings.meli_client_secret:
        raise HTTPException(status_code=400, detail="Configure MELI_CLIENT_SECRET.")
    token = meli_client.exchange_code_for_token(code)
    token_payload = {
        "access_token": token["access_token"],
        "refresh_token": token["refresh_token"],
        "expires_at": (datetime.now(timezone.utc) + timedelta(seconds=token["expires_in"])).isoformat(),
        "scope": token.get("scope"),
        "user_id": token.get("user_id"),
        "token_type": token.get("token_type"),
    }
    token_store.save(token_payload)
    return OAuthCallbackResponse(
        message="Token salvo com sucesso.",
        expires_at=token_payload["expires_at"],
    )


@app.post("/mercadolivre/items")
def publish_item(payload: ItemPublishRequest) -> JSONResponse:
    token_data = _maybe_refresh_token(_token_or_401())
    result = meli_client.publish_item(token_data["access_token"], payload.model_dump())
    return JSONResponse(status_code=201, content=result)


@app.post("/mercadolivre/orders/sync/{order_id}", response_model=SyncOrderResponse)
def sync_order(order_id: int) -> SyncOrderResponse:
    token_data = _maybe_refresh_token(_token_or_401())
    order = meli_client.get_order(token_data["access_token"], order_id)
    gfil_sale = gfil_sales_store.upsert_from_meli_order(order)
    return SyncOrderResponse(
        message="Pedido sincronizado para venda GFIL.",
        gfil_sale_id=gfil_sale["gfil_sale_id"],
        meli_order_id=gfil_sale["meli_order_id"],
    )


@app.post("/mercadolivre/webhook")
def webhook(notification: WebhookNotification) -> dict[str, str]:
    if notification.topic != "orders_v2":
        return {"status": "ignored"}

    token_data = _maybe_refresh_token(_token_or_401())
    resource = notification.resource.strip("/")
    order_id_str = resource.split("/")[-1]
    try:
        order_id = int(order_id_str)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail="Webhook de pedido invalido.") from exc

    order = meli_client.get_order(token_data["access_token"], order_id)
    gfil_sales_store.upsert_from_meli_order(order)
    return {"status": "synced"}
