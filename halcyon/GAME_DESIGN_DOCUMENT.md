# HALCYON — City of Fortunes · Game Design Document

> *Ten years ago, the night the lights went out, Iris Vale vanished. Tonight the last
> ferry brings one more passenger — you — with a postcard signed "I.V."*

**Pillars:** a living city, a story worth finishing, status you earn, and money that feels
good to have without making free players feel unwelcome.

## 1. Concept selection (Phase 2)

Four concepts were developed internally and scored 1–5 on the brief's criteria.

| Criterion | **A. Halcyon** (coastal city, lost power core, class ladder) | B. Neon Syndicate (cyberpunk crews) | C. Island Republic (players vote laws) | D. Skyline Tycoons (build-your-tower) |
|---|---|---|---|---|
| Appeal | 5 | 5 | 3 | 4 |
| Long-term play | 5 (story + jobs + homes + shards + events) | 4 | 4 | 3 |
| Monetization fit | 5 (homes, cars, hosting) | 4 | 2 | 5 |
| Scalability | 5 (new districts/chapters are data) | 4 | 3 | 3 |
| Different from competitors | 4 (Open Houses, prosperity, Ledger story) | 3 (crime-RP is crowded) | 5 | 2 |
| Easy for new players | 5 (arrive, job, car, home) | 3 | 2 | 4 |
| Update potential | 5 | 4 | 4 | 3 |
| Family-friendly (Roblox audience) | 5 | 2 | 4 | 5 |
| **Total** | **39** | 29 | 27 | 29 |

**Halcyon won.** It keeps the open-world "life sim" energy of the games named in the brief
(GTA Online, RDR2, Cyberpunk), but swaps crime for careers, mystery and social status. That
fits Roblox's audience and policies and has room to grow. No characters, assets or content
from those games are used.

## 2. Identity

- **Name:** HALCYON — City of Fortunes. "Halcyon" means a golden, peaceful time, which is
  ironic for a city still haunted by its Blackout.
- **Logo:** HALCYON in heavy display type, Lumen-teal, over a thin gold rule.
- **Palette:** harbour navy `#0A0E18`, Lumen teal `#5AE6FF`, sunset coral `#FF7864`,
  brass gold `#FFCD64`.
- **Tone:** warm, witty and a little noir. Every NPC has a line that makes you smile.

## 3. World — Halcyon Bay

| District | Identity | Why you go there |
|---|---|---|
| **Port Lumen** | Docks, ferry, marina, old airstrip | Spawn, Marlo, boats, deliveries |
| **The Grid** | Glass towers, the dark Skyline Spire | Newsroom, City Hall leaderboard, taxi demand, penthouse |
| **Bazaar Mile** | Awnings, shops, neon signs | Courier hub, dealership, Market Rush |
| **Maple Row** | Porches, cottages, water tower | Café, hospital, first homes, block parties |
| **Crestview Hills** | Plateau of mansions behind hedges | Ashgrove Estate, villas, Golden Hour Gala, lookout |
| **Ironworks** | Brick factories, containers, chimneys | Station 9, Rustbelt Garage (paint/plates), Foundry, Undercity hatch |
| **Coral Coast** | Beach, palms, resort | Bungalows, Seaside Villa, boardwalk marina |
| **Neon Pier** | Arcade, Halo Wheel, stage | Dex, Velvet Lounge (VIP), Neon Night |
| **The Undercity** *(secret)* | Flooded tunnels under Ironworks | Chapter 4, the Lumen Vault, 3 shards |
| **Skyline Spire roof** *(secret until Ch.5)* | 420 studs up | The finale |

Living-world layer: a 24-minute day/night cycle with street lights, window lights and neon
at night; news screens with real server events; city-info boards; 7 world events; storm
weather; townsfolk who react to your reputation; 30 hidden shards, one of which only
appears after midnight.

## 4. Story — *The Lumen Ledger* (6 chapters, 19 main missions)

| Ch | Title | Beats |
|---|---|---|
| 1 | The Last Ferry | Meet Marlo, the rent-free loft, first jobs, your first wheels, the postcard reaches Juno |
| 2 | Neon Hustle | Three clues about Iris; Dex and the arcade cabinet "Foundry Run"; earn the city's trust |
| 3 | Old Money | A respectable address opens Crestview; Victor Ashgrove's offer; **Choice 1: Victor or Juno**; the Foundry key |
| 4 | Undercurrent | Marlo's confession; the hatch; the Undercity; three shards open the Vault; **the Ledger** cutscene |
| 5 | The Lumen Heart | Rebuild the Heart from 15 shards; ascend the Spire; **Choice 2: light the city for everyone, or sell it to Victor** |
| 6 | The Second Ledger | A transmission from below; the Deep Archive; the Archivist; 25 shards and 10 jobs to earn the truth: **Iris Vale is alive**; **Choice 3: reveal her or keep her secret** (titles Truthteller / Keeper of Secrets) |

**Endings:** *Public* gives the title "Lightbringer", the Lumen trail, and a Spire that
glows teal **for you** from then on. *Private* gives the title "Heir of the Spire",
$250k, and an Ashgrove-gold Spire. Both are announced on the server's news screens.

**Characters:** Marlo Reyes (dock master, Iris's foreman), Juno Park (reporter), Dex Okafor
(arcade owner, ex-Foundry engineer), Victor Ashgrove (tycoon), Rosa Lindqvist (café),
Chief Ama Boateng (Station 9). Each has quest dialogue, reputation-reactive lines and
idle chatter.

## 5. Missions

- **Quest Engine:** data-driven, 13 objective types (talk, reach, interact, job, earn,
  vehicle_spawned, buy_vehicle, collect, visit_district, open_house, event_join, stat,
  choice). New quests are pure data — no new scripts.
- **Content:** 19 main, 7 side, 11 daily (3/day), 6 weekly (2/week), 12 seasonal (3 per season). Every server rotates
  the same set from a date-based seed.
- Every mission has a premise, staged goals, a reward, and a reason to care (story
  reveal, character, title or cosmetic).

## 6. Economy & class system

- **Soft currency:** Cash ($). There is **no premium currency**. Every Robux price is
  shown in Robux, so real cost is never hidden behind "gems".
- **Earn rate (design target):** ~$8k in the first hour, ~$25k/h mid-game. The
  Ashgrove Estate ($2.5M) is a 40–150 hour goal, and a test enforces that range.
- **Class tiers by net worth:** Newcomer → Local ($25k) → Professional ($150k) → Elite
  ($750k) → Tycoon ($3M) → Legend ($10M). Net worth counts cash plus the cash value of what
  you own. **Robux-only items count as $0**, so Robux can't buy a class tier directly.
- **Reputation** (Unknown → Icon) comes **only** from play: jobs, events, Open House likes,
  quests. NPCs and townsfolk greet you differently at each tier.
- **Visible status:** nameplate shows name, title, class (colored) and reputation tier.
- **Sinks:** cars, homes, paints, decor themes. Nothing decays and nothing punishes absence.
- **Living economy:** district prosperity (0–100) rises with work and events. Busy
  districts pay up to +20% and shops cost up to +10%. A "Boom Town" headline names the
  leader.

## 7. Jobs (6, all with different mechanics)

| Job | Loop | Solo/Co-op |
|---|---|---|
| SwiftBox Courier | Pick up → race across the bay (speed tips) | Solo |
| Bay Cab | Find rider → hold to pick up → deliver | Solo |
| Station 9 Firefighter | Drive to a fire → extinguish 3 hot spots (3s holds) | **Co-op** (+15% per helper, helpers paid too) |
| Bayside Paramedic | Reach patient → stabilise → race to hospital | **Co-op** |
| Rustbelt Mechanic | Reach breakdown → Diagnose → Repair → Test in order | Solo |
| Porchlight Barista | Read the order → hit the café stations in sequence | **Co-op** |

Job levels 1–10 (+8% pay per level), level perks, and job vehicles are provided free. The
server validates every step (position, time, speed).

## 7b. Races

Four tracks: Grid Sprint, Harbor Run, Crestview Climb, and the Bay Loop (boats). Drive your
own vehicle to the start and join; others have 20 seconds to join the lobby before a
5-second countdown. Checkpoints are validated on the server (in order, believable speed).
Leaving your vehicle disqualifies you. There are place prizes, personal-best and
gold-medal bonuses, the title "King of the Bay Roads" for gold on all four, and server
records in the news.

## 7c. Taxi riders and mentoring

Eight taxi riders each tell a short story with three answers. The answer you choose sets
the tip (×1.0–1.4). A veteran (level 15+) who helps a newcomer (under level 8) on a co-op
job gets +5 reputation, and the newcomer gets +25% XP. Ten assists earns the title
"Mentor of the Bay".

## 8. Vehicles

11 owned vehicles (bike → hypercar, two boats) plus 5 job vehicles. Constraint physics:
4-wheel motor drive, servo steering that tightens at speed, handbrake, and buoyant boats.
Features: paints (some earned only), custom plates (pass), trails and underglow on
Signature cars, garage capacity that grows with homes and passes, and owner-only driving.
**Fairness:** no Robux car beats the best cash car; a test enforces it.

## 9. Homes

9 homes from a free loft to the $2.5M Ashgrove Estate, plus 2 Signature homes (Robux):
the Spire Penthouse and the Seaside Villa. Each owner gets a private instanced interior,
so supply never runs out. Features: 6 decor themes, features by tier (pools, cinema, DJ
booth...), Open House with guest caps, likes that give reputation, a Showroom
(Signature Garage), and party lights and fireworks (Party Host).

## 10. Social

Open Houses (tour, like, host); co-op jobs; world events with join credit; news headlines
that celebrate players (new homes, supercars, Sky Shows, story endings); titles; trails;
nameplates; the earned-cash leaderboard; reputation-reactive NPCs. Text is filtered.
Roblox's built-in chat and report tools stay on.

## 10b. Crews, trading, District Cup, Gala, seasons

- **Crews:** found one ($25k, level 10). It gives a [TAG] on your nameplate, owner/officer/member
  roles, shared crew reputation, and +5% job pay when crewmates work nearby. Crews
  persist across servers (atomic UpdateAsync).
- **Safe trading:** vehicles only, both players level 5+ and standing together. Any change
  resets Ready, there's a 5-second confirm countdown, and everything is re-checked at the swap.
  Both saves are written immediately.
- **District Cup:** you represent your home's district. Jobs, events and races add points
  across every server each week. The winner's residents get $10k and the "District
  Champion" title.
- **Gala invitations:** during the Golden Hour Gala, Elite residents ($750k+) can invite 3
  guests. Guests get reputation and the "Gala Guest" title.
- **Seasons:** Spring Bloom, Season of the Tide, Harvest Lights and Winter Glow. Each has
  decorations, a 3-mission chain, and an earned paint and title. Seasons return every year.

## 11. Monetization (see docs/MONETIZATION.md)

6 Game Passes, 5 Developer Products, 1 Subscription. Every price and every content line is
shown before Roblox's prompt. There are no random paid items, no countdowns, no "only X
left", and cash bundles are capped at 5 per day. Bought cash never counts for leaderboards
or reputation.

## 12. Retention (beyond daily rewards)

Story chapters; side missions; 3 daily + 2 weekly missions; **Ledger Stamps** (cumulative,
never reset — absence is never punished); 30 shards with a hint journal; job levels;
class tiers; reputation tiers; titles; world events; prosperity rivalry; Open House likes;
personal world change after the ending.

## 13. Phase 15 — Creative expansion: 32 original ideas, evaluated

Scored Fun / Cost (low=cheap) / Risk; **Built** = in this version.

| # | Idea | Fun | Cost | Status |
|---|---|---|---|---|
| 1 | **Open House** tours with likes → reputation | 5 | M | **Built** |
| 2 | **District prosperity** — the economy reacts to where people work | 4 | M | **Built** |
| 3 | **The city remembers your ending** — the Spire glows your ending's color for you | 5 | L | **Built** |
| 4 | **Paid shout-outs on city billboards** (filtered, clearly labelled) | 4 | L | **Built** |
| 5 | **Sky Show** — buy fireworks for the whole server, your name on screens | 4 | L | **Built** |
| 6 | **News screens that report real player moments** | 5 | L | **Built** |
| 7 | **Ledger Stamps** — daily rewards that never reset | 4 | L | **Built** |
| 8 | **Night-only shard** after midnight | 4 | L | **Built** |
| 9 | **Blackout Echo** event — lights die, shards glow through walls | 5 | L | **Built** |
| 10 | **Reputation-reactive townsfolk** ("Can I get a selfie?") | 4 | L | **Built** |
| 11 | **Co-op pay share** — helpers get paid too, so strangers team up | 4 | L | **Built** |
| 12 | **Earned-only leaderboard** (bought cash excluded) | 4 | L | **Built** |
| 13 | **Telescope** at Crest Lookout | 3 | L | **Built** |
| 14 | **Story choices** with title/cosmetic/world consequences | 5 | M | **Built** |
| 15 | Home **Showroom** for your cars | 4 | L | **Built** |
| 16 | **Neon Night** dance floor that earns reputation | 3 | L | **Built** |
| 17 | Weekly district competition (became the **District Cup**, cross-server) | 5 | M | **Built** |
| 18 | **Crews** (social clubs) — shared clubhouse home still to come | 5 | H | **Built** (clubhouse P3) |
| 19 | **Bay Loop boat race** + 3 street races | 4 | M | **Built** |
| 20 | **Halcyon Wire interviews** — NPC reporter quotes your stats on screens | 4 | M | P3 |
| 21 | **Safe trading** (vehicles, confirm countdown, anti-switch) | 4 | H | **Built** |
| 22 | **Seasons** — decorations + mission chains (map geometry changes still P3) | 5 | H | **Built** (light) |
| 23 | **Treasure Hunts** that players design and host inside their own home | 4 | M | P3 |
| 24 | **Taxi rider stories** — mini-dialogues with tip outcomes | 4 | M | **Built** |
| 25 | **Car radio** (needs licensed tracks) | 4 | M | **Built** (silent until audio added) |
| 26 | **Photo mode** (contest still P3) | 4 | M | **Built** |
| 27 | **Gala invitations** for Elite+ players | 4 | M | **Built** |
| 28 | **Mentoring** — veterans earn reputation helping newcomers | 5 | M | **Built** |
| 29 | **City Council vote** — weekly vote picks next week's event rotation | 4 | M | P3 |
| 30 | **Vintage car restoration** chain at Rustbelt (find parts across the city) | 4 | M | P3 |
| 31 | **Chapter 6 "The Second Ledger"** + the Deep Archive | 5 | H | **Built** |
| 32 | **Dynamic billboards that show the richest home of the day** (opt-in) | 3 | L | P2 |

Rejected: paid loot boxes (exploitative), crime/wanted systems (wrong audience, crowded),
paid stat boosts beyond VIP's capped +10% (pay-to-win), and anything with countdown timers
on Robux items (pressure on kids).
