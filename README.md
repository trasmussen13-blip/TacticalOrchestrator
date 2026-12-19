# Tactical Orchestrator

Server-authoritative Arma 3 tactical AI orchestration mod for Zeus-managed operations.

## Dependencies

- CBA_A3
- Zeus Enhanced (`zen`)

## Installation

Place `@TacticalOrchestrator` in the Arma 3 server mod directory and load `@TacticalOrchestrator`, `@CBA_A3`, and `@zen`.

## Structure

- `addons/tac_orchestrator/config.cpp` - module and function registration
- `addons/tac_orchestrator/functions/core` - module initialization, micro-AI, alerts, and intel queues
- `addons/tac_orchestrator/functions/doctrines` - doctrine state machines
- `addons/tac_orchestrator/functions/zeus` - Zeus command board and server-authoritative orders
