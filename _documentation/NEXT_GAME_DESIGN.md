# Next game - design exploration

Working title: none yet. Status: direction accepted 2 Dec 2026, nothing built.
Audience: Ben, and anyone who joins later.

**9 Dec 2026: second in line.** The squad game (SQUAD_GAME_DESIGN.md) takes
priority - smaller scope, better grant fit. This design is kept as written;
the two share the SDP base, the combat feel and the art style.

The short version: a side-scrolling physics grind game (kill mobs, level,
drops, sell, upgrade, quests) where the hook is that every player's actions
leak into everyone else's world, without a real-time server. Single-player
to play, shared in consequence. Built on Deployables' infrastructure and
SDP's platformer physics.


## 0. Principles (read before adding anything)

1. **Is it fun?** Every feature answers this first. The feel prototype gate
   (section 13) is the only thing that decides whether this game exists.
2. **Minimal scope to a release.** v1 is the smallest thing that is a complete
   game: one chapter, one loop, the cheapest async features. Everything else
   is a post-launch update, and the cut list in section 13 says which.
3. **One shop, no friction.** The economy must not need a third-party site
   (meso.watch and friends) to be usable. Everything is searchable in-game.
4. **No free power.** Deployables' souls-like scarcity carries over. Upgrades
   cost materials and money that come from the grind, never from time alone.


## 1. Where this came from

- SDP (`SDPproject7`, v0.7.0, Feb 2024) was fun to play and died on scope and
  on MapleStory-ripped art that could never ship.
- Deployables built the infrastructure a second game needs: store + saves +
  migrations, Supabase auth/scores/config/analytics/crash reports, display
  stack, UI objects, fonts, particles, stat mods, status effects, the SVG art
  pipeline, YYC lessons, and a working marketing loop.
- Survivors-likes are the most crowded mobile genre since 2022. Side-scrolling
  action RPGs have far fewer entrants, longer retention, and a large nostalgic
  audience, at two to three times the content cost.

The reviewers' complaint about every Maple-like is the same: the grind gets
repetitive and the world feels static. That is the gap.


## 2. Market comps (checked 2 Dec 2026)

| Game | What | Signal |
|---|---|---|
| Magic Rampage (Asantee) | Offline action RPG platformer, mobile-first | ~44M Android installs, est. $200K+/month |
| Postknight 2 (Kurechii) | Bite-size side-scrolling RPG, mobile | ~$200K and ~1.4M players in year one |
| Soul's Remnant | Maple-style MMORPG, Steam EA Aug 2026, solo dev | Very Positive; took ~10 years |
| Myriad Realms | Offline single-player Maple-like, Steam Jun 2026 | "no grind traps, no pay-to-win" |
| MapleStory M (Nexon) | Came to Steam Mar 2026 | 75M registered users claimed |
| MapleStory Worlds (Nexon) | UGC platform for Maple-style games | UGC is validated, and owned by Nexon |

Lessons: the loop sells without an MMO (Magic Rampage, Myriad Realms). Real-time
online costs a decade solo (Soul's Remnant). The audience is PC-native.


## 3. Platform

PC (Steam) first, mobile second. Reverse of Deployables.

- Physics platforming wants keyboard/controller. Touch was SDP's hardest problem.
- An economy and quests want PC session lengths. Mobile F2P pushes toward
  timers and live-ops, which is the static grind this is trying to escape.
- Steam gives premium pricing, wishlists, and a demo page for clips to point at.
- Design landscape + controller from day one, keep the mobile export working,
  run a mobile test later with simplified controls. Magic Rampage says mobile
  can be big, as a port.


## 4. Identity: the asynchronous shared world (accepted)

Everything below is single-player in the moment and shared in consequence.
MMO consequences without MMO servers. All of it runs on Supabase tables and
Postgres functions, which is the online tier we already operate.

### 4.1 Carriers (your death seeds other worlds)

When you die, the mob that killed you becomes a named Carrier. It keeps a
piece of your gear, gets stronger, and spawns in other players' worlds on the
same map. Whoever kills it gets the gear (or a sell-only trophy, see trust
model). You get told who took it. If you kill your own Carrier first, you get
it back.

- Reverse of the Souls bloodstain: your loss is someone else's bounty.
- Cheap: one `carriers` table (map, mob type, level, item, owner, killed_by).
- Reuses Deployables' mob + stat-mod code; a Carrier is a mob with mods and a
  name tag.
- Keep it simple and distinct from WB's nemesis patent (which covers procedural
  NPC hierarchies with memory): a Carrier is one mob, one item, one map, no
  hierarchy, no dialogue.

### 4.2 Ecology (the grind has shared state)

Each hunting ground has a global mob population that depletes as players
farm it and recovers over real time. Overfarmed grounds spawn fewer and
weaker mobs. Rare mobs and better drop rates appear on grounds nobody is on.
Mobs "migrate" to neighbouring maps when a ground is overfarmed.

- "Where should I grind" becomes a live question answered by other players.
- One `grounds` table with a population counter per map, decremented by kill
  batches, recovered by a cron. Clients fetch it on map entry.
- Tune so a lonely player never finds an empty map: populations floor at a
  minimum and shard by region if numbers get big.

### 4.3 Live economy (the market sets the grind)

No fixed vendor prices. Every sell/buy price is a global index driven by
what players actually sell and buy. Ice drops nobody farms get expensive and
the game says so. Later: the player-to-player marketplace, which Maple
veterans miss most (the old Free Market).

- EVE's economy in a side-scroller. Nothing in this niche does it.
- `prices` table keyed by item, updated by a Postgres function on each sale
  batch, decayed by cron toward a baseline.
- Combined with 4.2 this is the retention engine: prices and populations
  shift daily, so the best grind changes daily.

### 4.4 Hired companions (other players' characters as your crew)

Players upload their character build. Others hire it as an AI companion for
a cut of the drops; the owner earns while offline. Deployables' crew AI is
the whole implementation.

- Only comparison is Dragon's Dogma pawns. Nobody in the genre does it.
- `companions` table (owner, build json, price, rating). Earnings settle via a
  Postgres function.

### 4.5 Smaller shared beats (backlog)

- Weekly world boss: everyone's damage pools into one global HP bar, rewards
  by contribution.
- Shared bounty board: "kill 10k drones this week" community goals.
- Ghost markers: where other players died on this map, with a hint of why.

### 4.6 Hardcore mode (idea, 2 Dec 2026, not decided)

Die once and the character is gone for good; start again; a leaderboard
of how far each life got. This is not what WoW does by default (WoW
respawns you), it is WoW Classic Hardcore (2023, official mode), Diablo
and Path of Exile hardcore, and Realm of the Mad God, where permadeath plus
fame leaderboards IS the game and the closest comp to this idea.

- Best as an opt-in mode or a second character slot, not the default: a
  grind game with an economy punishes permadeath hard, and the market would
  need a rule for a dead character's items (RotMG: all lost; PoE: the
  character drops to the normal league).
- Pairs naturally with Carriers (4.1): a hardcore death is the strongest
  possible Carrier.
- Cheap to build once the stat/save split exists: one flag on the save, a
  wipe on death, a score row. Works offline with a local board; online with
  the leaderboard stack from Deployables.
- Leaderboard dimensions that would work: level reached, coins earned,
  mobs killed, time alive.

### Trust model (decide in phase 1)

The moment items move between players, a modded save can mint infinite
items. Options:

1. Drops are validated server-side as they happen (a signing endpoint, no
   combat sim). Online-required for economy items. Recommended.
2. Marketplace trades cosmetics only.

Choose before designing the save format. Item ids should be server-minted
UUIDs from day one even if validation ships later.


## 5. Core loop

Town hub -> chain of hunting grounds (one to two screens tall, looping
edges, mobs respawn) -> physical drops you jump on to collect -> sell to the
merchant at live prices -> buy gear, skill books, map unlocks -> bounties from
NPCs (kill N, bring N, beat the boss) -> next ground. Sessions of 3 to 10 min.

Chapter structure: one town, five grounds, one boss. Ship chapter one.
Chapters are the content unit for updates.


## 6. Combat and physics

Hand-rolled, as SDP did. No Box2D for the player; optionally for loot and
debris. Not comedic ragdoll (rejected, see section 10). The target is weight:

- Every hit has a knockback vector. Launchers pop mobs into the air. Air hits
  juggle. Mobs bounce off walls and fall off ledges.
- Projectiles arc and bounce. Loot and coins tumble.
- Environment kills (knocked into spikes, dropped off the map) pay extra.
- Mobs reuse Deployables' set plus platform AI from SDP (edge detection,
  wall detection, jump down, chase, spread).


## 7. Skills: classless, four slots

No classes. One character, a pool of skills found or bought, four equipped,
swap any time for free. Weapon type (sword, bow, wand) sets the basic attack
and is the soft class. Skills level with use or with books.

Deployables skills that port straight to side view: Arrow Rain, Rocket,
Shockwave, Thunderstorm, Final Stand turret, mines, Sprint, Rage, heals.
Need redesign: orbit stars, Barricade ring, Magnetise, Black Hole, anything
"nearest mob in any direction".


## 7a. Player stats: build your own character (added 2 Dec 2026)

SDP's stat system (attack, defence, accuracy, jump, speed, heal as bare
globals) never really worked. The rework makes stats the main customisation
axis next to the four-slot skill bar.

- **One stat model.** Deployables' stat mods: base + allocated points +
  gear + temporary effects, recomputed on change. Stats: HP, damage, attack
  speed, defence, crit chance, jump height, move speed, projectile speed,
  knockback, pickup range. Every number the player feels is a stat, and
  every stat shows its sources on the stat screen.
- **Points on level, free respec.** Each level gives points to place. Respec
  is free and instant from the stat screen, so builds change per hunting
  ground: glass-cannon for a cheap map, tank for the boss, jump-stacked for
  a vertical one. This is what makes the ecology/economy (4.2, 4.3) a build
  puzzle rather than a travel choice.
- **Gear modifies, it does not define.** Weapons set the basic attack and
  add mods; the forge raises those mods. No "class gear".
- **Is it a hook?** Not alone: allocatable stats are standard RPG. It
  becomes one with free respec plus a world whose best grind changes daily.
  "Rebuild your character for today's market" is the line. If online stays
  out, it is still the reason the stat screen exists: play-style builds
  (jump-cancel melee vs ranged kiting vs tank) are the replay value.
- Open: use-based growth (Skyrim style, stats grow from what you do) was
  considered as the alternative. Rejected for v1: harder to balance, and it
  removes the free-respec build swapping. Could return as a passive bonus
  layer.


## 8. Progression, items and the economy

- Player level: HP, skill slots, companion slots.
- Gear with a few stats; scarce, in the Deployables souls-like spirit. No
  free power inflation.
- Sinks: forge upgrades, skill books, map unlocks, bank, companion hire,
  marketplace tax.
- Monetisation: Steam premium. Mobile later, free with cosmetics and no ads.

### 8.1 The marketplace (one shop, everything searchable)

Functionally MapleStory's Free Market with the physical shops removed. There
is one global listing board, reachable from town (and from the inventory
screen, so selling never means walking). It replaces meso.watch, not just
the shops.

- **Listings only, no buy orders** for v1. A listing is: item (server-minted
  id), seller, price, listed_at, expires_at (7 days), sold_to. Listing moves
  the item out of the inventory into escrow; cancel returns it.
- **Buy is atomic.** One Postgres function checks money, moves the item,
  moves the money minus tax, writes a `sales` row. Nothing is trusted from
  the client beyond "I want listing X".
- **Browse:** search by item name, filter by item / seller / rarity / level
  / quest item, sort by price, list time, seller. Group by item shows the
  cheapest listing and the count. Group by seller is a player's stall.
- **Price history per item** (last 7 days, min / median / count) shown on
  the item itself, in the shop and in the inventory tooltip. This is the
  meso.watch feature, built in. It is the same `sales` table that drives the
  live vendor index (4.3), so the vendor price is always the floor and the
  market is where the real price lives.
- **Mailbox:** proceeds and expired listings land in a mailbox, collected in
  town. Works offline-first: the client fetches on open, never polls.
- **Tax:** 5% on sale. The main money sink that scales with the economy.
- **Trust:** requires the server-minted item ids and the drop-validation
  endpoint from the trust model in section 4. Not optional.
- Later: buy orders, favourites, "notify me when under X".

### 8.2 Quest items (drops that someone always wants)

Rare named drops ("Drone Commander Head", "Dragon Jaw") are flagged
`quest_item` and are what the NPC bounties ask for. Rules:

- **Flat drop rate regardless of quest state.** If the rate only rose while
  the quest was active, a second drop would be worthless and the market for
  them would not exist. Flat rate means a player who cannot farm it buys it,
  and a player who already did the quest sells the next one. That is the
  whole point: quest items are the marketplace's natural demand.
- **The item tells you.** Tooltip shows "needed for: <quest>" if you have not
  done it, "you've completed <quest> - sell it" if you have, and the price
  history either way.
- Quest completion is per player in `store.game.quests_done`, synced to the
  server so the tooltip is right on any device.
- Pity: after N kills of the mob without a drop, the next one is guaranteed.
  Keeps the grind from feeling like a lottery, does not break the market.
- One quest item per mob type that has a quest; three to five in chapter one.

### 8.3 Upgrades: forge first, scrolls later

Two models were on the table. Pick the forge for v1.

- **Forge (Valheim style, v1).** A workbench in town. Gear has levels 1 to
  4; each level costs mob materials (drops) + money and is deterministic.
  Materials are tradeable, so the forge creates steady demand for common
  drops, not just the rare ones. No feel-bad RNG, no destroyed items, trivial
  to balance, and it ties every mob to progression ("I need 20 drone wings").
- **Scrolls (MapleStory style, post-launch).** Consumable with a success
  chance (10% / 30% / 60% tiers), applies a bonus line, failure wastes the
  scroll (never destroys the item in v1 if ever). Scrolls are the classic
  hot commodity of a Maple economy, which is exactly why they wait: they
  only matter once the marketplace has players in it. Add them as the first
  economy update if trading needs a spark.


## 9. Online tiers and cost

Money is not the problem; a second codebase is. GameMaker cannot run as a
headless server, so a server-authoritative world means rewriting combat and
physics in another language and keeping it in sync forever.

| Tier | Gives | Server work | ~1k concurrent |
|---|---|---|---|
| A. Async (sections 4.1-4.5) | Carriers, ecology, prices, marketplace, companions, bounties | Postgres + RLS + cron, what we have | $25/mo (Supabase Pro) |
| B. Presence | See others move, chat, trade | Tiny Go relay or Supabase Realtime | $25 to $60/mo |
| C. Friends co-op | 2 to 4 in one map, one client hosts | Steam networking, no server code | $0 |
| D. Server-authoritative MMO | Shared persistent world, cheat-proof | Full sim in a second language | $50 to $150/mo, years of dev |

- Supabase Pro: ~500 concurrent Realtime connections and 5M messages/month
  included, then $10 per 1,000 peak connections and $2.50 per 1M messages.
  Presence at 10 Hz blows the message quota, hence the relay for tier B.
- Tier D rule of thumb: a 20 Hz Go sim carries 100 to 400 players per vCPU.
  Edgegap is ~$0.07 per vCPU-hour plus $0.10/GB egress; a Hetzner 8-core box
  is $50 to $70 with bandwidth included. Hathora shut down May 2026.
- ~$0.02 to $0.05 per concurrent player per month at any tier.

Decision: tiers A and C for v1. D is ruled out.


## 10. Rejected ideas and why

- **Player-built maps (UGC).** Limited asset set makes every map look the
  same, and players would build fast-farm maps that break the economy and
  ecology. Also Nexon's turf (MapleStory Worlds).
- **Comedic ragdoll physics (Gang Beasts style).** Fun in clips, not a game
  identity, and it fights the weight-and-mastery feel of section 6.
- **Classes.** Twelve archetypes to balance; the four-slot bar gives the same
  choice without respec friction.
- **Real-time MMO.** See tier D.
- **"Kill, level, sell, upgrade" alone.** That is the genre baseline, not a hook.


## 11. Other unique directions (not chosen, kept for reference)

- **Eat and become.** You play a mob climbing the food chain; kill a stronger
  mob, take its body and skills. Mobs double as playable forms, so it is cheap
  on assets. Close to Nobody Saves the World.
- **Finite gear.** Top gear never respawns; everything that exists was dropped
  once, gear breaks, trading matters. Deflationary and souls-like. Risk: feels
  bad for latecomers.
- **Monster Hunter crafting.** Gear is built from mob parts and inherits the
  mob's trait (drone wing = dash). Not unique broadly, unique in the niche.
- **Creature economy.** Capture mobs, trade them, variants by tint and parts.
  Asset-light, but the trust model gets harder.
- **Skills as tools.** Grapple, bounce pad, magnet, gravity flip; maps as
  physics puzzles where the environment does the killing.


## 12. Reuse plan

From Deployables (copy, keep): store/saves/migrations, Network/Server/
Analytics/auth/remote config/news, Display stack, Fonts, Draw-GUI UI objects
(settings list, buttons, slide_in, press_bounce), pause freeze, Particles/
Effects, stat mods, status effects, GameTuning, env_config, art pipeline,
character and mob sprites (side view already), crew AI (for companions),
crash-reports and marketing skills.

From SDP (port, ~1.5k lines): `apply_gravity`, `basic_collision_and_gravity`,
slopes, one-way jump-down, ladders, ropes, `player_jump`,
`player_move_horizontally`, `player_camera`, mob platform AI
(`mob_detect_end_of_platform`, `mob_detect_wall`, `scr_ai_jump_down`,
`mob_chase`, `scr_ai_spread`). No SDP art ships.

New project cloned from Deployables, top-down run loop removed. Never open
SDP into the same project.


## 13. Scope: the v1 cut, then phases and gates

What ships in v1 and what waits. The rule: v1 is a complete single-player
grind game with the two cheapest shared features. Everything shared that
needs a playerbase to be interesting waits for the playerbase.

| In v1 | After v1 |
|---|---|
| Physics combat (section 6) | Ecology (4.2) |
| Four-slot skills, ~12 skills | Hired companions (4.4) |
| One chapter: town, 5 grounds, 1 boss | Chapters two onward |
| Quests with quest items (8.2) | World boss, bounty board, ghosts (4.5) |
| Forge upgrades (8.3) | Scrolls |
| Carriers (4.1) | Friends co-op (tier C) |
| Live vendor prices (4.3) | Mobile port |
| Marketplace (8.1), listings only | Buy orders, notifications |
| Server-minted items + drop validation | |
| Steam, keyboard + controller | |

The marketplace is in v1 because the quest-item and forge loops are designed
around it; without it they are just drop tables. If phase 3 runs long, the
marketplace is the first thing to slip, and the vendor index covers selling
until it lands.

### Phases

1. **Feel prototype, two weekends.** One map, Hank, two mobs with knockback,
   coins that drop and bounce. Gate: fun for ten minutes with no progression?
   If no, stop.
2. **Loop, ~1 month.** Sell, buy, level, four-skill bar, three grounds, saves,
   server-minted item ids. Gate: "one more map" pull?
3. **Chapter one, 1 to 2 months.** Boss, quests + quest items, forge, gear,
   music, ten more skills, tutorial. Carriers and live prices (the cheapest
   two async features). Capture clips throughout.
4. **Marketplace, 2 to 4 weeks.** Listings, atomic buy, search and filters,
   price history, mailbox. Needs the drop-validation endpoint from phase 2.
5. **Soft launch.** Steam demo page for wishlists. Ecology, companions and
   scrolls as the first post-launch updates, in that order.

Honest sizing: six to twelve months part-time to a sellable v1, two to three
times Deployables so far. Start phase 1 after the Deployables store launch.


## 14. Open questions

- Trust model (section 4) - decide before the save format exists. The
  marketplace in v1 effectively decides it: server-minted items, online
  required for anything tradeable.
- Online-required for economy items: acceptable on Steam? Probably. On mobile?
- Marketplace currency: one currency (money) or money plus a premium one? One,
  unless mobile F2P forces the question.
- Does a quest item's pity counter show on screen, or stay hidden?
- How much of the world is per-player vs global at launch (shard by region?).
- Name. Nothing yet.
- Does the Deployables cast carry over as the player's skins/NPCs, or is this a
  new cast in the same art style?
