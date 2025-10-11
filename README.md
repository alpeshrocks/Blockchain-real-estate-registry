# 🏠 Real Estate Chain — Pro

A production-style **Real Estate Blockchain Registry System** with:
- Property NFTs (ERC-721) + Fractional Ownership (ERC-20)
- Smart Escrow with multi-party approvals (buyer, seller, lender, govt)
- Dynamic Tax Module (bps table + oracle)
- DID/KYC verification registry
- Rental agreement automation
- Minimal multi-page Web Dapp (Registry, Escrow, Rental, Fractions, Analytics, Admin)
- Node/Express API with SQLite analytics and AI valuation mock
- Hardhat tests, CI workflow, and docs

## Quick Start

```bash
npm i
npx hardhat compile
npx hardhat node            # terminal 1
npx hardhat run scripts/deploy.js --network localhost   # terminal 2
npm run server              # API on http://localhost:4000
npm run web                 # serve /web on http://localhost:5173
```

Open `http://localhost:5173` and connect MetaMask (Localhost 8545).

## Snapshots

See `/web/snapshots/` or open **Snapshots** page in the web app.

![Registry](web/snapshots/registry.png)
![Escrow](web/snapshots/escrow.png)
![Rental](web/snapshots/rental.png)
![Analytics](web/snapshots/analytics.png)

## Repo Structure

- `contracts/` smart contracts (Solidity)
- `scripts/` deploy scripts (Hardhat)
- `test/` end-to-end tests
- `server/` Express API (analytics + valuation) and static server
- `web/` multi-page dapp (vanilla, Ethers + MetaMask)
- `.github/workflows/ci.yml` GitHub Actions

## Security & Notes

- Uses OpenZeppelin libs; **not audited**.
- Oracle + Valuation + DID are mocked for local demo; replace with real providers for production.
- MIT License.
