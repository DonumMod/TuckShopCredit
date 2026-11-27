# ShopCredit – On-chain IOUs for Informal Retail Credit on Avalanche Fuji

**Hackathon Track 3 · Avalanche Uncharted Mini Hackathon (Johannesburg)**
Team1 Africa · Africa’s Blockchain Club · WeThinkCode_ · OKX

## Business Problem & Selling Point

Spaza shops and informal retailers routinely extend small credit (“book up”) to regular customers. Tracking is done in notebooks. When the book is lost, damaged, or disputed, both parties lose. Partial repayments are hard to prove.

**ShopCredit** creates a lightweight, acknowledged IOU on Avalanche:
- Retailer creates the debt record
- Customer explicitly acknowledges on-chain
- Anyone can make partial (or full) repayments
- Account auto-closes when remaining = 0
- All history is immutable and queryable

**End users**: Spaza / informal retailers + their credit customers.
**Stakeholders**: Retailer associations, future micro-lenders, credit-scoring experiments, OKX.

**Existing solutions**: Paper notebooks, verbal agreements, some basic digital ledgers.
**Differentiation**: Cryptographic acknowledgement by the customer, automatic settlement tracking, portable debt history that could later support reputation-based lending.

## Contract Features

- `createIOU(customer, amount, description)`
- `acknowledge(iouId)` – customer confirms
- `repay(iouId)` – payable, supports partial, auto-settles, refunds excess
- `cancelPending` (retailer, only before acknowledgement)
- Full views

## Quick Start

Clone the repository with its Foundry dependency, then create a local environment file:

```bash
git clone --recurse-submodules https://github.com/DonumMod/TuckShopCredit.git
cd TuckShopCredit
cp .env.example .env
```

Set `PRIVATE_KEY` in `.env` to a Fuji testnet wallet key before deploying. Do not commit `.env`.

```bash
forge build
forge create src/ShopCredit.sol:ShopCredit \
  --rpc-url https://api.avax-test.network/ext/bc/C/rpc \
  --private-key $PRIVATE_KEY \
  --broadcast
```

### Example flow
```bash
# Retailer creates IOU of 0.5 AVAX
cast send $CONTRACT "createIOU(address,uint256,string)" $CUSTOMER 500000000000000000 "Groceries + airtime" \
  --rpc-url $RPC --private-key $RETAILER_KEY

# Customer acknowledges
cast send $CONTRACT "acknowledge(uint256)" 0 --rpc-url $RPC --private-key $CUSTOMER_KEY

# Customer repays 0.2 AVAX
cast send $CONTRACT "repay(uint256)" 0 --value 0.2ether --rpc-url $RPC --private-key $CUSTOMER_KEY
```

## Sponsor Alignment
Avalanche Fuji deployment + clear path to OKX OS Wallet API for customer-facing history views.

Built for the Avalanche Uncharted Mini Hackathon 🇿🇦
