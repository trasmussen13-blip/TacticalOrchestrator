# Tactical Orchestrator

## Short Description

Eleven tactical AI doctrines for Arma 3 Zeus, covering patrols, defenses, reconnaissance, QRF, artillery, and assaults—all managed through an in-game Command Board.

Server-authoritative tactical AI doctrine modules for Arma 3 Zeus.

Tactical Orchestrator gives Zeus a set of focused AI doctrines for securing ground, conducting reconnaissance, managing reserves, and coordinating assaults and artillery. Place the Eden modules, synchronize the AI groups they control, and issue target or fallback orders from the Zeus Command Board.

## Features

- Eleven AI doctrines for security, garrison, patrol, reconnaissance, screening, diversion, assault, artillery, QRF, fallback, and layered defense.
- Automatically generated circular zones for Security, Garrison, Recon, Screen, and Defense in Depth. Adjust the radius in module attributes or synchronize a trigger to use a custom shape.
- Automatic Fallback when enemy groups close within 150 m or the assigned group loses half its initial strength, with an additional manual Zeus order.
- A Zeus Command Board for QRF dispatch, fire missions, Main Effort target grids, and fallback orders.
- Optional external browser-based command board for a Zeus PC and tablet on the same LAN.

## Requirements

- Arma 3
- CBA_A3
- Zeus Enhanced (ZEN)

Enable the addon and its dependencies on the server and all clients.

## Getting started

1. In Eden, place a doctrine module and synchronize it with the AI groups it should control.
2. For zone doctrines, place the module at the center of the operating area and set **Zone Radius (m)**. A synchronized trigger takes precedence over the generated circle.
3. For target-driven doctrines, stage the groups first; use the Zeus Command Board to assign target contacts or grids during the mission.
4. In Zeus, press **Ctrl+Shift+C** to open the in-game Command Board.

## Doctrines

- **Security** - Returns assigned groups to their zone and holds the area.
- **Garrison** - Assigns infantry to building positions inside its zone.
- **Guard** - Patrols near its starting position, reacts to contact, and reports it.
- **Recon** - Sweeps a bounded area, reports observed targets, and withdraws after engagement.
- **Screen** - Patrols laterally, reports contact, and withdraws under threat using smoke.
- **Diversion** - Uses standoff suppressive fire to draw enemy attention instead of closing for an assault.
- **Main Effort** - Attacks a Zeus-selected grid, then spreads surviving groups into security positions.
- **Fires** - Holds artillery fire until Zeus selects a target and round count.
- **QRF** - Sends a selected reserve group through a reported contact point and 150 m beyond it.
- **Fallback** - Withdraws in four 250 m legs after close contact or 50% losses; Zeus can also order it.
- **Defense in Depth** - Distributes groups across 2-5 hold lines and withdraws to the next line when threatened or ordered.

## Optional Web Command Board

The external board is optional and runs on the Zeus PC; the in-game board works without it. It requires the Windows x64 Arma extension DLL and the packaged Node.js server. Configure the Eden **HQ Web Bridge Setup** module with a unique PSK and port, then see the repository README and `WEB_BRIDGE.md` for setup instructions.

For security, keep the board on a trusted LAN, use a unique PSK, and do not expose its HTTP port to the public Internet.

## Notes

Existing group waypoints are preserved. Doctrine-created movement waits until an existing route is clear rather than replacing it.
