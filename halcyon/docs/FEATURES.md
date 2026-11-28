# FEATURES — v0.3 "Open Doors"

## New in v0.3 (from the owner's first play test)
| Feedback | What changed |
|---|---|
| "You can't go into the buildings" | Every landmark (terminal, offices, newsroom, City Hall, café, hospital, fire station, garage, arcade, dealership, courier hub...) plus **150+ city shops and tower lobbies** have real doorways, lit interiors and furniture. Story characters stand **inside** their buildings. Shops and the café sell XP treats |
| "Nothing is clear / no clear landmarks" | Floating **icon + name labels** over 40+ places (visible from far away), gold-lit doorways, real buildings behind every home door, and the whole mainland built up (the old version left most blocks as empty grass) |
| "No simple free cars" | **8 FREE CAR stands** (one right at the ferry where you spawn) with a parked show car, plus a **🚗 CAR button** (C key) that brings your car anywhere |
| "No guide for what to do" | **NEXT banner** (always your next step + distance), a **3D gold arrow**, a **welcome screen** with controls for your device, **! and ? markers** over people, and a **Guide tab** with "What should I do now?" based on your progress |
| "Map too simple" | A new **full-screen map** (M): real roads, coastline, beaches, districts, 40+ icons in 6 categories with a legend and filters, zoom and pan, your direction arrow, a route line to the target, live events, free cars and Cup standings. Plus a minimap with roads, icons and an edge arrow |



**Built** = code exists, passes lint and compile, and is exercised by the automated
simulation (`tests/specs/Integration.spec` + `Features.spec`). Nothing here has been run
inside Roblox Studio yet, so everything is still **Studio-pending** (see TEST_RESULTS.md).

## Built
| Area | What's in |
|---|---|
| Architecture | 23 server services + telemetry, 12 client controllers, pure domain layer (12 engines), Rojo project |
| Data | Session-locked saves, heartbeat, lock-theft detection, BindToClose, template migration, DataStore-safe shapes (enforced by tests) |
| Security | 41 schema-validated actions, per-action + global rate limits, strike kicks, server-detected positions, teleport/speed checks for jobs and races, Wallet caps, text filtering, every action fuzzed |
| Economy | Cash, XP, levels 1–100, reputation, class tiers, earned vs bought cash, district prosperity, resale, UTC day rollover |
| World | 8 districts + Undercity + Deep Archive + Spire roof, terrain, roads with hill road, 25+ landmarks, day/night, 7 events, storms, blackout, seasonal decorations |
| Story | **6 chapters / 19 main missions**, 3 branching choices, story-ending world changes, 7 cutscenes, intro cinematic |
| Missions | Quest Engine (14 objective types), 7 side, 11 daily, 6 weekly, **12 seasonal** (4 seasons × 3) |
| NPCs | 7 story characters (incl. the Archivist), 18 townsfolk with varied body proportions that follow players |
| Jobs | 6 jobs, 4 step mechanics, levels, co-op crews, **taxi rider stories (8 riders, tips)**, **mentoring** (veteran + newcomer), crew bonus |
| Races | **4 tracks** (3 street, 1 boat), lobby + countdown, server-validated checkpoints, placings, personal bests, gold medals, race title, news records |
| Vehicles | 11 owned + 5 job vehicles, constraint physics, boats, garage capacity, paints (incl. 12 Insider + 4 seasonal), plates, signature trails, **radio** |
| Homes | 11 homes, private interiors, 6 themes, Open Houses, likes, showroom, party lights/fireworks |
| Social | **Crews** (create/invite/join/promote/kick/leave, cross-server, [TAG], crew rep, +5% job bonus), **safe vehicle trading**, **Gala invitations**, nameplates, titles, trails, leaderboards, news |
| Competition | **Weekly District Cup** across all servers with resident rewards |
| Monetization | 6 passes, 5 products, 1 subscription; **Velvet Lounge (real room)**; **Insider monthly paint**; idempotent receipts; daily cash cap |
| UI | HUD, **minimap**, **city map tab**, Phone (7 tabs), dialogue, rider talk, race HUD, trade window, **photo mode**, responsive scaling, touch & gamepad |
| Analytics | Onboarding funnel, economy events, custom events (quests, passes, products, trades) |

## Placeholders (honest)
| What | Why | How to finish |
|---|---|---|
| All audio (engines, horns, UI, ambience, radio) | No licensed asset ids could be verified here | Fill `Config/Sounds.luau` (RUNBOOK §F). Radio shows "not configured" until then |
| Product/pass/subscription ids = 0/"" | Created on the owner's Creator Dashboard | RUNBOOK §E |
| Vehicle handling | Physics can only be tuned in the engine | RUNBOOK §D |
| Pedestrian clothing | Accessory asset ids not verifiable here (body proportions vary) | Add HumanoidDescription accessories |

## Deliberately not built
| What | Why |
|---|---|
| Seasonal Battle Pass | The roadmap said "only if retention data says players want it". It needs live data first |
| Cash in trades | It would let bought cash move between players and invite scams |
| Free camera in photo mode | It needs on-device input tuning; photo mode uses the normal camera with zoom |
| ProfileStore swap / strict type checking | They couldn't be downloaded or built in this environment (see PROJECT_RESEARCH.md) |
