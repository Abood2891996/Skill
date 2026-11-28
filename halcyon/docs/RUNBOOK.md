# RUNBOOK — run, test and publish Halcyon

Written for someone who is not a developer. One step at a time.

## A. One-time setup (on your computer)
1. Install **Roblox Studio** (create.roblox.com).
2. Install **Rokit** (tool manager): see github.com/rojo-rbx/rokit. Then, in the
   `halcyon` folder, run `rokit install` — this installs Rojo, Selene and StyLua at the
   versions in `rokit.toml`.
3. In Roblox Studio, install the **Rojo plugin** (Plugins → Manage Plugins → search "Rojo").

## B. Open the game in Studio
1. In a terminal inside `halcyon/`, run: `rojo serve`
2. In Studio: create a new **Baseplate**, then delete the Baseplate part **and its SpawnLocation** (the game builds
   its own world and terrain). Note: the city builder **clears Terrain** on start.
3. Click the Rojo plugin → **Connect**. The code appears in ServerScriptService,
   ReplicatedStorage and StarterPlayerScripts.
4. Press **Play**. The city takes a few seconds to generate. The Output window prints
   `[World] Halcyon Bay built: N parts` and `[Halcyon] server ready`.

Alternative without a live sync: `rojo build -o Halcyon.rbxl` and open the file.

## C. Saving data in Studio
Home → Game Settings → Security → turn on **Enable Studio Access to API Services**.
Without it the game runs on in-memory data and warns: "Using IN-MEMORY data".

## D. First run checklist (things only Studio can verify)
- [ ] No red errors in Output after Play.
- [ ] You spawn at the Ferry Terminal; Marlo stands nearby (Talk prompt).
- [ ] The Phone opens (P key / ☰ button / gamepad Y).
- [ ] Start the Courier shift: a van appears and a marker shows the route.
- [ ] Driving: W/S/A/D move the car the right way. **If W drives backwards**, set
      `WheelDirection = -1` in `src/shared/Config/Vehicles.luau`. **If steering is
      mirrored**, change `-steer` to `steer` in `src/client/Controllers/Vehicle.luau`.
- [ ] Boats launch at Lumen Marina and float.
- [ ] Buy the Pebble Hatch at $3,500 (earn it from jobs first).
- [ ] Enter your Ferry Loft through its door; leave through the exit door.
- [ ] At night, street lights and windows light up.
- [ ] Device emulator (Test → Device): iPhone SE and a tablet. Check the HUD, Phone and dialogue fit.
- [ ] Team Test with 2 players: co-op firefighter crew bonus, Open House visit and like.
- [ ] Races: drive the scoot to Grid Sprint's start (Phone > Jobs > Races > GPS), join,
      and check the coral checkpoint rings line up with the roads.
- [ ] Crews and trading with a second player (both level 5+/10+ via play or Studio command bar).
- [ ] Photo mode (K) hides the interface; the minimap follows you.

To test level-locked features quickly in Studio, open the command bar while playing
(server) and run, for example:
`require(game.ServerScriptService.Server.Services.EconomyService).addXp(game.Players:GetPlayers()[1], 50000)`

## E. Set up monetization (Creator Dashboard)
1. Publish the place (File → Publish to Roblox).
2. Creator Dashboard → your experience → **Monetization**:
   - **Passes:** create VIP (399), Signature Garage (549), Penthouse Key (799),
     Seaside Villa (699), Party Host (249), Custom Plates (99).
   - **Developer Products:** Pocket Money (49), Payday (199), Windfall (699),
     Sky Show (99), Billboard Shout-out (39).
   - **Subscriptions** (optional): Halcyon Insider.
3. Copy each id into `src/shared/Config/Products.luau` (`id = 0` → the real number;
   subscription ids are strings). Items with id 0 show "Coming soon" and can't be bought.
4. Keep the prices in the config the same as on the dashboard: the Store shows the config price.
5. Optional: Game Settings → Permissions → **Private servers** (paid) for friend groups.

## F. Audio
Roblox audio must be your own upload or licensed for your experience (Creator Store →
Audio, check the license). Paste asset ids (`rbxassetid://123...`) into
`src/shared/Config/Sounds.luau`. Empty slots stay silent; nothing breaks.

## G. Before every publish
From `halcyon/`: `bash tests/check.sh` (lint, compile, 161 tests, Rojo build). It must end
with `ALL CHECKS PASSED`.

## H. Recommended next tools (on your computer)
- **luau-lsp** (VS Code extension "Luau Language Server") for full Roblox type checking.
- **Roblox Studio MCP server** (official, by Roblox) lets Claude see and edit the open
  place in Studio, so it can run the checklist above with you.
