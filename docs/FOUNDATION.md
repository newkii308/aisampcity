# NEWLAB LIVING CITY — Foundation

## Product and gameplay loop

Newlab is a civilian, player-led city simulation: arrive, establish an identity, meet needs, use services, trade with other players, maintain property, and create social stories. Money is a constrained tool, not the win condition. The first release excludes police, EMS, government, gangs, mafia, court, and all repetitive farm jobs.

The initial loop is **identity → plaza orientation → status needs → player services/trade → maintenance costs → social opportunity**. New accounts receive only the specified starter kit and balances; all future currency/item mutations require an auditable ledger entry.

## Project layout

This follows the familiar open.mp layout: `gamemodes/` contains the main script, `modules/` contains Pawn include-style script parts, `scriptfiles/` is reserved for local runtime data, `server.cfg` stores server settings, and `database.sql` is the single MySQL setup file.

```
Gamemode → UI → Account → Character
Character → Inventory, Bank, Phone (future)
```

Each script part keeps its own `Init`, `Load`, `Save`, `Destroy`, and `Update` functions where useful. Dialog handling remains simple Pawn code and the database is accessed directly through the MySQL plugin when it is added.

## Folder layout and naming

```
gamemodes/       main Pawn gamemode
modules/          Pawn script parts (account, character, UI)
scriptfiles/     local runtime files
server.cfg       server configuration
database.sql     database setup
```

Folders, symbols, files and database identifiers use English `snake_case`; public module functions are `PascalCase` (for example, `Account_Init`). Pawn source is UTF-8. Player-visible Thai strings are centralised in `modules/ui/ui_dialog.pwn`.

## UI framework

All player-facing text is Thai. Dialogs are used for login, registration, confirmation, input, lists, pagination, and nested menus. PlayerTextDraw is reserved for persistent mobile-friendly HUD/status UI. Commands remain optional shortcuts; F1/menu entry opens the main menu. Every screen must provide back/close behavior, validation errors, and a confirmation for irreversible action.

## Economy rules

No NPC money printer, duplicated currency, automatic farming, or unbounded rewards. Every cash/bank movement is atomic, validated for overflow and balance, and logged with actor, source, correlation ID, before/after values, and timestamp. Costs are sinks or player-to-player circulation: food, water, fuel, insurance, taxes, bills, rent, parking, registration, and maintenance. Dynamic market pricing responds to completed player trade, not spawned NPC supply.

## Database plan

`database.sql` contains the initial account, login history, character and money-log tables. Password hashes are stored only as hashes; recovery tokens must be hashed and time-limited.

## Development roadmap

1. **Foundation (current):** server bootstrap, Thai auth/character UI, schema and architecture.
2. Account persistence and secure password-hash provider; login history and rate limiting.
3. Character status, starter inventory, bank ledger, phone shell and main menu.
4. Housing, vehicles, player marketplace, bills and maintenance.
5. Analytics, anti-exploit review, load tests, Android UI refinement.

## Project rules

Keep changes small and understandable. Validate every client input server-side. Use prepared MySQL statements. Never trust client money, item, vehicle, or ownership state. Never log passwords or tokens.
