# Tactical Orchestrator — Web Command Board & Connection Bridge

This module provides an external **HTTP Command Board** that runs directly on the **Zeus client PC**, keeping your dedicated server (Windows, Linux, or Docker) 100% pure SQF with zero external server dependencies.

---

## 1. Git Repository Structure

```text
TacticalOrchestrator/
├── .gitignore
├── README.md
├── mod/                                      # Arma 3 Addon (@TacticalOrchestrator)
│   └── addons/
│       └── tac_orchestrator/
│           ├── config.cpp
│           ├── CfgFunctions.hpp
│           └── functions/
│               └── zeus/
│                   ├── fn_initWebBridge.sqf
│                   ├── fn_postInitZeus.sqf
│                   └── fn_clientHttpSync.sqf
├── extension/                                # Client-side Rust DLL (tac_http_bridge_x64.dll)
│   ├── Cargo.toml
│   └── src/
│       └── lib.rs
└── web-board/                                # Local Node.js Web Server & Tablet UI
    ├── package.json
    ├── server.js
    └── public/
        ├── index.html
        └── unit-theme.css
```

---

## 2. `.gitignore`

```gitignore
# Build Artifacts & Compiled Binaries
*.pbo
*.bisign
*.bikey
/extension/target/
*.dll
*.so
*.pdb

# Node.js
/web-board/node_modules/
npm-debug.log*
.env

# OS & Editor Files
.DS_Store
Thumbs.db
.vscode/
```

---

## 3. Arma 3 Eden Setup Module & Client Sync (`mod/`)

### `mod/addons/tac_orchestrator/config.cpp` (Web Config Module)

```cpp
class TAC_Module_WebConfig: Module_F {
    scope = 2;              // Visible in Eden Editor
    scopeCurator = 1;       // Configured at mission design time
    displayName = "HQ Web Bridge Setup (Port, PSK & UI)";
    category = "TAC_Orchestrator_Category";
    function = "TAC_fnc_initWebBridge";
    functionPriority = 1;
    isGlobal = 0;           // Server-side execution keeps PSK off regular player clients
    isTriggerActivated = 0;
    isDisposable = 1;

    class Attributes: AttributesBase {
        class BridgeEnabled: Checkbox {
            property = "TAC_WebConfig_BridgeEnabled";
            displayName = "Enable External Web Command Board";
            tooltip = "Enables the client-side HTTP bridge for 2nd monitor / tablet control";
            defaultValue = "true";
        };
        class DisableIngameUI: Checkbox {
            property = "TAC_WebConfig_DisableIngameUI";
            displayName = "Disable In-Game Zeus Command Board";
            tooltip = "Hides the in-game ZEN Command Board module & hotkey when using the external Web UI";
            defaultValue = "false";
        };
        class HttpPort: Edit {
            property = "TAC_WebConfig_HttpPort";
            displayName = "HTTP Port";
            tooltip = "Localhost port for the Zeus client web server (Default: 3000)";
            typeName = "NUMBER";
            defaultValue = "3000";
        };
        class PreSharedKey: Edit {
            property = "TAC_WebConfig_PreSharedKey";
            displayName = "Pre-Shared Key (PSK)";
            tooltip = "Secret PIN/Token required by the Zeus browser/tablet";
            typeName = "STRING";
            defaultValue = "CHANGE_ME_1234";
        };
        class ModuleDescription: ModuleDescription {};
    };

    class ModuleDescription: ModuleDescription {
        description = "Configures the external Web Command Board port/PSK and optionally disables the in-game ZEN Command Board.";
    };
};
```

### `mod/addons/tac_orchestrator/functions/zeus/fn_initWebBridge.sqf`

```sqf
/*
    Function: TAC_fnc_initWebBridge
    Runs on Server when Eden setup module initializes; sends Port & PSK only to Zeus clients.
*/
params ["_logic", "_units", "_activated"];

if (!isServer || !_activated) exitWith {};

private _bridgeEnabled   = _logic getVariable ["BridgeEnabled", true];
private _disableIngameUI = _logic getVariable ["DisableIngameUI", false];
private _port            = _logic getVariable ["HttpPort", 3000];
private _psk             = _logic getVariable ["PreSharedKey", ""];

missionNamespace setVariable ["TAC_DisableIngameUI", _disableIngameUI, true];
missionNamespace setVariable ["TAC_WebBridgeEnabled", _bridgeEnabled, true];

if (!_bridgeEnabled) exitWith {};

// Replicate credentials exclusively to active Zeus curator clients
{
    private _curatorUnit = getAssignedCuratorUnit _x;
    if (!isNull _curatorUnit && isPlayer _curatorUnit) then {
        missionNamespace setVariable ["TAC_WebBridgePort", _port, owner _curatorUnit];
        missionNamespace setVariable ["TAC_WebBridgePSK", _psk, owner _curatorUnit];
    };
} forEach allCurators;
```

### `mod/addons/tac_orchestrator/functions/zeus/fn_postInitZeus.sqf`

```sqf
/*
    Function: TAC_fnc_postInitZeus
    Runs on client postInit: registers in-game UI (unless disabled) and starts client HTTP sync.
*/
if (!hasInterface) exitWith {};

[] spawn {
    sleep 1.5;

    private _disableIngameUI = missionNamespace getVariable ["TAC_DisableIngameUI", false];
    private _bridgeEnabled   = missionNamespace getVariable ["TAC_WebBridgeEnabled", true];

    if (!_disableIngameUI) then {
        if (!isNil "ZEN_fnc_addCustomModule") then {
            ["Tactical Orchestrator", "Zeus Command Board", {
                params ["_modulePos", "_attachedObject"];
                [_modulePos] call TAC_fnc_openCommandBoard;
            }] call ZEN_fnc_addCustomModule;
        };

        if (!isNil "CBA_fnc_addKeybind") then {
            [
                "Tactical Orchestrator",
                "TAC_OpenCommandBoardKey",
                ["Open Zeus Command Board", "Opens the Tactical HQ Command Board at cursor when in Zeus"],
                {
                    if (isNull findDisplay 312) exitWith { false };
                    private _cursorPos = screenToWorld [0.5, 0.5];
                    [_cursorPos] call TAC_fnc_openCommandBoard;
                    true
                },
                {},
                [0x2E, [true, true, false]] // Ctrl + Shift + C
            ] call CBA_fnc_addKeybind;
        };
    };

    if (_bridgeEnabled) then {
        [] call TAC_fnc_clientHttpSync;
    };
};
```

### `mod/addons/tac_orchestrator/functions/zeus/fn_clientHttpSync.sqf`

```sqf
/*
    Function: TAC_fnc_clientHttpSync
    Runs ONLY on the Zeus Client PC. Pushes public state to local DLL and forwards web orders to server.
*/
if (!hasInterface) exitWith {};

[] spawn {
    waitUntil { sleep 2; !isNull (getAssignedCuratorLogic player) };

    private _port = missionNamespace getVariable ["TAC_WebBridgePort", 3000];
    private _psk  = missionNamespace getVariable ["TAC_WebBridgePSK", ""];

    "tac_http_bridge" callExtension ["INIT", [toJSON (createHashMapFromArray [
        ["port", _port],
        ["psk", _psk]
    ])]];

    while {!isNull (getAssignedCuratorLogic player)} do {
        private _qrfList = [];
        {
            _x params ["_enemyGrp", "_pos", "_time", "_reporter"];
            if ({alive _x} count (units _enemyGrp) > 0 || !isNull _reporter) then {
                _qrfList pushBack createHashMapFromArray [
                    ["id", _forEachIndex],
                    ["grid", mapGridPosition _pos],
                    ["pos", _pos],
                    ["age", round (time - _time)],
                    ["reporter", if (isNull _reporter) then { "UNKNOWN" } else { groupId _reporter }]
                ];
            };
        } forEach (missionNamespace getVariable ["TAC_QRFTargets", []]);

        private _firesList = [];
        {
            _x params ["_enemyGrp", "_pos", "_time", "_role", "_count"];
            if ({alive _x} count (units _enemyGrp) > 0) then {
                _firesList pushBack createHashMapFromArray [
                    ["id", _forEachIndex],
                    ["grid", mapGridPosition _pos],
                    ["pos", _pos],
                    ["age", round (time - _time)],
                    ["spotter", _role],
                    ["units", _count]
                ];
            };
        } forEach (missionNamespace getVariable ["TAC_FireSupportTargets", []]);

        private _modList = [];
        {
            if (!isNull _x) then {
                private _grps = _x getVariable ["TAC_AssignedGroups", []];
                private _aliveGrps = { ({alive _x} count (units _x)) > 0 } count _grps;
                private _doc = _x getVariable ["TAC_ModuleDoctrine", ""];

                _modList pushBack createHashMapFromArray [
                    ["netId", netId _x],
                    ["doctrine", _doc],
                    ["grid", mapGridPosition _x],
                    ["aliveGroups", _aliveGrps],
                    ["totalGroups", count _grps]
                ];
            };
        } forEach (missionNamespace getVariable ["TAC_RegisteredModules", []]);

        private _payload = toJSON (createHashMapFromArray [
            ["missionTime", round time],
            ["qrfTargets", _qrfList],
            ["fireTargets", _firesList],
            ["modules", _modList]
        ]);

        private _rawResponse = "tac_http_bridge" callExtension ["SYNC", [_payload]];
        _rawResponse params ["_cmdJson", "_returnCode"];

        if (_returnCode == 200 && _cmdJson != "" && _cmdJson != "[]") then {
            private _commands = fromJSON _cmdJson;
            {
                private _type = _x getOrDefault ["type", ""];
                switch (_type) do {
                    case "EXEC_QRF": {
                        private _reqIdx = _x getOrDefault ["reqIdx", -1];
                        private _modNetId = _x getOrDefault ["moduleNetId", ""];
                        private _modObj = if (_modNetId == "") then { objNull } else { objectFromNetId _modNetId };
Vær forsigtig med at bruge denne kode.
[_reqIdx, _modObj, [0,0,0]] remoteExec ["TAC_fnc_execQRFOrder", 2];
};
case "EXEC_FIRES": {
private _reqIdx = _x getOrDefault ["reqIdx", -1];
private _modNetId = _x getOrDefault ["moduleNetId", ""];
private _rounds = _x getOrDefault ["rounds", 6];
private _modObj = if (_modNetId == "") then { objNull } else { objectFromNetId _modNetId };
[_reqIdx, _modObj, _rounds] remoteExec ["TAC_fnc_execFiresOrder", 2];
};
case "EXEC_SECTOR": {
private _modNetId = _x getOrDefault ["moduleNetId", ""];
private _action = _x getOrDefault ["action", "NONE"];
private _rallyPos = _x getOrDefault ["rallyPos", [0,0,0]];
private _modObj = objectFromNetId _modNetId;
if (!isNull _modObj) then {
[_modObj, _action, _rallyPos] remoteExec ["TAC_fnc_execSectorOrder", 2];
};
};
};
} forEach _commands;
};
sleep 1.5;
};
};
```

## 4. Client-Side Rust Extension (`extension/`)

Compiles to `tac_http_bridge_x64.dll` (placed in `@TacticalOrchestrator/` on the Zeus client PC). Uses a background worker thread so Arma 3 FPS is never impacted by HTTP I/O.

### `extension/Cargo.toml`

```toml
[package]
name = "tac_http_bridge"
version = "0.1.0"
edition = "2021"

[lib]
name = "tac_http_bridge"
crate-type = ["cdylib"]

[dependencies]
arma-rs = "1.10"
ureq = "2.10"
serde = { version = "1.0", features = ["derive"] }
serde_json = "1.0"
once_cell = "1.19"
```

### `extension/src/lib.rs`

```rust
use arma_rs::{arma, Extension};
use once_cell::sync::Lazy;
use serde::Deserialize;
use std::sync::{Arc, Mutex};
use std::thread;

#[derive(Default, Clone)]
struct BridgeState {
    port: u16,
    psk: String,
    latest_arma_json: String,
    queued_commands_json: String,
    dirty: bool,
}

#[derive(Deserialize)]
struct InitConfig {
    port: u16,
    psk: String,
}

static STATE: Lazy<Arc<Mutex<BridgeState>>> = Lazy::new(|| {
    let state = Arc::new(Mutex::new(BridgeState {
        port: 3000,
        psk: String::new(),
        latest_arma_json: "{}".to_string(),
        queued_commands_json: "[]".to_string(),
        dirty: false,
    }));
    let thread_state = Arc::clone(&state);
    thread::spawn(move || loop {
        thread::sleep(std::time::Duration::from_millis(250));
        let (port, psk, payload, should_send) = {
            let mut s = thread_state.lock().unwrap();
            let send = s.dirty;
            s.dirty = false;
            (s.port, s.psk.clone(), s.latest_arma_json.clone(), send)
        };
        if !should_send || port == 0 {
            continue;
        }
        let url = format!("http://127.0.0.1:{}/sync", port);
        if let Ok(resp) = ureq::post(&url)
            .set("Content-Type", "application/json")
            .set("X-TAC-PSK", &psk)
            .send_string(&payload)
        {
            if let Ok(cmd_body) = resp.into_string() {
                if !cmd_body.is_empty() && cmd_body != "[]" {
                    let mut s = thread_state.lock().unwrap();
                    s.queued_commands_json = cmd_body;
                }
            }
        }
    });
    state
});

fn init(config_json: String) -> String {
    match serde_json::from_str::<InitConfig>(&config_json) {
        Ok(cfg) => {
            let mut s = STATE.lock().unwrap();
            s.port = cfg.port;
            s.psk = cfg.psk;
            format!("OK: Port {} configured", cfg.port)
        }
        Err(e) => format!("ERR: {}", e),
    }
}

fn sync(arma_json: String) -> String {
    let mut s = STATE.lock().unwrap();
    s.latest_arma_json = arma_json;
    s.dirty = true;
    let cmds = s.queued_commands_json.clone();
    s.queued_commands_json = "[]".to_string();
    cmds
}

#[arma]
fn init_extension() -> Extension {
    Extension::build()
        .version("0.1.0".to_string())
        .command("INIT", init)
        .command("SYNC", sync)
        .finish()
}
```

### Build Command (Windows x64)

```bash
cd extension
cargo build --release --target x86_64-pc-windows-msvc

Copy target/release/tac_http_bridge.dll -> @TacticalOrchestrator/tac_http_bridge_x64.dll
```

## 5. Zeus Client Web Server & Themeable UI (`web-board/`)

### `web-board/package.json`

```json
{
  "name": "tac-command-board",
  "version": "0.1.0",
  "description": "External Zeus Tactical Command Board for Arma 3",
  "main": "server.js",
  "scripts": {
    "start": "node server.js"
  },
  "dependencies": {
    "express": "^4.19.2"
  }
}
```

### `web-board/server.js`

```javascript
const express = require('express');
const path = require('path');
const app = express();
app.use(express.json({ limit: '2mb' }));
app.use(express.static(path.join(__dirname, 'public')));
const PORT = process.env.TAC_PORT || 3000;
let activePsk = process.env.TAC_PSK || null;
let latestState = { missionTime: 0, qrfTargets: [], fireTargets: [], modules: [] };
let commandQueue = [];

// Local Arma 3 Client DLL Sync Endpoint (127.0.0.1 only)
app.post('/sync', (req, res) => {
  const remoteIp = req.socket.remoteAddress;
  if (remoteIp !== '127.0.0.1' && remoteIp !== '::1' && remoteIp !== '::ffff:127.0.0.1') {
    return res.status(403).json({ error: 'Sync restricted to local Arma client' });
  }
  const incomingPsk = req.header('X-TAC-PSK');
  if (incomingPsk && incomingPsk !== 'CHANGE_ME_1234') {
    activePsk = incomingPsk;
  }
  latestState = req.body;
  const outgoing = [...commandQueue];
  commandQueue = [];
  res.json(outgoing);
});

// PSK Verification Middleware
function verifyPsk(req, res, next) {
  if (!activePsk) return next();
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
  commandQueue.push(req.body);
  res.json({ status: 'QUEUED', pending: commandQueue.length });
});
app.listen(PORT, '0.0.0.0', () => {
  console.log(`[TAC-HQ] Command Board active at http://localhost:${PORT}`);
  console.log(`[TAC-HQ] For Tablet on same Wi-Fi, use http://<Your-PC-LAN-IP>:${PORT}`);
});
```

### `web-board/public/unit-theme.css`

```css
/* Unit-Specific Branding & Color Variables */
:root {
  --bg-primary: #0d1117;
  --bg-panel: #161b22;
  --bg-card: #1f2630;
  --border-color: #30363d;
  --text-main: #e6edf3;
  --text-muted: #8b949e;
  --accent-primary: #2f81f7;
  --accent-qrf: #d29922;
  --accent-fires: #f85149;
  --accent-success: #3fb950;
  --font-ui: 'Segoe UI', system-ui, -apple-system, sans-serif;
  --font-mono: 'Consolas', 'Courier New', monospace;
}

.unit-logo {
  display: inline-block;
  width: 32px;
  height: 32px;
  background-image: url('unit-logo.png');
  background-size: contain;
  background-repeat: no-repeat;
  background-position: center;
}
```

### `web-board/public/index.html`

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>TAC-HQ // Zeus Command Board</title>
  <link rel="stylesheet" href="unit-theme.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { background: var(--bg-primary); color: var(--text-main); font-family: var(--font-ui); padding: 16px; }
    header { display: flex; justify-content: space-between; align-items: center; background: var(--bg-panel); border: 1px solid var(--border-color); border-radius: 8px; padding: 12px 18px; margin-bottom: 16px; }
    .header-left { display: flex; align-items: center; gap: 12px; }
    .badge { font-family: var(--font-mono); font-size: 0.85rem; padding: 4px 10px; border-radius: 4px; background: var(--bg-card); border: 1px solid var(--border-color); }
    .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 16px; }
    .panel { background: var(--bg-panel); border: 1px solid var(--border-color); border-radius: 8px; padding: 16px; display: flex; flex-direction: column; gap: 12px; }
    .panel h2 { font-size: 1rem; text-transform: uppercase; letter-spacing: 0.06em; border-bottom: 1px solid var(--border-color); padding-bottom: 8px; }
    .panel.qrf h2 { color: var(--accent-qrf); }
    .panel.fires h2 { color: var(--accent-fires); }
    .panel.sectors h2 { color: var(--accent-primary); }
    .card { background: var(--bg-card); border: 1px solid var(--border-color); border-radius: 6px; padding: 12px; display: flex; flex-direction: column; gap: 8px; }
    .card-header { display: flex; justify-content: space-between; font-family: var(--font-mono); font-size: 0.9rem; }
    select, input, button { background: var(--bg-primary); color: var(--text-main); border: 1px solid var(--border-color); border-radius: 4px; padding: 8px 10px; font-size: 0.9rem; }
    button { cursor: pointer; font-weight: 600; transition: opacity 0.15s; }
    button:hover { opacity: 0.85; }
    .btn-qrf { background: var(--accent-qrf); color: #000; border: none; }
    .btn-fires { background: var(--accent-fires); color: #fff; border: none; }
    .btn-attack { background: var(--accent-primary); color: #fff; border: none; }
    .btn-fallback { background: #484f58; color: #fff; border: none; }
    .row { display: flex; gap: 8px; }
    .row > * { flex: 1; }
    .empty { color: var(--text-muted); font-style: italic; font-size: 0.9rem; }
    #authBar { display: flex; gap: 8px; align-items: center; }
    #toast { position: fixed; bottom: 16px; right: 16px; background: var(--accent-success); color: #000; padding: 10px 16px; border-radius: 6px; font-weight: 600; display: none; }
  </style>
</head>
<body>
  <header>
    <div class="header-left"><span class="unit-logo"></span><strong>TAC-HQ // COMMAND BOARD</strong><span id="timeBadge" class="badge">T+0s</span></div>
    <div id="authBar"><input id="pskInput" type="password" placeholder="Mission PSK"><button onclick="savePsk()">Connect</button><span id="statusBadge" class="badge">OFFLINE</span></div>
  </header>
  <main class="grid">
    <section class="panel qrf"><h2>1. QRF Requests Queue</h2><div id="qrfList" class="empty">No active QRF requests.</div></section>
    <section class="panel fires"><h2>2. Fire Support Queue</h2><div id="firesList" class="empty">No fire targets spotted.</div></section>
    <section class="panel sectors"><h2>3. Active Doctrine Modules</h2><div id="moduleList" class="empty">Waiting for mission modules...</div></section>
  </main>
  <div id="toast">Command Queued</div>
  <script>
    let psk = localStorage.getItem('tac_psk') || '';
    document.getElementById('pskInput').value = psk;

    function savePsk() {
      psk = document.getElementById('pskInput').value;
      localStorage.setItem('tac_psk', psk);
      pollState();
    }

    function showToast(msg) {
      const t = document.getElementById('toast');
      t.textContent = msg;
      t.style.display = 'block';
      setTimeout(() => t.style.display = 'none', 2500);
    }

    async function sendCommand(payload) {
      const res = await fetch('/api/command', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'X-TAC-PSK': psk },
        body: JSON.stringify(payload)
      });
      if (res.ok) showToast(`Order Queued: ${payload.type}`);
      else showToast('Error: Unauthorized or Disconnected');
    }

    async function pollState() {
      try {
        const res = await fetch('/api/state', { headers: { 'X-TAC-PSK': psk } });
        const badge = document.getElementById('statusBadge');
        if (!res.ok) {
          badge.textContent = 'AUTH REQUIRED';
          badge.style.color = 'var(--accent-fires)';
          return;
        }
        badge.textContent = 'LINKED';
        badge.style.color = 'var(--accent-success)';
        const state = await res.json();
        document.getElementById('timeBadge').textContent = `T+${state.missionTime || 0}s`;
        renderBoard(state);
      } catch (e) {
        document.getElementById('statusBadge').textContent = 'OFFLINE';
      }
    }

    function renderBoard(state) {
      const qrfMods = (state.modules || []).filter(m => m.doctrine === 'QRF');
      const fireMods = (state.modules || []).filter(m => m.doctrine === 'FIRES');
      const qrfEl = document.getElementById('qrfList');
      if (!state.qrfTargets || state.qrfTargets.length === 0) {
        qrfEl.innerHTML = 'No active QRF requests.';
      } else {
        qrfEl.innerHTML = state.qrfTargets.map((req, idx) => `<div class="card">
          <div class="card-header"><strong>GRID ${req.grid}</strong><span>${req.age}s ago (via ${req.reporter})</span></div>
          <div class="row">
            <select id="qrfMod_${idx}"><option value="">Nearest Available QRF</option>
              ${qrfMods.map(m => `<option value="${m.netId}">QRF @ Grid ${m.grid} (${m.aliveGroups} grps)</option>`).join('')}
            </select>
            <button class="btn-qrf" onclick="sendCommand({ type: 'EXEC_QRF', reqIdx: ${idx}, moduleNetId: document.getElementById('qrfMod_${idx}').value })">Commit QRF</button>
          </div>
        </div>`).join('');
      }

      const firesEl = document.getElementById('firesList');
      if (!state.fireTargets || state.fireTargets.length === 0) {
        firesEl.innerHTML = 'No fire targets spotted.';
      } else {
        firesEl.innerHTML = state.fireTargets.map((req, idx) => `<div class="card">
          <div class="card-header"><strong>GRID ${req.grid} (${req.units} units)</strong><span>${req.age}s ago (${req.spotter})</span></div>
          <div class="row">
            <select id="fireMod_${idx}"><option value="">All Available Fires</option>
              ${fireMods.map(m => `<option value="${m.netId}">FIRES @ Grid ${m.grid}</option>`).join('')}
            </select>
            <select id="fireRds_${idx}"><option value="3">3 Rds</option><option value="6" selected>6 Rds</option><option value="12">12 Rds</option></select>
            <button class="btn-fires" onclick="sendCommand({ type: 'EXEC_FIRES', reqIdx: ${idx}, moduleNetId: document.getElementById('fireMod_${idx}').value, rounds: parseInt(document.getElementById('fireRds_${idx}').value, 10) })">Fire Mission</button>
          </div>
        </div>`).join('');
      }

      const modEl = document.getElementById('moduleList');
      if (!state.modules || state.modules.length === 0) {
        modEl.innerHTML = 'No doctrine modules placed.';
      } else {
        modEl.innerHTML = state.modules.map(m => `<div class="card">
          <div class="card-header"><strong>${m.doctrine} @ Grid ${m.grid}</strong><span>${m.aliveGroups}/${m.totalGroups} Groups</span></div>
          ${['MAIN_EFFORT', 'DIVERSION'].includes(m.doctrine) ?
            `<button class="btn-attack" onclick="sendCommand({ type: 'EXEC_SECTOR', moduleNetId: '${m.netId}', action: 'ATTACK', rallyPos: [0,0,0] })">Launch Attack</button>` : ''}
          <button class="btn-fallback" onclick="sendCommand({ type: 'EXEC_SECTOR', moduleNetId: '${m.netId}', action: 'FALLBACK', rallyPos: [0,0,0] })">Fallback</button>
        </div>`).join('');
      }
    }

    setInterval(pollState, 1500);
    pollState();
  </script>
</body>
</html>
```

## 6. Quick Start (Zeus PC)

1. **Install & Run Web Board:**
   ```bash
   cd web-board
   npm install
   npm start
   ```
2. **Place Eden Module:** In Eden Editor, drop HQ Web Bridge Setup (Port, PSK & UI), set your Port (3000) and PSK, and optionally check Disable In-Game Zeus Command Board.
3. **Connect:** Enter Zeus in-game and open `http://localhost:3000` on your second monitor (or `http://<Your-PC-LAN-IP>:3000` on your tablet) and enter the mission PSK.

---

This is the supplied bridge design and source reference. It is not yet integrated into the existing addon layout or validated in Arma, Rust, or Node.js.
