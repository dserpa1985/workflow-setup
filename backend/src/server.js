require('dotenv').config();
const path = require('path');
const express = require('express');
const helmet = require('helmet');
const cors = require('cors');

const authRoutes = require('./routes/auth');
const listingsRoutes = require('./routes/listings');

const app = express();
const PORT = process.env.PORT || 3000;
const HOST = process.env.HOST || '127.0.0.1';
const frontendDir = path.resolve(__dirname, '../../frontend');

app.use(
  helmet({
    contentSecurityPolicy: false,
  })
);
app.use(cors());
app.use(express.json());

app.use(express.static(frontendDir));

app.get('/health', (req, res) => {
  res.json({ ok: true, service: 'deva-marketplace' });
});

app.use('/api/auth', authRoutes);
app.use('/api/listings', listingsRoutes);

app.get('*', (req, res) => {
  res.sendFile(path.join(frontendDir, 'index.html'));
});

app.listen(PORT, HOST, () => {
  console.log(`DEVA Marketplace listening at http://${HOST}:${PORT}`);
});
