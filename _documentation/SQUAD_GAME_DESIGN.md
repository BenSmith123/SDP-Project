# Squad game - design, questions, risks, timeline and grant fit

Working title: none yet ("the squad game" in these docs). Started 9 Dec 2026.
Audience: Ben, and the agents that build it.

**Status: priority.** Ben, 9 Dec 2026: this idea takes priority over the
shared-world game in NEXT_GAME_DESIGN.md - shorter scope, probably more fun,
a better fit for a grant. The shared-world design is kept, not deleted; the
two share the SDP base, the combat feel work and the art direction (section
13). Nothing in this file is built yet.

**What it is:** a side-scrolling co-op action RPG. A squad of up to four
trains together, then takes on party quests - a few puzzle stages, then a
boss. Each player picks a role with three or four skills. Levels come fast.
Death is permanent. One player hosts; there is no game server.

- **Player-facing line (draft):** "A Maple-style RPG you finish in an
  evening, with friends. Die once and that character is gone."
- **Pitch hook (provisional):** "A short co-op RPG where your character can
  die for good, and your squad's last job is to carry you out."

Section 11 says why there are two lines. Section 16 lists the open
questions and section 17 is the dated decision log.


## 1. Principles

1. **Is it fun?** The boss fight has to be fun solo, with no levels and no
   loot, before anything else is built (gate A, section 14).
2. **Small on purpose.** No market, no economy, no server-side world. One
   party quest is the content unit.
3. **No free power.** Potions are scarce, heals are a role, and a mistake can
   cost the character.
4. **Solo is a real mode.** Every quest works with one to four players. The
   game must not need a full lobby to be playable.
5. **Fun decides, not uniqueness.** Systems are chosen because they are fun
   and connect to each other. Nothing is added to get a hook (section 11).
6. **No design by comparison.** "Better than MapleStory at X" produces a
   MapleStory variant. Each feature stands on principle 1 without the
   reference.


## 2. Core loop

Town (store, bank, lobby) -> train on a hunting ground, alone or together ->
enter a party quest -> puzzle stages -> boss -> drops are shared out -> back
to town.

- A quest takes 10 to 15 minutes.
- Levelling a new character to quest-ready takes one evening, not weeks.
- The target feeling: a MapleStory party quest's teamwork, a more intense
  boss fight, and a better grind in a much shorter loop.


## 3. Squad and online

Decided 9 Dec 2026.

- **Up to 4 players.** Six was floated; four is easier to fill and to sync.
- **One player hosts** over Steam (lobby list, friend invite, quick match).
  The host's game runs mobs and bosses. No server code, no hosting bill.
  This is tier C in NEXT_GAME_DESIGN.md section 9. A WoW-style persistent
  world (tier D) stays ruled out: GameMaker cannot run as a server, a solo
  launch cannot fill a world, and permadeath over real-time netcode means
  lag deaths.
- **Characters travel, Valheim-style.** A character is a local save. The
  host's session is only where you play. Grind solo, then join a friend, so
  a squad does not have to level together.
- **Level gaps:** each quest has a level cap and higher characters are
  scaled down to it.
- **Local saves can be edited.** Accepted, as Valheim accepts it: there is no
  market to break. It rules out a global leaderboard for character level.
- It is online in the plain sense: it plays over the internet. It is not a
  persistent shared world.

### GameMaker and the netcode

- GameMaker's official Steamworks extension has lobbies and
  player-to-player packets (`steam_lobby_create`, `steam_lobby_list_request`,
  `steam_net_packet_send`). Unverified against runtime 2026.1. Not installed
  in SDP or Deployables yet.
- Built-in `network_*` sockets exist for a non-Steam route (useful for
  testing on one machine or a LAN).
- Risk of Rain 1 is the proof: a GameMaker side-scroller with host-based
  online co-op.
- The sync code is ours to write: inputs, mob positions, hits, knockback,
  drops, puzzle states. Guess: 4 to 8 weeks. Physics knockback is the hard
  part.
- Build for it from the start. Adding multiplayer to finished single-player
  code costs far more.
- Online co-op is Steam only. The touch controls stay compiling (build plan)
  but a mobile version of this game is not planned.


## 4. Roles and skills

- Pick a role when you make a character. Four at launch; the prototype uses
  two (fighter, ninja), healer is third, the fourth is open. SDP's old class
  list was Hunter, Ninja, Fighter, Spellcaster.
- **Three or four skills per role**, each a different kind of attack or tool,
  on Deployables' Skill struct pattern. Skill levels carry over as a system.
- Roles have movement jobs as well as combat jobs: the ninja has the double
  jump, the fighter blocks and holds, the healer keeps the squad standing.
- **Roles help; they are not required** (Ben, 9 Dec 2026). A squad can run
  two fighters or skip a role. No quest dead-ends for want of one.
- HP for everyone. MP only if it creates a choice cooldowns do not (open).


## 5. Combat and bosses

The fights have to be far more engaging than MapleStory's, and the boss
fight "super satisfying" (Ben). The knockback work on `rework` is the
starting point (`tuning.combat.knockback`, wall bounce, squash and flash on
hit).

- Every hit has weight: knockback, launchers, air juggles, mobs bouncing off
  walls and falling off ledges.
- **Bosses give each role a job.** The fighter holds it in place, the ninja
  reaches a weak point the double jump gets to, the healer keeps both alive.
- Every boss attack shows a warning first, so a hit is the player's mistake.
  With permadeath that fairness is not optional.
- Deployables' bosses are a starting point for art and stat scaling only; its
  boss behaviours were parked on 6 Dec 2026. Side-view telegraphed bosses are
  new work.


## 6. Party quests

- One quest = 3 to 5 stages plus a boss.
- Stages are simple squad puzzles built from parts SDP already has: ladders,
  ropes, moving blocks, vents, teleports, plus pressure plates.
- **Each stage has a random part** (MapleStory's Kerning combinations), so
  run 20 still takes thought.
- **A missing role never dead-ends a run.** Each puzzle picks a variant from
  the roles present, and scales for one to four players.
- Still to do: Ben names the two or three MapleStory party quests he enjoyed
  most, and each gets broken down for what made it work.


## 7. Death

**Permadeath is the default for every character** (decided 9 Dec 2026). Die
and that character is gone: level, hat, rune, potions. The bank survives.

- Fast levelling is what makes this fair.
- It gives every trip out of town a choice: wear the good hat and risk it, or
  leave it banked.
- A banked item passes to the next character, so a death is a setback and
  not a wipe.

### 7a. Carry your dead (in the design, not locked - confirm at gate B)

**Death is permanent, unless your squad carries your body out.** A fallen
squad mate's body is a physics object. Carry or throw it to the shrine in
time and the character lives; fail and it is gone for good.

Ben, 9 Dec 2026: likes it, yes to carrying a player, not 100% committed. It
gets a cheap test before it gets a promise: carry a dummy body under boss
fire in the solo build (week of 21 Dec), then for real in two-player (gate
B). Keep or cut there.

Rules as agreed on 9 Dec 2026, if it stays:

- **Party quests only.** One shrine per quest, one revive per quest. A death
  anywhere else is final.
- **Solo has no rescue.** Alone, death is final. A squad buys a chance.
- **The carrier cannot attack** and moves slowly, with the boss still
  swinging. A rescue can cost a second character.
- **A short timer** on the body (guess: 30 to 45 seconds, to tune).
- **A rescued character comes back on 1 HP with the hat lost.**
- **A squad wipe loses everyone.**
- **Rare or legendary revive items** exist as a second way back. They are
  used up. Proposed limit: a character carries one, so they cannot be
  stockpiled.

The rule needs permadeath: with nothing at stake a revive is a chore, with a
levelled character at stake it is the tensest moment in the game. It reuses
SDP's physics for the carry and Deployables' revivable grave.

Check before the pitch is written: Peak (carrying and shrine revives, no
lasting character to lose) and Lethal Company (carrying bodies back).


## 8. Items, bank and store

Deliberately few. No equip screen, no forge. Ben still wants equips and
drops, in "super basic versions".

| Item | Rule |
|---|---|
| **Hat / mask** | One slot. Family (shape) shows the role: masks for ninja, hoods for healer, helmets for fighter. Tier (trim, colour) shows which boss it came from. Small stat bonus. Starter hat per role. |
| **Rune / orb** | One slot. A squad-wide effect, e.g. +5% squad damage. The same rune does not stack, so the squad agrees who carries which. |
| **Potions** | A belt of about 3 per quest, refilled in town. Unlimited potions are what make MapleStory combat shallow and a healer pointless. |
| **Role drops** | Ninja stars and the like. Hand them to a squad mate or bank them. |
| **Revive item** | Rare or legendary. Section 7a. |

- **The hat is how you read another player**, as in MapleStory: role from
  its shape, progress from its tier.
- **Each boss drops one hat for a random role**, so "not for my class" drops
  happen and get handed over or banked.
- **Bank:** one per player, shared by all their characters, SDP's bank code as
  the base. Coins and stored items. Small (guess: 8 to 12 slots) so a full
  bank forces a choice. A stored item goes to your next character after a
  death.
- **Store** in town gives coins a use.
- **Trading is squad-only**, hand to hand. No market in this game: it would
  be fun, but it is hackable with local saves. A market needs server-tracked
  items and can be added later.

Rune ideas: Fury (+5% squad damage), Ward (once per quest a squad mate
survives a killing hit on 1 HP), Spring (your potions also heal the nearest
squad mate for half), Tailwind (squad moves and jumps 5% further).


## 9. Art

- Flat vector style, not pixel art (ART_STYLE_TEST.md). A smooth cartoon look
  marks the game out in a niche that is mostly sprite and pixel art. It is
  not a hook: pixel art sells very well, and art does not change what the
  player does.
- One animated body per role, recoloured in code per tier, hat on top.
- **Full armour bodies per class (4 to 6 variants) are parked.** Ben wants
  them; the cost is animation - guess 600 frames against 20 hat sprites.
  Revisit when the animation test (ART_STYLE_TEST.md round 5) shows what a
  frame costs.
- **Nothing recognisable from MapleStory ships:** no ripped art (already a
  build-plan rule), no quest layouts or names copied. The player and the two
  dragons on `rework` are still rips and must go before any video.
- Steam requires disclosure of AI-generated assets. Part of the PC audience
  reacts badly to an "AI look"; a consistent style of our own is the answer.
  AI tools give a solo developer speed and a full art set. They give every
  other developer the same, so they are not an edge by themselves.


## 10. Comps

| Game | What it shares | What it lacks |
|---|---|---|
| Fellowship (Steam, 2025) | Same idea for WoW: dungeon runs with tank, healer, damage, no MMO | 3D, no platforming, no puzzles, no permadeath |
| Realm of the Mad God | Permadeath, fast levels, groups on bosses, a vault | Top-down, no physics |
| Elsword, Grand Chase | Side-scrolling co-op dungeons | Free-to-play MMOs, long grind |
| Trine | Side-scrolling co-op puzzles solved by roles | No levelling, no boss grind |
| Deep Rock Galactic | Four roles, short missions | First-person 3D |
| Risk of Rain 1 | GameMaker side-scroller with host-based online co-op | No roles, no puzzles |
| Peak | Carrying friends, shrine revives | No lasting character to lose |
| Valheim | Characters that travel between hosted worlds | 3D survival |

Unverified: no Steam search has been done for a game with all of this. That
search is week 1 of the timeline. The game Ben half-remembers (100-player
battle royale RPG with bosses, reset about every 30 minutes) was not
identified.


## 11. Hooks and lines

**Ruling, Ben, 9 Dec 2026: do not design for uniqueness.** "The more unique
a hook gets the less appealing it feels." Hunting a hook for the grant was
pulling the design away from the connected systems that make a game fun.
Three separate things, and only the first drives what gets built:

1. **Design pillars** - short loop, squad, roles, permadeath with the carry,
   hats, bank.
2. **Player-facing line** - permadeath, the short run and the MapleStory
   comparison (Ben). Draft: "A Maple-style RPG you finish in an evening,
   with friends. Die once and that character is gone."
3. **Pitch hook** - what a grant assessor reads. Ben wants a working one
   before building, for the funding shot. Rule: pick it from a system he
   already likes as play; never add a system to get a hook. Reword after
   gate C from what proved fun.

**Working pitch hook:** "A short co-op RPG where your character can die for
good, and your squad's last job is to carry you out."

- Short co-op RPG is the appeal. The carry is the part other games lack.
- **Provisional.** A pitch hook becomes a promise once it is in a funded
  application, and the carry is not locked (section 7a). The application is
  written in February, after gate B, so the hook is confirmed or replaced
  then. If the carry is cut, the pitch falls back to the player line without
  the MapleStory name.
- "Short RPG" alone is the promise, not the hook: roguelites and Fellowship
  already sell short sessions, and it does not show in a clip.
- The MapleStory comparison works on players (nostalgia, an instant picture
  of the game) and against us with assessors (section 15a). Use it in posts
  and communities; keep the pitch free of it.
- Unverified: how far another game's name can go on a Steam page or in ads.

**Is it unique enough that people will give it a go?** Read once, 9 Dec
2026: yes. Players try a game for familiar fun plus one twist; co-op with
friends at a low price is the easiest kind of game to try; nothing in
section 10 combines these parts. For an assessor it is stronger than the
Deployables pitch, which had no single sentence, but uniqueness was one of
four weak areas - marketing detail, accessibility and the self-pay rate
count as much.

Rejected on the way, for the record:

- "Four roles need each other, and anyone who dies is gone for good" - covers
  games that exist, and roles are not required.
- "Pass the monster" (roles as physics verbs: launcher, juggler, spiker) -
  changes the game too much.
- "The fallen stay" (a dead character becomes an AI squad mate) - weak as a
  hook. Still a possible feature for filling short squads.
- Graves that the next squad finds - needs a server.
- Art style as the hook - Deployables leaned on it and it was not enough.


## 12. "Friendslop"

Ben's named risk. The label for cheap co-op games bought to play with
friends (Lethal Company, R.E.P.O., Peak). It cuts both ways.

- **For:** it is the strongest indie segment of the last two years. Low
  price, friends pull friends in, clips spread.
- **Against:** the label means shallow and short-lived, and it sits badly
  next to AI-made art. A game that needs friends online dies when the group
  moves on.
- **Answers already in the design:** solo is a real mode; roles, permadeath
  and the bank give it more depth than the label implies; hats give a reason
  for run 20.
- Do not lead a grant pitch with the viral examples. The Megabonk lesson
  applies: use mid-size comps (Fellowship, Risk of Rain).


## 13. What is shared with the shared-world game, and what is parked

Shared: the SDP base and `rework` branch, knockback and combat feel, the
stat-mod system, saves, camera, the art style, the bank.

Parked here, kept in NEXT_GAME_DESIGN.md: marketplace, live prices, ecology,
Carriers, hired companions from other players, server-minted items, the
forge, quest items, classless four-slot skills.

Decisions in NEXT_GAME_BUILD_PLAN.md section 2 that this game reverses:

| 2 Dec 2026 decision | In the squad game |
|---|---|
| Classes removed | Roles are back, as a pick at character creation |
| Double jump is base movement for everyone | Double jump is the ninja's |
| Death stays as SDP has it (coin + EXP loss) | Permadeath by default |
| Items rebuilt with per-instance ids for a market | Hat, rune, potions, role drops; no per-instance ids needed |
| Local co-op remnants deleted; online undecided | Online co-op over Steam, host-based |
| No backend for now | Still true. Steam does the networking |
| Audio out until after chapter one | A grant video needs sound |


## 14. Timeline (rough, written 9 Dec 2026)

Starts from what `rework` already has: movement, knockback, hit feel, stats,
saves, camera, and a feel gate played on 3 Dec 2026. Weeks start on Monday.
All durations are guesses, and assume near full-time over the break,
part-time after.

| Week of | Build | Gate |
|---|---|---|
| 14 Dec | Roles on the `rework` build: fighter and ninja, 3 skills each, swap role on a key. Steam comp search. Log in to SQConnect for the round date. | |
| 21 Dec | One boss: three telegraphed attacks, a weak point the double jump reaches. Potion belt, permadeath, bank. Carry test with a dummy body. | **A (27 Dec):** is the boss fun for ten minutes solo, no levels, no loot? If no, stop. |
| 28 Dec, 4 Jan | Steamworks extension, lobby, two-player sync: movement, mobs, hits, knockback, the boss, the carry. | **B (10 Jan):** two PCs over the internet beat the boss with no visible desync. Keep or cut the carry. |
| 11 Jan, 18 Jan | One full party quest: three puzzle stages with a random part, then the boss. Healer and the fourth role. Hats, runes, town lobby, four players. Replace ripped art. | **C (24 Jan):** a squad of friends plays the quest twice and asks for a third run. |
| 25 Jan | Playtest fixes. Sound. Art pass on whatever the video shows. Capture footage. | |
| 1 Feb, 8 Feb | Grant application (section 15). | Submit, if a round closes mid-Feb. |

- Gate B needs two Steam accounts on two machines.
- **Clash:** the Deployables demo is due about 1 Mar 2027, and January and
  February are shared between the two games.
- If gate B slips, apply at the prototype tier with the solo build.
- Past the grant: more quests are content, one at a time. A Steam demo is a
  town, a training ground and one quest - which is what gate C produces.


## 15. Grant fit (Screen Queensland Games Grants)

Facts from screenqueensland.com.au/games/game-grants/, read 9 Dec 2026.

- **No round is open or announced.** Checked twice on 9 Dec 2026 across the
  grants page, SmartyGrants (retired 18 Dec 2026), the news list and the
  "Open Now" list. Past rounds closed Feb 2025, Aug 2025, 15 Feb 2026 and 23
  Aug 2026. Guess: one closes mid-Feb 2027 and one late Aug 2027.
- Applications moved to SQConnect (portal.screenqueensland.com.au); open
  rounds are listed there behind a login. Ben to log in and look.
- The only Jan or Feb 2027 games date on the site is the Games Market and
  Travel fund opening 8 Jan 2027 (travel, not development).
- **One application per round.** Unverified whether that is per applicant or
  per project; assume this game and Deployables cannot share a round.
  Deployables was pencilled in for Aug 2027 (its EVENTS.md). If no round
  opens in Feb, the two games compete for August.

| Tier | Cap | Needs |
|---|---|---|
| Prototype | $20K | Pitch (about 10 pages), project plan, budget, CVs, a "project advancement strategy". No build required, but the playable beta was a strength last time. |
| Vertical slice / Early Access | $100K | All of that plus a gameplay video (3 minutes or less) and a playable build with a guide. |
| Full release | $200K | As above. |

- The ask must be at least matched: cash, in-kind (unpaid development) or
  other funding. Break-time work counts. $300K lifetime cap per project.
- Decision in 8 to 10 weeks. 75% of the team in Queensland.
- **Which tier:** gate C gives a build and a video, which is the vertical
  slice tier. Gate A alone supports the prototype tier.
- Unverified: Screen Queensland's position on AI-generated art. Check before
  the pitch is written.

### 15a. Measured against the Deployables grant notes

Ben's worry: this is "another game plus a different mechanic", which the
notes warn about. Sources: FUNDING.md, PAST_WINNERS_RESEARCH.md and
SQ_FEEDBACK_2026.md in the Deployables repo (`_documentation/Grant
application/`). Read SQ_FEEDBACK_2026.md before writing anything.

**The warning is real and it applies.** Screen Australia's Emerging
Gamemakers trends report (Mar 2026) calls applications "highly derivative of
existing released games", pitched as genre plus differentiators, the least
competitive. Screen Queensland's assessors said the same about Deployables in
other words: no USP, leaning on Megabonk. "MapleStory but with better combat
and permadeath" is that pitch again.

| What the notes say | The squad game today | Do |
|---|---|---|
| Derivative pitches score worst | The player line names MapleStory | Keep that line for players. The pitch describes the experience and names MapleStory once, under comps |
| Lead with one USP | Working pitch hook (section 11) | Confirm or replace after gate B |
| Mid-size comps, not viral ones | Fellowship, Risk of Rain | Keep. Leave Peak and Lethal Company out of the headline |
| Track record is criterion 1 | Strong; a second shipped-quality build helps | Keep |
| Winners are PC/Steam | PC/Steam, host-based | Matches |
| Winners skew cosy, character-led 2D with a strong art identity; little action | Action-forward | Give the cast, town and tone an identity of their own |
| Six of eight "strong application" items are money, jobs and IP in Queensland | Not planned yet | Queensland contractors for sound and key art; a finance plan naming a second funder |
| Talk to SQ staff before submitting | Not done | Call once gate A passes |
| Marketing plan with evidence | Not written | Weeks, not days (Jed Dawson's advice). Ben: "I need to do a lot more market research" |
| Self-pay at a credible rate | Not written | Industry-standard rate; a low one reads as delivery risk |
| Accessibility as a real section | Not written | Remappable keys, colour-blind safe role colours and telegraphs, hold-to-toggle, text size |
| Stage-laddering works | - | Prototype tier first, vertical slice next round, is a known winning path |
| Two declines end a project | A new project has both lives | Do not spend one on a thin application |


## 16. Open questions

Raised in discussion on 9 Dec 2026. A full pass over mechanics and risks is
still to come (Ben: not yet); an early draft is parked in
SQUAD_GAME_ANALYSIS_DRAFT.md, unreviewed.

- What a dead player does for the rest of the quest.
- The fourth role. SDP had Hunter, Ninja, Fighter, Spellcaster.
- MP, or cooldowns only?
- Bank size.
- AI squad mates for solo and short squads: in the first quest, or later?
- Does the carry stay (gate B)?
- Price. Friend-group co-op games sit low (guess: $8 to $12).
- Do `rework`'s open phase 2 items (item rebuild, forge, quest skeleton)
  stop, or get cut down to what this game needs?
- Name.


## 17. Decision log (9 Dec 2026, in order)

- Priority moves to this game over the shared-world game.
- Squad co-op over Steam with one player hosting; not a persistent world.
- Party quests are the core: puzzle stages, then a boss. Up to 4 players.
- Pick a character with a role; 3 or 4 skills each; fast levels.
- Items cut down to a few: hats and masks, role drops handed between squad
  mates, potions, a store.
- Potions are scarce (a belt of about 3).
- Characters travel between hosts, Valheim-style.
- Hats are role-specific and show progress.
- Bank and item storage kept from SDP; items pass to your next character.
- No marketplace in this game.
- **Permadeath is the default for every character.**
- Runes or orbs: one slot, squad-wide effects.
- Full armour bodies wanted, parked on animation cost.
- Carry your dead: liked, rules agreed, not locked until gate B.
- Rare or legendary revive items exist.
- Do not design for uniqueness; pillars, player line and pitch hook are
  separate.
- A working pitch hook is wanted before building; the player line keeps the
  MapleStory comparison.
