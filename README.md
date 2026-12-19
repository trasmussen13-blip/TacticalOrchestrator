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

## Module & Doctrine List

- **Security** — Leashes groups to a defensive zone and maintains an alert-ready perimeter.
- **Garrison** — Occupies enterable buildings and fortifies positions within the assigned zone.
- **Guard** — Patrols a local area and transitions to hold defense when contacted.
- **Recon** — Conducts sweeping reconnaissance, observes contacts, and pulls back after engagement.
- **Screen** — Maintains a lateral screen and performs fighting withdrawals when threatened.
- **Diversion** — Fixes enemy forces at a safe standoff without entering close-quarters combat.
- **Main Effort** — Holds in staging until Zeus releases an assault, then secures and establishes a perimeter.
- **Fires** — Maintains strict hold-fire behavior and executes Zeus-authorized artillery missions.
- **QRF** — Holds at staging and conducts an assault-through when Zeus releases a QRF request.
- **Fallback** — Logs contacts and performs staggered, echeloned withdrawals with overwatch.
- **Defense in Depth** — Deploys groups across two to five hold lines and triggers elastic fallback movements.
- **Web Bridge** — Provides a Zeus-client HTTP bridge and external tablet-friendly command board.
