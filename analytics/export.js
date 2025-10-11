const fs = require('fs');
const path = require('path');
const Database = require('better-sqlite3');

const db = new Database(path.join(__dirname, '..', 'server', 'analytics.db'));
const rows = db.prepare('SELECT region, SUM(price) as volume, SUM(tax) as taxes FROM sales GROUP BY region').all();
fs.writeFileSync(path.join(__dirname, 'dashboard.json'), JSON.stringify(rows, null, 2));
console.log('analytics/dashboard.json written');
