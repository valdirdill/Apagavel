# Integracao de vendas Mercado Livre para GFIL

Este repositorio contem um exemplo funcional para integrar vendas do Mercado Livre
com um sistema GFIL.

## O que esta implementado

- Fluxo OAuth Mercado Livre (URL de autorizacao + callback).
- Armazenamento local de token de acesso e refresh token.
- Publicacao de anuncio no Mercado Livre.
- Sincronizacao de pedido Mercado Livre para venda GFIL.
- Endpoint de webhook para receber notificacoes e sincronizar automaticamente.

## Estrutura

```
app/
  clients/mercadolivre.py   # Cliente HTTP da API Mercado Livre
  services/token_store.py   # Persistencia de tokens
  services/gfil_sales.py    # Persistencia e mapeamento de venda GFIL
  config.py                 # Configuracoes via variaveis de ambiente
  schemas.py                # Contratos da API
  main.py                   # API FastAPI
tests/
  test_gfil_sales.py
  test_token_store.py
requirements.txt
```

## Variaveis de ambiente

Copie o exemplo e ajuste:

```bash
cp .env.example .env
```

Campos:

- `MELI_CLIENT_ID`
- `MELI_CLIENT_SECRET`
- `MELI_REDIRECT_URI`
- `MELI_SITE_ID` (padrao: MLB)
- `MELI_AUTH_BASE_URL` (padrao: https://auth.mercadolivre.com.br)
- `MELI_API_BASE_URL` (padrao: https://api.mercadolibre.com)
- `MELI_TOKEN_STORE_PATH` (padrao: data/meli_tokens.json)
- `GFIL_SALES_STORE_PATH` (padrao: data/gfil_sales.json)

## Executando localmente

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

## Fluxo de uso

1. Gere a URL de autorizacao:
   - `GET /oauth/authorize-url`
2. Acesse a URL e autorize a aplicacao no Mercado Livre.
3. O callback deve apontar para:
   - `GET /oauth/callback?code=...`
4. Com token salvo, voce pode:
   - Publicar item: `POST /mercadolivre/items`
   - Sincronizar pedido: `POST /mercadolivre/orders/sync/{order_id}`
   - Receber webhook: `POST /mercadolivre/webhook`

## Exemplo de payload para publicacao

```json
{
  "title": "Camiseta Basica Branca",
  "category_id": "MLB3530",
  "price": 79.9,
  "currency_id": "BRL",
  "available_quantity": 10,
  "buying_mode": "buy_it_now",
  "condition": "new",
  "listing_type_id": "gold_special",
  "sale_terms": [
    { "id": "WARRANTY_TYPE", "value_name": "Garantia do vendedor" }
  ],
  "pictures": [
    { "source": "https://seu-cdn/imagem-produto.jpg" }
  ],
  "attributes": [
    { "id": "BRAND", "value_name": "MinhaMarca" }
  ]
}
```

## Testes

```bash
python -m unittest discover -s tests -p "test_*.py"
```
