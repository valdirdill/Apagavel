from typing import Any

from pydantic import BaseModel, Field


class OAuthURLResponse(BaseModel):
    url: str


class OAuthCallbackResponse(BaseModel):
    message: str
    expires_at: str


class ItemPublishRequest(BaseModel):
    title: str
    category_id: str
    price: float
    currency_id: str = "BRL"
    available_quantity: int = Field(default=1, ge=0)
    buying_mode: str = "buy_it_now"
    condition: str = "new"
    listing_type_id: str = "gold_special"
    sale_terms: list[dict[str, Any]] = Field(default_factory=list)
    pictures: list[dict[str, Any]] = Field(default_factory=list)
    attributes: list[dict[str, Any]] = Field(default_factory=list)


class SyncOrderResponse(BaseModel):
    message: str
    gfil_sale_id: str
    meli_order_id: str


class WebhookNotification(BaseModel):
    resource: str
    topic: str
    user_id: int | None = None
    application_id: int | None = None
    attempts: int | None = None
    sent: str | None = None
    received: str | None = None
