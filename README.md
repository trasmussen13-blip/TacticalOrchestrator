# Tactical Orchestrator

Tactical Orchestrator is an Arma 3 addon for server-authoritative tactical AI doctrines controlled by Zeus. Its Eden modules assign behavior to synchronized AI groups; the Zeus Command Board can release QRFs, authorize artillery, launch a Main Effort, or order a fallback.

## Requirements

- Arma 3
- CBA_A3
- Zeus Enhanced (ZEN)

The optional external Web Command Board also needs a Windows x64 Arma extension DLL and Node.js.

## Install

Install or build `@TacticalOrchestrator`, then enable it with CBA_A3 and Zeus Enhanced on the server and every client. Restart Arma after replacing the addon PBO.

## Quick start

1. In Eden, place the doctrine modules you need and synchronize each module with the AI groups it controls.
2. Place zone-based doctrine modules at the center of their operating area. They create a circular zone automatically; set **Zone Radius (m)** in the module attributes. A synchronized trigger overrides the generated zone.
3. For point- or target-oriented doctrines, stage groups where they should begin and use the Zeus Command Board to assign targets where applicable.
4. Start the mission and open the Zeus Command Board with **Ctrl+Shift+C** while in Zeus.

Modules run their shared AI orders on the server. Existing group waypoints are preserved; doctrine movement waits until an existing route is clear before it adds its own waypoint.

## Doctrine modules

### Security

Synchronize the groups to secure. The module creates a zone centered on its placement (400 m radius by default) or uses a synchronized trigger. Groups outside the zone are directed back inside and held there. Use it for perimeter security, not an assault.

### Garrison

Synchronize infantry groups and place the module at the center of the area to occupy. Living group members are sent to available building positions within the zone. Include usable buildings inside the zone; groups with no suitable positions cannot garrison a building.

### Guard

Synchronize a group staged at the guard post. It patrols near its starting position, reacts to nearby contact, and reports contacts for QRF and fire-support requests. Use it to protect a specific position or approach.

### Recon

Synchronize the reconnaissance group and place the module at the survey-area center. It sweeps through the zone, reports observed contacts to the fire-support queue, observes contact, and withdraws after engagement. Adjust the zone radius to bound its operating area.

### Screen

Synchronize the screening group and place the module at the center of the screen. The group moves laterally to cover the area, reports contacts, and uses smoke to withdraw when threatened. The generated or synchronized zone bounds its patrol.

### Diversion

Synchronize a force near the area where it should draw enemy attention. It engages detected enemy groups from standoff range with suppressive fire rather than closing for an assault. Keep the force positioned and equipped for the intended diversion.

### Main Effort

Synchronize the assault force. In the Zeus Command Board, choose **MAIN_EFFORT** and enter a target grid. The force attacks the target area; after contact is cleared, surviving groups spread around the objective and transition to security.

### Fires

Synchronize artillery vehicles and their crews. The group holds fire until Zeus authorizes a fire-support target. Select the target and round count in the Zeus Command Board. The group needs an artillery vehicle with a gunner capable of firing at the assigned position.

### QRF

Synchronize reserve groups and stage them before the operation. When a doctrine reports a contact, select the QRF request and a QRF module in the Zeus Command Board. The group advances through the reported contact point and continues 150 m beyond it while engaging.

### Fallback

Synchronize the groups that should withdraw and place the module to establish the sector reference point. Fallback begins automatically when an enemy group is within 150 m or the group has lost at least half its initial strength. Zeus can also select **FALLBACK** in the Command Board. The group withdraws in four legs, each 250 m, away from the module point.

### Defense in Depth

Synchronize multiple groups and place the module at the center of the defensive area. Set **Number of Hold Lines** to 2-5 and orient the module toward the intended retreat direction, or use the manual bearing attributes. Groups distribute across the lines and withdraw to the next line when enemies are within 130 m, losses reach 50%, or Zeus orders fallback.

### HQ Web Bridge Setup

This Eden-only setup module configures the optional browser-based command board. Set the port and a strong pre-shared key (PSK); optionally disable the in-game Command Board. The server sends the bridge settings only to assigned Zeus clients. See [WEB_BRIDGE.md](./WEB_BRIDGE.md) for setup, build, and security details.

## Zeus Command Board

Press **Ctrl+Shift+C** in Zeus. The in-game board can:

- Send a selected QRF group to a reported contact.
- Authorize artillery against a reported fire-support target and choose the number of rounds.
- Launch a Main Effort at a grid.
- Order all registered Fallback and Defense in Depth groups to fall back.

## Optional external Web Command Board

The external board runs on the Zeus PC, not on the dedicated game server. The packaged files are under `@TacticalOrchestrator\web-board`. Start the local Node.js server there with `npm start`; install dependencies first with `npm install` if needed. Open `http://localhost:3000` in a browser and enter the mission PSK.

The server listens on all network interfaces to permit a tablet on the same LAN. Use a unique PSK, restrict access with the Windows firewall, and do not expose the HTTP port to the public Internet. The external board and extension are optional; the in-game Command Board does not require them.

To build the Windows x64 DLL from source:

```powershell
Set-Location extension
cargo build --release --target x86_64-pc-windows-msvc
Copy-Item target\x86_64-pc-windows-msvc\release\tac_http_bridge.dll ..\@TacticalOrchestrator\tac_http_bridge_x64.dll
```

## Project layout

- `mod\addons\tac_orchestrator\` - addon config, Eden modules, and SQF functions
- `extension\` - Rust source for the optional Windows x64 Arma extension
- `@TacticalOrchestrator\` - packaged addon PBO, extension DLL, and Web Board files
- `WEB_BRIDGE.md` - technical reference for the optional external bridge
- `STEAM_WORKSHOP.md` - Workshop-ready feature and usage description
