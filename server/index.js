const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');
const Database = require('better-sqlite3');
const fs = require('fs');
const path = require('path');

const addressesPath = path.join(__dirname, 'addresses.json');
const addresses = fs.existsSync(addressesPath) ? JSON.parse(fs.readFileSync(addressesPath, 'utf-8')) : {};

const app = express();
app.use(cors());
app.use(bodyParser.json());

// SQLite for analytics
const db = new Database(path.join(__dirname, 'analytics.db'));
db.exec(`
CREATE TABLE IF NOT EXISTS sales (
  id TEXT PRIMARY KEY,
  tokenId INTEGER,
  buyer TEXT,
  seller TEXT,
  region TEXT,
  price REAL,
  tax REAL,
  ts INTEGER
);
CREATE TABLE IF NOT EXISTS leases (
  id TEXT PRIMARY KEY,
  tokenId INTEGER,
  landlord TEXT,
  tenant TEXT,
  rent REAL,
  ts INTEGER,
  active INTEGER
);
`);

// Simple AI-ish valuation mock (linear model)
function estimateValuation({ sqft=1000, bedrooms=2, bathrooms=1, lat=34.05, lng=-118.24, year=1990 }){
  const base = 200 * sqft;       // $/sqft
  const roomAdj = 15000*bedrooms + 10000*bathrooms;
  const ageAdj = Math.max(0, (2025-year)) * -500;
  const locAdj = (35 - Math.abs(lat)) * 200 + (120 - Math.abs(lng)) * 100;
  return Math.max(50000, base + roomAdj + ageAdj + locAdj);
}

// Health endpoint
app.get('/api/health', (req,res)=>res.json({ok:true, addressesSet: !!addresses.PropertyRegistry}));

// Addresses
app.get('/api/addresses', (req, res) => res.json(addresses));

// Analytics endpoints
app.get('/api/analytics/sales', (req, res) => {
  const rows = db.prepare('SELECT * FROM sales ORDER BY ts DESC').all();
  res.json(rows);
});
app.post('/api/analytics/sales', (req, res) => {
  const { id, tokenId, buyer, seller, region, price, tax, ts } = req.body;
  db.prepare(`INSERT OR REPLACE INTO sales (id, tokenId, buyer, seller, region, price, tax, ts)
              VALUES (?, ?, ?, ?, ?, ?, ?, ?)`)
    .run(id, tokenId, buyer, seller, region, price, ts || Date.now());
  res.json({ ok: true });
});

app.get('/api/analytics/leases', (req, res) => {
  const rows = db.prepare('SELECT * FROM leases ORDER BY ts DESC').all();
  res.json(rows);
});
app.post('/api/analytics/leases', (req, res) => {
  const { id, tokenId, landlord, tenant, rent, ts, active } = req.body;
  db.prepare(`INSERT OR REPLACE INTO leases (id, tokenId, landlord, tenant, rent, ts, active)
              VALUES (?, ?, ?, ?, ?, ?, ?)`)
    .run(id, tokenId, landlord, tenant, rent, ts || Date.now(), active ? 1 : 0);
  res.json({ ok: true });
});

// Valuation
app.post('/api/valuation', (req, res) => {
  const est = estimateValuation(req.body || {});
  res.json({ estimateUSD: Math.round(est) });
});

app.listen(4000, () => console.log('API running on http://localhost:4000'));
