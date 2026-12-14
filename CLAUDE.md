# CLAUDE.md — "Pumped" (working title)

> Read this file at the start of every session. Update the **Status**, **Decisions** and **TODO** sections at the end of every session.

## How we work
- The owner is not a coder, works 1–2 h/day, and values quality over speed. Claude writes all code and gives step-by-step Studio instructions for anything manual.
- Session start: read this file → say where we are → propose today's 1–2 h goal.
- Build in small, testable steps. After each step give a short test checklist.
- Bugs: find the root cause before fixing.
- Session end: commit + push, update this file (done / next / decisions), one-line summary.
- Git branch for Claude cloud sessions: `claude/modest-ritchie-ahcxdl`.

## Project layout (Rojo)
| Folder | Syncs to | Purpose |
|---|---|---|
| `src/server/` | `ServerScriptService.Server` | Server scripts. `Main.server.luau` boots `Services/*` |
| `src/client/` | `StarterPlayer.StarterPlayerScripts.Client` | Client scripts. `Main.client.luau` boots `Controllers/*` |
| `src/shared/` | `ReplicatedStorage.Shared` | Modules used by both (config, types, pure maths like the bonding curve) |

- `default.project.json` = Rojo mapping. `HttpService.HttpEnabled = true` is set there (needed for M3).
- Tooling pinned in `rokit.toml`: Rojo 7.4.4, Selene (lint), StyLua (format).
- Every Luau file starts with `--!strict`. One responsibility per module; no giant scripts.
- Code is the source of truth. The place file (`.rbxl`) is not committed; models/maps built in Studio are exported to `.rbxm` under `assets/` when needed.

## Game design

### Core idea
Start broke in a small house with a phone. Trade fictional meme coins on the in-game "Pumped" app, get rich, upgrade your life and your trading setup. Tycoon progression + trading.

### 1. Home + progression (tycoon layer)
- Start: small base house + phone. Phone opens the Pumped app (1 open trade at a time, small chart).
- Upgrades (in-game cash):
  - Computer / multi-monitor setups → more simultaneous trades, better charts and tools.
  - Better Wi-Fi → faster trade execution + see new coin launches a few seconds before slower players.
  - Bigger crib → room for setups, flexing; other players can visit your trading room.
- Late game: "whale" status, own coin launch studio, rebirth/prestige with multipliers.
- Leaderboards: richest trader, best coin creator.

### 2. The Pumped app (UI on phone and computer)
- Live coin list, charts, buy/sell, portfolio, P&L.
- Social feed (our own "X"): players post about coins live; posts show across servers.
- **ALL player text goes through TextService filtering; chat features respect age/chat settings (`TextChatService`/`CanUserChatAsync`-style checks). Non-negotiable.**

### 3. Coin types
**a) Real-data coins** — prices track real-world popularity.
- Roblox game coins: price follows live player count. New trending games auto-list and pump.
- Movie coins: price follows trending/popularity data (e.g. TMDB).
- Roblox servers can't call roblox.com APIs, so a small external backend (Cloudflare Worker or tiny Node server) polls data every 1–2 min, computes prices and serves them. Game reads via HttpService with caching + rate limits.
- Pricing formula: exciting but smoothed (no single spike wrecks portfolios).
- Tickers/names as text only — never logos or art.

**b) Player-launched coins** (bonding-curve launchpad style)
- Pay in-game cash to launch (name, ticker, icon colour). Names filtered by TextService.
- Bonding curve price: buys push up, sells push down.
- Hype tools: "Shill" (pings all servers), paid boosts to top of board, Trending tab, "Graduated" at a market cap, dead coins auto-delist.
- Creators earn a small cut of trades.
- Anti-abuse: creator holdings capped/locked after launch (limit rug pulls), alt protection (trade limits, minimum account age).

### 4. Monetisation + Roblox rules (from day one)
- Everything fictional. No real crypto, no tokens, no cash-out, no tie-ins to real coins.
- No real or simulated gambling with Robux or anything of value:
  - Robux NEVER buys a coin or any random payout.
  - Robux buys: game passes (2x cash, VIP, extra trade slots), developer products (cash packs, launch slots, hype boosts, Wi-Fi/house upgrades), cosmetics.
  - Prices move only from real data and player demand — never random rolls. No "bet"/"spin"/casino wording anywhere.
- Copy mechanics of popular games, never names, art or branding.

### 5. Tech standards
- Server-authoritative: client never decides cash, prices or trades. Validate every RemoteEvent (types, ranges, rate limits); assume exploiters.
- Player data: ProfileStore (session-locked DataStore wrapper).
- Cross-server live data (prices, feed, launches): MemoryStore (+ MessagingService for pings).
- Clean modules, comments on anything non-obvious.

### 6. Milestones
- **M1**: project setup + data saving + house spawn + phone opening the Pumped app UI
- **M2**: buy/sell with in-game cash on test coins, portfolio, chart
- **M3**: real-data backend live (Roblox game coins first, then movies)
- **M4**: social feed with filtering
- **M5**: upgrades (computer, Wi-Fi, crib) + leaderboards
- **M6**: player-launched coins + hype tools + anti-abuse
- **M7**: monetisation (passes, products) + tutorial + polish
- Proof of concept = M1–M5 playable and fun.

## Decisions log
| Date | Decision | Why |
|---|---|---|
| 2026-12-14 | Rojo 7 + Rokit toolchain; folders `Server`/`Client`/`Shared` | Standard, simple, one tool manager for Rojo/Selene/StyLua |
| 2026-12-14 | `.luau` file extension, `--!strict` everywhere | Catch type bugs early; owner isn't a coder so the type checker is our safety net |
| 2026-12-14 | Place file not in git; code is source of truth | Avoid binary merge conflicts |
| 2026-12-14 | Claude works in a cloud container; Studio + `rojo serve` run on owner's PC. Owner pulls from GitHub to sync | Cloud session can't reach Studio directly |

## Open questions / risks
- **Studio MCP**: the official Roblox Studio MCP server runs locally next to Studio. It only works if Claude Code runs on the owner's PC (desktop app / CLI), not from a cloud session. Decide whether to switch to local Claude Code later.
- **Real-data coins rely on an external backend** — needs hosting (Cloudflare Worker free tier is the likely pick) and a data source for Roblox player counts; check ToS of whatever source we use before M3.
- **"Pump" theme and Roblox policy**: keep everything clearly fictional, no real-coin names, no "invest"/"gamble" framing. Re-check Roblox community standards before publishing.

## Status
- **Done**: Step 1 scaffolding — git, Rojo project, rokit toolchain, folder structure, boot scripts, this file.
- **In progress**: owner installing Studio / Rokit / Rojo plugin and confirming live sync.
- **Next**: M1 — ProfileStore data saving (cash), house spawn, phone tool, Pumped app UI shell.

## TODO
- [ ] Owner: confirm Studio + Rokit + Rojo plugin installed and `rojo serve` syncs (output shows "Rojo sync works")
- [ ] Owner: enable Studio API access to DataStores (Game Settings → Security) once the place is published
- [ ] M1: add ProfileStore (via Wally or vendored), PlayerData service, leaderstats cash
- [ ] M1: house plot assignment + spawn
- [ ] M1: phone Tool + Pumped app UI shell (opens/closes)
- [ ] M1: remotes module with server-side validation helpers
