# NEWLAB LIVING CITY

Civilian-first living-city simulation for open.mp. The current playable vertical slice contains the Thai-language welcome, registration/login, and one-time character-creation flow; it intentionally does not include factions or grind jobs.

## Run locally

1. Run `tools\\setup-openmp.ps1` once to download the official Windows open.mp server package.
2. Run `tools\\build.ps1` to compile `gamemodes/newlab_living_city.pwn`.
3. Run `tools\\run-server.ps1` to start the local server.

Default endpoint: `127.0.0.1:7777`. Server settings are in `server.cfg`; the bootstrap connects to local XAMPP MariaDB database `newlab_city`. Account persistence is the next account-module change; session data is currently kept in memory.

## Documentation

Gameplay, economy and UI rules: [docs/FOUNDATION.md](docs/FOUNDATION.md).

Player and administrator guide: [คู่มือ.md](คู่มือ.md) or [คู่มือ.html](คู่มือ.html).
