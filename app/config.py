from functools import lru_cache
import os

from pydantic import BaseModel


class Settings(BaseModel):
    meli_client_id: str = ""
    meli_client_secret: str = ""
    meli_redirect_uri: str = ""
    meli_site_id: str = "MLB"
    meli_auth_base_url: str = "https://auth.mercadolivre.com.br"
    meli_api_base_url: str = "https://api.mercadolibre.com"
    meli_token_store_path: str = "data/meli_tokens.json"
    gfil_sales_store_path: str = "data/gfil_sales.json"


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    return Settings(
        meli_client_id=os.getenv("MELI_CLIENT_ID", ""),
        meli_client_secret=os.getenv("MELI_CLIENT_SECRET", ""),
        meli_redirect_uri=os.getenv("MELI_REDIRECT_URI", ""),
        meli_site_id=os.getenv("MELI_SITE_ID", "MLB"),
        meli_auth_base_url=os.getenv("MELI_AUTH_BASE_URL", "https://auth.mercadolivre.com.br"),
        meli_api_base_url=os.getenv("MELI_API_BASE_URL", "https://api.mercadolibre.com"),
        meli_token_store_path=os.getenv("MELI_TOKEN_STORE_PATH", "data/meli_tokens.json"),
        gfil_sales_store_path=os.getenv("GFIL_SALES_STORE_PATH", "data/gfil_sales.json"),
    )
