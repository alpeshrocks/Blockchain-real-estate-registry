const express = require('express');
const path = require('path');
const app = express();
app.use(express.static(path.join(__dirname, '..', 'web')));
app.listen(5173, ()=>console.log('Web served at http://localhost:5173'));
