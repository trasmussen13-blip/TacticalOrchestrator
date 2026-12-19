# Tactical Orchestrator

Server-authoritative Arma 3 tactical AI orchestration mod for Zeus-managed operations.

## Dependencies

- CBA_A3
- Zeus Enhanced (`zen`)

## Installation

Place `@TacticalOrchestrator` in the Arma 3 server mod directory and load `@TacticalOrchestrator`, `@CBA_A3`, and `@zen`.

## Structure

- `mod/addons/tac_orchestrator/` - Arma 3 addon, Eden modules, doctrine functions, and Web Bridge client
- Defense in Depth doctrine deploys synced groups across 2-5 hold lines with elastic fallback
- `extension/` - Windows x64 Rust HTTP bridge DLL
- `web-board/` - local Node.js state server and tablet UI
- `WEB_BRIDGE.md` - original integration specification and setup reference

## Web Command Board

The Web Bridge runs on the Zeus client PC. Set the Eden **HQ Web Bridge Setup** module's port and PSK, build or copy the extension DLL, then run:

```bash
cd web-board
npm install
npm start
```

Open `http://localhost:3000` in the Zeus client's browser and enter the mission PSK.
