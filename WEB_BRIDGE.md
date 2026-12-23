# Web Bridge Technical Reference

The player-facing installation and doctrine guide is in [README.md](./README.md). This page covers the optional external Web Command Board and its integration.

## Architecture

- The game server owns doctrine state and orders.
- The Eden-only **HQ Web Bridge Setup** module configures the port and pre-shared key (PSK).
- The server sends those settings only to player clients currently assigned a curator.
- On the Zeus PC, the Arma client extension sends mission state to the local Node.js server and receives queued commands.
- The Node.js server serves the browser UI and accepts authenticated commands from a browser or tablet.
- The in-game Zeus Command Board remains available without the external board unless **Disable In-Game Zeus Command Board** is enabled.

The external board is optional and is not required on a dedicated server. It runs on the Zeus client PC.

## Requirements

- Windows x64 for the Arma extension DLL.
- Node.js for the companion server.
- Rust and the MSVC x64 target only if building the DLL from source.

## Eden setup

Place **HQ Web Bridge Setup (Port, PSK & UI)** in the Eden mission and configure:

- **Enable External Web Command Board** - leave enabled to use the browser board.
- **Disable In-Game Zeus Command Board** - enable only if you prefer the external UI.
- **HTTP Port** - defaults to `3000`; use the same port when starting the board.
- **Pre-Shared Key (PSK)** - replace `CHANGE_ME_1234` with a unique, hard-to-guess value.

The module is an Eden setup module, not a Zeus runtime module. The port and PSK are delivered to assigned Zeus clients; do not put a real PSK in public mission notes or screenshots.

## Build and install the DLL

From the repository root, build the Windows x64 extension:

```powershell
Set-Location extension
cargo build --release --target x86_64-pc-windows-msvc
Copy-Item target\x86_64-pc-windows-msvc\release\tac_http_bridge.dll ..\@TacticalOrchestrator\tac_http_bridge_x64.dll
```

The DLL must be in the root of `@TacticalOrchestrator` on the Zeus PC. The in-game extension name is `tac_http_bridge`.

## Start the browser board

The packaged server and UI are under `@TacticalOrchestrator\web-board`. Start a PowerShell terminal in that folder:

```powershell
npm install
npm start
```

Open `http://localhost:3000` (or the configured port) on the Zeus PC and enter the mission PSK. A tablet on the same LAN can use `http://<Zeus-PC-LAN-IP>:3000`.

The server binds to all network interfaces so a LAN tablet can reach it. Its Arma synchronization endpoint accepts loopback connections only, while browser API requests require the PSK. Restrict the port with Windows Firewall to trusted LAN devices; do not port-forward it or expose it to the public Internet. Use a unique PSK and avoid passing it in URLs.

## What the external board displays

- QRF requests reported by doctrine groups, with an option to select a QRF module.
- Fire-support targets reported by doctrine groups, with a round-count selector.
- Active doctrine modules and assigned group counts.
- A fallback control for registered Fallback and Defense in Depth groups.

Use the in-game Command Board to assign a Main Effort target grid.

The external board can only issue an order when the relevant doctrine module and synchronized groups are present in the mission.

## Troubleshooting

- **Board is offline:** confirm the Node.js server is running, the port matches the Eden module, and the x64 DLL is installed in the mod root on the Zeus PC.
- **Authentication fails:** confirm the browser PSK matches the Eden module PSK; avoid the default key for live use.
- **No module or target entries:** ensure the doctrine module is initialized, synchronized with groups, and the reporting groups have observed contacts.
- **In-game board is missing:** check the Eden module's **Disable In-Game Zeus Command Board** setting and open Zeus with the **Ctrl+Shift+C** keybind.

The browser UI, DLL, and local server are separate components from the addon PBO. Updating the PBO alone does not install or configure them.
