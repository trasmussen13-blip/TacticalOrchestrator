const express = require('express');
const path = require('path');

const app = express();
app.disable('x-powered-by');
app.use(express.json({ limit: '2mb' }));
app.use(express.static(path.join(__dirname, 'public')));

const PORT = Number(process.env.TAC_PORT || 3000);
let activePsk = process.env.TAC_PSK || null;
let latestState = { missionTime: 0, qrfTargets: [], fireTargets: [], modules: [] };
let commandQueue = [];
const MAX_PENDING_COMMANDS = 100;

function isLoopbackAddress(address) {
  return address === '127.0.0.1' || address === '::1' || address === '::ffff:127.0.0.1';
}

app.post('/sync', (req, res) => {
  if (!isLoopbackAddress(req.socket.remoteAddress)) {
    return res.status(403).json({ error: 'Sync restricted to local Arma client' });
  }
  const incomingPsk = req.header('X-TAC-PSK');
  if (!incomingPsk) {
    return res.status(401).json({ error: 'Missing bridge PSK' });
  }
  if (!activePsk) {
    activePsk = incomingPsk;
  } else if (incomingPsk !== activePsk) {
    return res.status(401).json({ error: 'Invalid bridge PSK' });
  }
  if (!req.body || typeof req.body !== 'object') {
    return res.status(400).json({ error: 'Invalid mission state' });
  }
  latestState = req.body;
  const outgoing = commandQueue.slice();
  commandQueue = [];
  res.json(outgoing);
});

function verifyPsk(req, res, next) {
  const provided = req.header('X-TAC-PSK') || req.query.psk;
  if (provided !== activePsk) {
    return res.status(401).json({ error: 'Invalid Pre-Shared Key (PSK)' });
  }
  next();
}

app.get('/api/state', verifyPsk, (req, res) => {
  res.json(latestState);
});

app.post('/api/command', verifyPsk, (req, res) => {
  const command = req.body;
  if (!command || typeof command !== 'object') {
    return res.status(400).json({ error: 'Invalid command' });
  }
  if (!['EXEC_QRF', 'EXEC_FIRES', 'EXEC_SECTOR'].includes(command.type)) {
    return res.status(400).json({ error: 'Unknown command type' });
  }
  if (typeof command.moduleNetId !== 'string') {
    return res.status(400).json({ error: 'A module is required' });
  }
  if (command.type === 'EXEC_QRF') {
    if (!Number.isInteger(command.reqIdx) || command.reqIdx < 0) {
      return res.status(400).json({ error: 'Invalid QRF target index' });
    }
  }
  if (command.type === 'EXEC_FIRES') {
    if (!Number.isInteger(command.reqIdx) || command.reqIdx < 0 ||
        ![3, 6, 12].includes(command.rounds)) {
      return res.status(400).json({ error: 'Invalid fire mission' });
    }
  }
  if (command.type === 'EXEC_SECTOR') {
    if (!['ATTACK', 'FALLBACK'].includes(command.action)) {
      return res.status(400).json({ error: 'Invalid sector action' });
    }
    if (command.action === 'ATTACK') {
      if (!Array.isArray(command.rallyPos) || command.rallyPos.length < 2 ||
          !Number.isFinite(command.rallyPos[0]) || !Number.isFinite(command.rallyPos[1])) {
        if (!Array.isArray(command.rallyPos) || command.rallyPos.length !== 0) {
          return res.status(400).json({ error: 'Invalid rally position' });
        }
      }
    }
  }
  if (commandQueue.length >= MAX_PENDING_COMMANDS) {
    return res.status(429).json({ error: 'Command queue is full' });
  }
  commandQueue.push(command);
  res.json({ status: 'QUEUED', pending: commandQueue.length });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`[TAC-HQ] Command Board active at http://localhost:${PORT}`);
  console.log('[TAC-HQ] Tablet URL: http://<Zeus-PC-LAN-IP>:' + PORT);
});
