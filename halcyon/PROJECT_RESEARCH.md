# PROJECT_RESEARCH — Halcyon

Phase 1: what tools, skills and sources were found, what was actually used, and why.
Everything marked **Verified** was installed or run in this build environment. Nothing is
claimed that was not executed.

## 1. Environment audit

| Item | Finding |
|---|---|
| Repository | Contains the JoDesx website (`jodesx/`) and a Cloudflare security skill (`skills/`). No Roblox project existed. Halcyon lives in its own folder (`halcyon/`) and touches nothing else. |
| Roblox Studio | **Not available** (Linux cloud container, no Windows/macOS, no Studio). No in-engine play testing was possible. |
| Rust / cargo | Available → used to build Roblox tooling from crates.io. |
| Node, Python | Available (Python used for scripted edits only). |
| GitHub release downloads | **Blocked** by the environment's network policy (API returned 403), so prebuilt binaries could not be fetched. |
| crates.io | Reachable → Rojo, Selene and StyLua were compiled from source. |
| Roblox CDN (`setup.rbxcdn.com`) | **Blocked** → Selene's full Roblox standard library could not be generated (it downloads the API dump). |

## 2. Skills and MCP servers

| Searched for | Result |
|---|---|
| Claude skills store: "roblox", "luau", "game development", "game design" | **No matching skills exist.** Nothing to install. |
| Skills already in this repo | `rtcco-brief`, `frontend-design`, `webapp-testing`, `security-audit` — none Roblox-related. RTCCO was used to frame the work (per CLAUDE.md). |
| Roblox Studio MCP server (Roblox's official `studio-rust-mcp-server`) | Exists publicly, but it needs Roblox Studio running on the owner's computer. **Not usable here.** Recommended for the owner: with it, Claude can inspect and edit the live place in Studio (see docs/RUNBOOK.md §Next steps). |

**Missing skills, and the decision:** I did not write a new "Roblox skill" document. The
reusable knowledge is encoded where it can't drift instead: in tested modules
(SessionStore, ReceiptProcessor, QuestEngine, JobEngine), lint config and the test suite.

## 3. Tools — selected, verified, versions

| Tool | Version | Status | Why |
|---|---|---|---|
| **Rojo** | 7.7.1 | **Verified** (built from crates.io; `rojo build` produces `build/Halcyon.rbxl`) | Industry standard for syncing files ↔ Studio. Lets the game live in Git. |
| **Selene** | 0.31.0 | **Verified** (runs with a minimal Roblox globals file, `roblox_min.yml`) | Luau linter. Caught 2 real bugs during development (wrong argument counts). |
| **StyLua** | 2.6.0 | **Verified installed**, config in `stylua.toml` | Formatter for consistent style. |
| **Luau VM (official Luau, via `mlua` 0.10 "vendored")** | Luau 0.663 (luau0-src 0.12.3) | **Verified** — `tools/luaurun` | Runs the real Luau compiler + VM, so unit tests execute actual game code, not a Lua 5.x approximation. |
| luau-lsp (full Roblox type checking) | — | **Not used.** Building it from source was blocked by this session's permission policy. | Would add strict type checking against the Roblox API. Recommended for the owner's machine (VS Code extension). |
| ProfileStore (loleris) | — | **Not used** (couldn't download). | See §5. |

## 4. Official guidance used (Roblox Creator Hub, community consensus)

- **Monetization types** — Game Passes (one-time), Developer Products (repeatable),
  Subscriptions (monthly, auto-renewing, up to 50 per experience, all ownable at once),
  Premium Payouts (automatic, engagement-based), and paid private servers. Creators must
  present products transparently; paid random items must respect PolicyService
  restrictions. → Halcyon uses **no paid random items at all**.
- **ProcessReceipt** — Return `PurchaseGranted` only once the grant is durably recorded,
  return `NotProcessedYet` on any failure so Roblox retries, never grant the same
  `PurchaseId` twice, and save the grant and its receipt record together. → implemented
  in `ReceiptProcessor` + `SessionStore` and covered by 6 tests.
- **DataStores** — Requests can fail; use `UpdateAsync` (atomic), `pcall` + retry, and a
  session lock to stop duplication between servers. → `SessionStore` (8 tests).
- **AnalyticsService** — `LogEconomyEvent`, `LogOnboardingFunnelStepEvent` and
  `LogCustomEvent` (custom events: max 100 names, 3 custom fields). Old `FireCustomEvent`
  is deprecated. → `Telemetry` wraps all three in `pcall`.
- **Performance** — StreamingEnabled, Atomic model streaming, StreamingMesh LOD for distant
  towers, anchored geometry, no shadows on small parts, client-side cosmetic animation.

Sources:
- [Monetization overview (Creator Hub)](https://create.roblox.com/docs/en-us/production/monetization)
- [Subscriptions (Creator Hub)](https://create.roblox.com/docs/en-us/production/monetization/subscriptions)
- [Implement player data and purchasing systems (Creator Hub)](https://create.roblox.com/docs/en-us/cloud-services/data-stores/player-data-purchasing)
- [AnalyticsService reference](https://create.roblox.com/docs/en-us/reference/engine/classes/AnalyticsService)
- [Analytics event types](https://create.roblox.com/docs/en-us/production/analytics/event-types)
- [ProfileStore DevForum thread](https://devforum.roblox.com/t/profilestore/3190543)
- [ProfileStore developer products guide](https://madstudioroblox.github.io/ProfileStore/devproducts)
- [DevForum: purchase handling pitfall that loses revenue](https://devforum.roblox.com/t/example-code-on-developer-product-purchase-handling-misses-a-key-point-that-can-cause-devs-to-lose-revenue/268980)

## 5. Library decisions

| Need | Decision | Reason |
|---|---|---|
| Player data | **Own `SessionStore`** (session lock, heartbeat, steal-on-timeout, lock-loss detection, retries, receipts in the same write) | ProfileStore (Apache-2.0) is the recommended long-term choice, but it couldn't be downloaded. Our module copies its core guarantees, takes its DataStore as a parameter, and is unit-tested against simulated failures. Swapping to ProfileStore later is a contained change in `DataService`. |
| Networking | Own `NetService` (1 RemoteFunction + 1 RemoteEvent, per-action schema + rate limit) | Small, auditable, no third-party trust needed. |
| UI | Code-built UI with our own component helpers | No asset uploads needed; the whole UI ships in Git. |
| Frameworks (Knit etc.) | Not used | A plain `Init/Start` service pattern is simpler to read for a non-developer owner and has no supply-chain risk. |
| Third-party assets | **None used** | No license questions. All geometry is generated; audio slots are empty until the owner adds licensed sounds. |
