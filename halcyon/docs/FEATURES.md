# FEATURES — what is built, what is not

Legend: **Built** = code exists and passed every automated check here. "Studio-pending" means
it has not been run inside Roblox yet. In this build, **everything** is Studio-pending.

## Built
| Area | Built |
|---|---|
| Architecture | 18 server services, 7 client controllers, pure domain layer, Rojo project |
| Data | Session-locked saves, autosave heartbeat, lock theft detection, BindToClose, template migration, Studio memory fallback |
| Security | Schema-validated remotes, per-action + global rate limits, strike kicks, server-detected job arrivals, teleport speed check, Wallet caps, text filtering |
| Economy | Cash/XP/levels (1–100)/reputation, class tiers by net worth, earned-vs-bought tracking, district prosperity, resale |
| World | 8 districts + 2 secret areas generated from a seed, terrain sea/beach/plateau/islands, road grid with hill road, 25+ landmarks, day/night with lights, 7 world events, storm weather, blackout |
| Story | 5 chapters / 15 main missions, 2 branching choices, 2 endings with personal world change, 4 cutscenes, intro cinematic |
| Missions | Data-driven Quest Engine (13 objective types), 6 side, 10 daily, 5 weekly with deterministic rotation |
| NPCs | 6 story characters with dialogue + reputation lines, 18 ambient townsfolk that follow player density |
| Jobs | 6 jobs with 4 step mechanics, levels 1–10, perks text, co-op crews with shared pay, job vehicles |
| Vehicles | 11 owned + 5 job vehicles, constraint physics cars/bikes, buoyant boats, garage capacity, paints, custom plates, Signature trails/underglow, speedometer, owner-only driving |
| Homes | 11 homes (2 Signature), private instanced interiors, 6 themes, features by tier, Open House tours/likes/caps, showroom, party lights/fireworks |
| Social | Nameplates (title/class/rep), titles, trails, nameplate styles, earned leaderboard, celebratory news, labelled paid shout-outs |
| Monetization | 6 passes, 5 products, 1 subscription; server-side prompts; idempotent receipts; daily cash cap; two-step purchase UI |
| Retention | Ledger Stamps (never reset), 30 shards + journal + milestones, events with join credit |
| UI | HUD (status, tracker, job panel, toasts, banners, waypoint beacon + light pillar), Phone (6 tabs), Dialogue, responsive scaling, touch & gamepad bindings |
| Analytics | Onboarding funnel, economy events, custom events |

## Placeholders (stated honestly)
| What | Why | How to finish |
|---|---|---|
| All audio | No licensed asset ids could be verified here | Fill `Config/Sounds.luau` (RUNBOOK §F) |
| Product/pass ids = 0 | Must be created on the owner's Creator Dashboard | RUNBOOK §E |
| `settings.music/sfx` | Saved, but no audio plays yet | With audio |
| Pedestrian outfits | Default body colors only | HumanoidDescription accessories |
| Vehicle feel | Physics values are first guesses | Tune in Studio |

## Not built (roadmap)
Crews, trading, map/mini-map, photo mode, races, seasonal content, radio, taxi rider
stories, apprentice system, Chapter 6. See DEVELOPMENT_ROADMAP.md.
