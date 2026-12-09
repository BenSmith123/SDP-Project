# Next game - build plan and decision log

Companion to NEXT_GAME_DESIGN.md (the what and why). This file is the how:
every decision taken, in order, plus the work breakdown that agents pick up
on "GO". Started 2 Dec 2026. Audience: Ben, and the agents that implement it.

Rule for this file: a decision is only in here once Ben has answered it.
Open questions stay in section 9 until then. Agents do not guess at anything
in section 9.


## 1. Facts about the two projects (surveyed 2 Dec 2026)

### SDP (`SDPproject7`, GitHub BenSmith123/SDP-Project)
- ~9k lines GML, 155 objects, 103 scripts, 266 sprites, 5 tilesets.
- Rooms: room_menu, room_village (hub), room_plains, room_cave_small,
  room_cave_large, room_dark_forest, room_snow_mountains, room_snow,
  room_metal, room_test, room_test_mobs, room_template_playable. Playable
  order is in `scripts/Maps` (`get_playable_maps_order`). Maps are built from
  block OBJECTS (150 to 430 instances per room), not tiles; a
  `CollisionTiles` tilemap layer also exists.
- Platformer core: `apply_gravity`, `basic_collision_and_gravity`, slopes
  (left/right, ground, ice, 3x1), one-way jump-down, ladders, ropes, moving
  blocks, vents, speed boosts, teleports.
- Player: `obj_player` (Create 115 lines, Step 121, End Step 68, Draw 61) +
  `player_*` scripts; state as strings; class system (`PlayerClass` enum:
  Hunter, Ninja, Fighter, Spellcaster) in `scripts/Classes`.
- Mobs: `ai_parent` + `scr_ai_*` + `mob_*` scripts (edge/wall detection,
  jump down, chase, spread, run, meet). Mobs: drone, drone commander,
  dragon, behemoth dragon, mob_4, training bots, spawners.
- Items: `ItemId` enum + struct list in `scripts/Items`; inventory is
  `global.inventory_array` of `[id, qty]`; equip primary/secondary; shops
  (game, weapons, skins) as dialog objects; bank.
- NPCs + dialogs: parent_npc, parent_dialog, speech bubbles, tips, set name,
  statistics, class pick.
- Save: ini file of listed globals (`scripts/Memory`), base64 encoded.
- Display: `scripts/Display` + `__view_*` helpers, 1280x720 desktop default,
  half-res on mobile, zoom flag. Landscape only.
- Mobile: joystick + on-screen arrow keys (`obj_joystick`,
  `obj_arrow_key_*`), haptics via `vibrate` extension.
- Network: Discord webhook for crash logs (`scripts/Network`,
  `scripts/Errors`). Stays for now; Ben will deal with it later if needed.
- Art: player skins and most mobs are MapleStory rips (not shippable);
  tilesets/blocks/backgrounds mixed.
- Last commit Feb 2024 (v0.7.0). Working tree holds an uncommitted 2026 IDE
  re-save (539 files, format only). Backups: tag `v0.7.0-archive`, branch
  `archive/main-2024` (both on GitHub), zip
  `SDPproject7-backup-2026-12-02.zip` next to the folder.

### Deployables (what is worth porting)
- Store + save/load with key-by-key restore and migrations (`scripts/Store`,
  `load_game`, `build_save_data`/`apply_save_data`).
- Display stack (`scripts/Display`, `build_layout`), landscape path only.
- `scripts/GLOBALS` macro shorthands, `scripts/GameTuning` single tuning
  struct, `scripts/env_config` (dev/local/debug macros, build configs).
- Supabase: auth, highscores, remote config + messages, analytics batching,
  crash reports (`scripts/Network`, `Server`, `Analytics`).
- Damage numbers (`obj_damage_text` equivalent + fonts), `Fonts` helpers,
  Draw-GUI UI objects, settings list, slide_in, press_bounce, pause freeze.
- Particles/Effects (`global.fx`, trails), stat mods, status effects.
- SVG art pipeline (`_local/*.py`), crash-reports + marketing skills.
- YYC trap list (CLAUDE.md) - applies to any store build of the new game.


## 2. Decisions taken

(Appended as answered. Format: date - decision - reason.)

- 2 Dec 2026 - Direction: asynchronous shared world on SDP's platformer, see
  NEXT_GAME_DESIGN.md. - Unique, cheap online, reuses both projects.
- 2 Dec 2026 - SDP's maps, rooms, tilesets, blocks, NPCs and non-character
  assets stay as they are. - They are the fun part and the expensive part.
- 2 Dec 2026 - MapleStory character skins and mob rips are replaced
  eventually; characters are left alone for now (asset packs may be bought
  rather than drawn). - Not shippable; not on the critical path to "is it fun".
- 2 Dec 2026 - Port from Deployables: save/load system, display options
  (landscape only, no portrait), config/globals/tuning structure, damage
  number text. - Named by Ben as the first wins.
- 2 Dec 2026 - **Base project is SDP.** New branch in the SDP repo;
  Deployables systems are ported in. - Rooms (block objects) and tilesets
  never move; scripts are cheap to move.
- 2 Dec 2026 - **Platform v1: PC first (keyboard + controller), touch kept
  alive.** `obj_joystick` / `obj_arrow_key_*` stay compiling and testable so
  a mobile build stays possible; they are not the design target. - Mobile is
  a later port, but not a rewrite.
- 2 Dec 2026 - **Items rebuilt on Deployables' pattern.** Item structs with
  stable string keys plus a per-instance id on every item (server-minted
  once online). SDP's inventory, equip slots and shop dialogs are rewritten
  against it. - The marketplace and quest items need per-instance ids;
  bolting them onto the enum/array system would be throwaway.
- 2 Dec 2026 - **Classes removed in the rework.** `PlayerClass`, the class
  NPC and class attributes go. Weapon type gives the basic attack; skills
  use Deployables' Skill struct pattern with four equipped. - Design doc
  section 7.
- 2 Dec 2026 - **Branching: commit the 2026 IDE re-save on main, then
  create `rework` from it.** Main stays loadable in the current IDE; the
  2024 state lives on in `v0.7.0-archive`.
- 2 Dec 2026 - **No backend for now.** Nothing from Deployables'
  Network/Server/Analytics/auth is ported, no Supabase project is created.
  SDP's Discord crash-log webhook stays as it is (Ben: may still work,
  don't worry about it). Online is undecided. -
  Every online feature in the design doc is a later decision; the prototype
  must be fun offline first.
- 2 Dec 2026 - **Mobs: Deployables art on SDP AI.** `ai_parent` /
  `scr_ai_*` behaviour stays; sprites swap to Deployables' drone, mob_1..5
  and boss so nothing on screen is a rip. - Shippable art, proven AI.
- 2 Dec 2026 - **Phase 1 skills: only the basic attacks SDP has today.** No
  skill bar until the gate passes. A Skill-struct system like Deployables'
  comes later; most Deployables skills are expected not to fit and will be
  redesigned rather than ported. - Scope.
- 2 Dec 2026 - **Player stats become a real, working customisation
  system.** Deployables' stat-mod pattern (`add_stat_mod` /
  `recompute_stats`: base + allocated + gear + temporary mods) replaces
  SDP's `global.attack`-style globals and `update_player_stats`. Stats cover
  damage, attack speed, defence, HP, jump, move speed, projectile speed,
  crit, and more as needed. Design doc section 7a. - Ben: "very
  customisable, not just a skill tree but actual player stats", and SDP's
  current system doesn't really work.
- 2 Dec 2026 - **Text outline everywhere.** `draw_text_outline` (and the
  transformed / two-colour variants) is the default for all HUD, damage,
  dialog and menu text; Fonts helpers set the baseline. - Ben.
- 2 Dec 2026 - **Stat model: points per level, free respec.** Gear adds
  mods on top. Use-based growth rejected for v1 (design doc 7a).
- 2 Dec 2026 - **Deleted from SDP:** the skins system and skin store
  (`PlayerSkinId`, `initialise_player_skins`, `obj_npc_skin_store`,
  `obj_dialog_shop_skins`, `spr_skin_*`), and the player-2 / local co-op
  remnants (`scr_player_2_movement`, `player_2_camera`). **Kept:** bank NPC
  + dialog, mobile debug buttons, `options/reddit`.
- 2 Dec 2026 - **HUD rebuilt on Deployables' pattern.** New `obj_hud` on
  `build_layout` coordinates, Deployables fonts, outline text,
  `draw_health_bar_small`. SDP's HUD objects deleted.
- 2 Dec 2026 - **Audio out entirely for now.** No Sound port, no assets,
  until after chapter one.
- 2 Dec 2026 - **Camera: Deployables' camera ported, SDP parallax kept.**
  Smoothing, tuning-driven zoom, screen shake, debug zoom; SDP's
  Parallax1/2 scrolling and room clamping folded in; `__view_*` helpers
  deleted.
- 2 Dec 2026 - **Controller in phase 2.** The gate is keyboard only. An
  input layer (action -> key / gamepad button / touch) lands in phase 2 with
  gamepad support, and the touch objects route through it.
- 2 Dec 2026 - **Knockback is part of the gate.** Phase 1 adds hit impulses
  on mobs and on the player, mobs can be knocked off ledges, hits feel
  heavy. Same attacks, no new skills.
- 2 Dec 2026 - **Dev loop: Ben opens and runs SDP in the 2026.1 IDE once
  before GO.** That creates the Igor cache; agents then build Windows VM
  via an SDP copy of the `run-windows` skill and screenshot for
  self-checks. Ben playtests the gate.
- 2 Dec 2026 - **All maps stay in the playable order from day one.** Test
  rooms included, behind the dev flag. Village stays the hub.
- 2 Dec 2026 - **Death stays as SDP has it** (coin + EXP loss, respawn).
  Hardcore permadeath with a leaderboard is logged as an idea to explore
  (design doc 4.6), not a v1 decision.
- 2 Dec 2026 - **Dialog framework kept.** `parent_npc` / `parent_dialog`
  stay, restyled with the new fonts and outlines; shop and inventory
  dialogs are rewritten against the new Item structs in phase 2; class NPC
  and skin store deleted.
- 2 Dec 2026 - **Agents: parallel per work item, auto-merge on a passing
  build, Ben reviews at milestones** (end of each wave in section 3).
- 2 Dec 2026 - **Double jump is base movement for everyone; teleport
  removed** (may return as a skill in phase 2). Grapple and shield were
  never built.
- 2 Dec 2026 - **Phase 1 gate:** ten minutes across plains, cave_small and
  test_mobs feels good: move, jump, hit, get hit, knock mobs around, level
  up once, allocate points and see the fight change. New HUD, new fonts,
  Deployables mob art. Saves and loads.
- 2 Dec 2026 - **Codename stays "SDP"** (folder, repo, yyp unchanged). A
  real name is picked when the gate passes.
- 2 Dec 2026 - **Player art: the Default Maple skin stays for the gate**
  under `spr_player_*` names. Replaced when the art decision lands.
- 2 Dec 2026 - **Player hit reaction: short fixed shove + i-frames** (SDP's
  current behaviour, tuned). Full physics knockback is mobs only.
- 2 Dec 2026 - **Dragon and behemoth keep their rips for now.** W2d swaps
  only the small mobs (drone, drone commander, mob_4, training bots).
- 2 Dec 2026 - **HUD = HP, EXP, coins, level, map name, plus an unspent
  stat-points badge on the stats button.** Nothing else.
- 3 Dec 2026 - **Old HUD kept for now; W3a HUD rebuild cancelled** after
  the mock review (mocks A/B are in the session scratchpad,
  `w3a-hud-mock-A/B.png`, generator `w3a-mock.py`; layout table in the W3a
  report). `obj_player` keeps creating the HUD buttons; the stat-points pip
  is deferred; unspent points show on the stat screen.
- 9 Dec 2026 - **Priority moves to the squad game** (SQUAD_GAME_DESIGN.md):
  co-op party quests, roles, permadeath by default, host-based online over
  Steam. Its section 12 lists the decisions above that it reverses (classes,
  double jump, death, items, online). Phase 2 (section 3b) is on hold until
  Ben says which items still apply. - Shorter scope, probably more fun,
  better grant fit.


## 3. Work breakdown - phase 1 (the feel gate)

Waves run in order; items inside a wave run in parallel, one agent each.
Every item ends with a Windows VM build that runs and a screenshot in the
PR. File ownership is exclusive inside a wave; an agent that needs a file
another item owns stops and reports instead of editing it.

### Wave 0 - prep (one agent, after Ben's IDE run)
**W0 Branch + tooling.** Confirm the re-save commit is on main and
`rework` exists. Add `CLAUDE.md` to SDP (derived from Deployables': GML
naming, no semicolons, draw-state baseline, `.yyp` registration trap, YYC
list, reserved locals). Copy `_local/make_sprite_win.py`,
`new_sprite_win.py`, and a `run-windows` skill pointed at SDP. Copy both
NEXT_GAME docs into SDP `_documentation/`. The Discord crash-log webhook
(`scripts/Network`, `game_crash_report_to_discord`) stays untouched for
now (Ben, 2 Dec 2026); it may still work and is harmless. Delete: skins system
(`scripts/Skins`, `player_set_skin_sprites`, `obj_npc_skin_store`,
`obj_dialog_shop_skins`, `spr_skin_*`, `externalFiles/script-get-skin-sprites.js`),
player-2 remnants (`scr_player_2_movement`, `player_2_camera`), class
system (`scripts/Classes`, `obj_pick_class`, `obj_class_button`,
`player_set_class_attributes`, `PlayerClass` uses). Player temporarily uses
one fixed sprite set (the Default skin's sprites renamed `spr_player_*`)
until art is replaced. `.yyp` audit passes. Done when: builds and runs,
village loads, player moves.

### Wave 1 - foundations (one agent; touches `Globals.gml` everywhere)
**W1 Globals / env / enums / tuning.** Port `GLOBALS` macro shorthand
pattern, `env_config` (+ Developer build config), `Enums`, `Depth` (replace
`ObjectDepth`), `GameTuning` (move SDP's magic numbers: walk speed, jump,
gravity, friction, heal, mob detect distances, camera), `system_helpers`,
`print`. Replace `global.is_game_master` / `global.show_debug` with the
`is_developer_mode` / `is_show_debug` macros. Done when: no behaviour
change, builds, every tuning number has one home.

### Wave 2 - parallel
**W2a Store + save/load.** Owns `scripts/Store` (new), `save_game`,
`load_game`, `scripts/Memory` (delete), the stored-globals list in
`Globals.gml` (coordinate: W1 is finished). `store.game` (level, exp,
coins, current map, player x/y, inventory as-is for now, stats
allocations placeholder), `store.meta`, `store.settings`, `store.stats`
(the player_statistics counters). `build_save_data` / `apply_save_data`
key-by-key, `save_file_id`, `reset_game`. Delete the ini + base64 path.
Done when: a fresh save round-trips; an old-format file is ignored
cleanly.

**W2b Display + camera.** Owns `scripts/Display`, `player_camera`,
`__view_*` (delete), `__init_view`, `obj_controller` view setup. Landscape
only, no portrait, no half-res mobile branch (mobile gets the same virtual
size). Deployables camera (smoothing, tuning zoom, shake, debug zoom) with
SDP's parallax + room clamps folded in. Window/fullscreen setting. Done
when: every map scrolls and clamps as before, shake works from a debug key.

**W2c Fonts + outline + damage numbers + health bars.** Owns `fonts/`,
`scripts/Fonts` (new), `draw_text_outline`, `create_damage_text`,
`generate_text_digit_sprite`, `obj_damage_text`, `obj_heal_text`,
`draw_health_bar_small`, `get_healthbar_colour*`, `draw_nametag`,
`obj_npc_speech_bubble` Draw, `obj_hud_log_text`, `display_banner_message`.
Import Lilita One fonts from Deployables, delete `font_arial_*`. Every
text draw goes through a `font_style_*` baseline + outline. Done when: no
`draw_text(` without outline remains outside debug draws.

**W2d Mob art swap (small mobs only).** Owns `objects/obj_mob_*` except
the dragons, `objects/ai_parent` Draw and sprite fields, `sprites/spr_mob_*`,
`spr_drone*`. Mapping: drone -> Deployables drone, drone commander ->
Deployables boss, mob_4 and training bots -> mob_1..5 by size. Dragon and
behemoth keep their current sprites untouched. Import sprites with
`new_sprite_win.py` from the SVG sources, feet origins, SDP collision masks
re-fitted. Delete the replaced rips. Done when: every swapped mob type
spawns, walks, dies with the new art, and `.yyp` audit passes.

**W2e Errors + debug.** Owns `scripts/Errors`, `scripts/Debug`,
`debug_controls`, `debug_functions`, `console_log`, `obj_show_debug_*`,
`obj_button_open_debug`. Crash capture to a local file (no upload),
dev-only debug overlay and hotkeys (zoom, overall view, spawn mob, give
exp). Done when: a forced error writes the file and the game shows it in
dev builds.

### Wave 3 - parallel (needs wave 2 merged)
**W3a HUD rebuild - CANCELLED 3 Dec 2026 (old HUD stays).** Owned `obj_hud`, `obj_coin_display`,
`obj_player_stats_text`, `obj_pause_*`, `build_layout` HUD table in
`GLOBALS`, `draw_player_hud`. Draw-GUI, Deployables fonts, outline, health
bar, EXP bar, coins, level, map name, and an unspent stat-points badge on
the stats button. Nothing else. Touch buttons positioned from the same
table. Done when: HUD matches a mock Ben approves (agent posts a
screenshot first).

**W3b Stat system.** Owns `update_player_stats`, `player_level_up`,
`calculate_damage`, `deal_damage_*`, `obj_dialog_stats`,
`obj_dialog_stat_button`, `obj_npc_statistics`, new `scripts/Stats`,
`scripts/StatusEffect`, `store.game.stats` (coordinate with W2a's schema).
Stats: hp, damage, attack_speed, defence, crit, jump, move_speed,
projectile_speed, knockback. base + allocated + gear + temp mods ->
recompute. Points per level, free respec in the stat dialog. Equip mods
feed in (reading SDP's current item structs; W-phase-2 replaces them).
Done when: allocating points visibly changes damage numbers, jump height
and speed in play.

**W3c Combat feel.** Owns `player_attack`, `mob_attack*`, `ai_parent` Step
/ collisions, `parent_projectile_*`, `obj_bullet_fx`, `parent_fx_spark`,
new `scripts/Particles` + `scripts/Effects` (`global.fx`). Knockback
vectors on every hit on a mob, launch on upward hits, mobs fall off
ledges, brief hit-stop, hit fx from Deployables, camera shake hook on
heavy hits. The player keeps a short fixed shove + i-frames when hit
(tuned, not physics). Numbers in `GameTuning`. Done when: Ben says a hit feels
heavy; agent ships a 10-second capture per weapon type.

### Wave 4 - integration + gate
**W4 Integration.** One agent: full `.yyp` audit, lint pass for reserved
locals, Windows VM build of every map, fix merge fallout, write the gate
checklist into this doc. Then Ben plays the gate: ten minutes on plains,
cave_small and test_mobs. Pass = phase 2 planning starts. Fail = stop and
write up why.


## 3b. Phase 2 outline (planned in detail after the gate)

- Items rebuilt on Deployables' `Item` / `Inventory` / `ItemDrop` with
  stable keys + per-instance ids; inventory, shop, bank dialogs rewritten
  on `scroll_box`; drops with physics.
- Input layer (action -> key / gamepad / touch) with controller support;
  touch objects route through it.
- Skill system on a four-slot bar (Deployables `Skill` pattern, skills
  redesigned for side view), skill books.
- Forge (gear levels 1 to 4, materials + money).
- Quest skeleton (bounty NPC, kill N / bring N) with quest-item flags.
- `UiDialog`, `slide_in`, `press_bounce`, `room_goto_fade`.
- Save migrations for all of the above.


## 4. Repo and branch plan

- Repo: `BenSmith123/SDP-Project`. Backups: tag `v0.7.0-archive`, branch
  `archive/main-2024`, zip next to the folder.
- `main`: gets one commit, the 2026 IDE re-save. Frozen after that.
- `rework`: created from that commit. All phase-1 work lands here.
- Agent branches: `rework-<item>` (e.g. `rework-w2c-fonts-outline`), one
  per work item, merged into `rework` with `--no-ff` (no GitHub CLI on this
  machine, so no PRs; `rework/<item>` is impossible while a branch named
  `rework` exists).
- Auto-merge rule: the agent merges its own PR when (1) Windows VM build
  succeeds, (2) `.yyp` audit passes, (3) the screenshot in the PR shows the
  item's done-when, (4) the branch is rebased on current `rework` with no
  conflicts. Anything else waits for Ben.
- Ben reviews `rework` at the end of each wave. Nothing from `rework` goes
  back to `main` until the gate passes.
- Both NEXT_GAME docs are copied into SDP `_documentation/` in W0 and are
  the live copies from then on; the Deployables copies get a pointer note.


## 5. What to port from Deployables (surveyed from `scripts/`)

**Port in phase 1 (foundation):**
- `GLOBALS` (macro shorthands, `build_layout`), `env_config` (dev/local/
  debug macros + build configs), `GameTuning` (one tuning struct),
  `Enums`, `Depth` enum (replace `ObjectDepth`), `system_helpers`, `print`.
- `Store` + `build_save_data` / `apply_save_data` / `save_game` /
  `load_game` (replaces `scripts/Memory` ini system; key-by-key restore
  keeps new fields' defaults on old saves). `reset_game`.
- `Display` (landscape path only; delete the half-res mobile branch and
  SDP's `__view_*` helpers), `player_camera` (zoom + smoothing from tuning;
  compare with SDP's before replacing).
- `Fonts` (`font_style_normal` / `font_style_center_normal` baselines) +
  `draw_text_outline` (+ `_transformed`, `_colour`). Outline is the default
  for every text draw: HUD, damage numbers, dialogs, menus, nametags.
- `create_damage_text` + `generate_text_digit_sprite` (replaces SDP's
  `obj_damage_text` digit sprites), `number_format`.
- `draw_health_bar_small` + `get_healthbar_colour_index` (replaces SDP's
  `get_healthbar_colour`), `draw_player_hud` as the HUD pattern.
- Stat mods + `recompute_stats` from `parent_ally_character` (lifted into a
  script for the player), `StatusEffect`.
- `Particles` + `Effects` (`global.fx`, hit fx, trails), `idle_bob`.
- `Errors` (crash capture to file; the report-upload part stays out with
  the backend), `debug_controls` / `debug_functions`.
- `vibrate` + `test_ios_vibration` (replaces SDP's `vibrate` extension use
  and `haptic` script; keeps the touch path alive).
- `instance_create`, `collision_line_first`, `random_chance`,
  `random_image_index`, `check_animation_end`, `seconds_to_steps`,
  `round_decimal`, `variable_struct_get_default`, `is_outside_view`.

**Port in phase 2 (loop):**
- `Item` + `Inventory` + `ItemDrop` (rebuild SDP items on these),
  `UiDialog`, `scroll_box` + `draw_menu_scrollbar` (inventory/shop lists),
  `slide_in`, `press_bounce`, `room_goto_fade`, `create_speech_bubble`
  (compare with SDP's `obj_npc_speech_bubble`), `Sound` (SDP has no audio
  at all) + the music crossfade, `Achievement`, `Meta` (if the meta level
  idea survives), `sanitize_name` + `Validators` (name entry).

**Not ported (for now or ever):**
- `Network`, `Server`, `Analytics`, `user_id`, `News`, `ReleaseNotes` -
  backend is out until online is decided.
- `Skill`, `Character`, `CharacterCard`, `CrewOrders`, `RunUpgrades`,
  `Player` (top-down movement) - skills come later on a similar pattern;
  crew only if companions happen.
- Bulb lighting (`Bulb*`, `__Bulb*`) - reverted in Deployables too.
- `cursed_eyes`, `draw_ground_ring`, `draw_bar_circular`,
  `draw_lobbed_projectile`, `separate_from_mobs`, `move_toward_object`,
  `tap_in_region`, `hide_all_ui_layers` / `show_ui_layer` (room UI layers
  are not used in SDP) - top-down or Deployables-specific.

**Porting order:** GLOBALS/env_config/Enums/Depth -> Store + save/load ->
Display + camera -> Fonts + outline + damage text + health bars -> stat mods
+ StatusEffect -> Particles/Effects -> Errors/debug -> (phase 2) items.


## 6. Agent playbook

How the agents work when Ben says GO:
- Preconditions: Ben has opened and run SDP in the 2026.1 IDE once (Igor
  cache exists), the re-save is committed on `main`, `rework` exists.
- Run W0, then W1, each as one agent. Then fan out W2a-e in parallel, then
  W3a-c, then W4. Each agent reads this doc, the design doc, and SDP's
  `CLAUDE.md` first.
- Every item names the files it owns; two agents never edit the same file
  in a wave. Need a file you don't own? Stop, report, wait.
- Each item ends with a Windows VM build via the `run-windows` skill and a
  screenshot (or capture for W3c) in the PR. No build, no merge.
- `.yyp` registration audit after any asset add or delete (Deployables
  CLAUDE.md recipe). Reserved-local check (Deployables memory list) before
  every commit.
- Auto-merge per section 4. Ben reviews at the end of each wave; W3a posts
  a HUD mock for approval before building it.
- Decisions in section 2 are binding; anything not covered goes to section
  9 and the agent stops on that item rather than guessing.
- Conventions: Deployables CLAUDE.md house rules apply (naming, no
  semicolons, draw-state baseline, comments short and only for gotchas,
  never pass an object index where an instance is written to).


## 7. GO checklist

Done 2 Dec 2026:
1. SDP opened and run in the 2026.1 IDE (Igor cache exists).
2. Re-save committed on `main` (f3b89f6), `rework` created from it with the
   `_local` IDE settings backup (c0e1165). Both pushed.

3. GO given. W0 merged into `rework` (99b671a): CLAUDE.md, Windows build
   tooling, docs moved here, skins/classes/player-2/teleport deleted,
   `spr_player_*` with baked origins. Runtime on this machine is 2026.1.1.30.
   Gotchas: all GameMaker games are `Runner.exe`, so stop/screenshot by
   window title (`SDP Game`) only; `run-windows.ps1` builds the `Default`
   config until W1 adds `Developer`; the IDE must stay CLOSED while agents
   work (it clobbered the .yyp once during W0).
4. W1 merged into `rework` (577faa7). Macros: `screen_w/h`, `view_w/h`,
   `is_developer_mode`, `is_local`, `is_show_debug` (runtime toggle, off at
   boot even in Developer). `global.tuning` groups: player, physics, mob,
   spawner, camera, level (tiers), death, inventory. `Depth` enum replaces
   `ObjectDepth` with identical values. `global.device_type` + `is_mobile()`
   / `is_desktop()`. `console_log` and `Constants` deleted (`print`,
   `Enums`). `Developer` build config exists; `run-windows.ps1` builds it.
   `global.is_game_master` is now `is_developer_mode`.
5. W2a-e launched 3 Dec 2026 in parallel. Ownership refinements vs section
   3: `ai_parent/Draw_0.gml` (nametag + health bar) belongs to W2c,
   `ai_parent/Create_0.gml` + every small `obj_mob_*` to W2d; `obj_controller`
   and `Globals.gml` to W2a only (W2b keeps `initialise_game_display()` /
   `initialise_views()` as entry points); `global.debug` struct in
   env_config.gml to W2e; `obj_hud`, dialogs and `parent_mob_spawner` text
   stay un-outlined until W3a / phase 2. Debug overlays are exempt from the
   outline rule. Each agent rebases on `rework` before its `--no-ff` merge
   and keeps both sides of `.yyp` / `.resource_order` conflicts.
6. Known debt for W4: mixed CRLF/LF line endings across .gml (no effective
   `.gitattributes` rule) - add `* text=auto eol=lf` and one normalisation
   commit AFTER all W3 merges, never mid-wave.
7. W2 complete 3 Dec 2026, `rework` = 299064d. Merged in order: W2b
   (508dbaf), W2a (b1e1534), W2e (fb26945), W2c (d2f46ab), W2d (299064d).
   Facts W3 relies on: `store.stats` = allocation struct (7a keys),
   `store.game.statistics` = lifetime counters, legacy flat stats still in
   `store.game.*` for W3b to replace; mirror globals + `store_mirror_seed/
   sync` to delete in W3b; fonts `font_main_large/normal/small`,
   `font_body_small/xsmall`, `font_damage_text` baked by
   `_local/make_font_win.py` (copying Deployables font .yy does NOT work -
   Igor never regenerates glyphs); `draw_text_outline*`, `font_style_*`;
   `create_damage_text(target, dmg, crit, kind)`; `spr_health_bar_small`;
   GUI = virtual 1280x720 via `screen_w/h`, `world_to_gui`, `is_in_view`,
   `camera_add_shake`; debug hotkeys 1-8/0/R/M/T/-/=/F2/F10-12; crash file
   `%LOCALAPPDATA%\SDPproject7\crash_report_v<build>.txt`; save file
   `save_v001`. Agents work in their OWN worktree (`../SDPproject7-w3x`)
   with their own build output folder and log prefix, stop runners by
   PID; never check out branches in the main folder. W2 worktrees removed.


## 8. Gate checklist (W4, 3 Dec 2026)

`rework` is integrated and builds clean on runtime 2026.1.1.30 (Windows VM,
Developer config). Every room boots, the smoke tests below pass. This is the
hand-over for Ben's ten-minute gate play (section 2, "Phase 1 gate").

### What to open

1. Reload the project in the IDE (it was closed throughout; the `.yyp` and
   `.resource_order` on disk are the truth - 478 assets, audited both ways).
2. Build config **Developer** (top-right dropdown), target Windows VM, Run.
3. The game boots into the last saved map (`%LOCALAPPDATA%\SDPproject7\save_v001`);
   `0` wipes the save to a fresh level-1 start in `room_test` if you want a
   clean run. `F1` lists every key.

### The ten-minute script

Keys: WASD / arrows move, W double-jumps, Space attacks, E talks, I inventory,
P pause, Esc closes a dialog (and in Developer: save + quit). Debug: `1`
overlay, `2` teleport to cursor, `3` exp to next level, `4` spawn a small mob
at the cursor, `5` +1000 coins, `6` kill all, `R` reload map, `F10`/`F11`
previous/next map, `F2` whole room, `-`/`=` zoom, `T` slow-mo (use it to
watch a hit), `F9` fullscreen.

1. **Plains (3 min).** `F11` from the village (or `F10` from cave_small) until
   the "Plains" banner. Walk, double-jump between the ledges, drop down. Feel:
   does the walk speed and jump arc read as a platformer, not a slide? Find
   the drones and the Knight: sword swings should land with a short freeze
   (hit-stop), a white flash, sparks and an orange damage number; the mob
   gets shoved along the floor and stunned for a third of a second. Take a
   hit: you get a short fixed shove plus i-frames, a grey "hurt" number.
   Press `3` once at some point: level-up banner, "+3 stat points", the Stats
   button pulses.
2. **cave_small (3 min).** Its drones patrol ledges. Knock one off an edge:
   the knockback carries further in the air (`knockback_decay_air`), the body
   falls, and if it leaves the room it dies without a body (loot lands where
   it last stood). Jump and swing while airborne or swing at a jumping mob:
   the mob pops up (launch) and a second hit in the air resets it to a
   juggle. Climb the rope. Talk to the Statistics professor (E), walk away -
   the dialog closes itself.
3. **test_mobs (3 min).** Every mob type on one floor; the Behemoth and "??"
   hit hard, so `6` first if you just want targets, then `4` at the cursor for
   drones / training bots. Open **Stats** (HUD button), put the points into
   Damage, close, hit the Damage test dummy: numbers go up, the shove gets
   stronger with crit (crit chance is a stat too - buy a few and watch for
   the bigger number + harder shove). Respec, put the same points into Jump
   and Move speed, feel the difference. Switch weapons through the inventory
   (I): bow and shuriken shove less than the sword (`combat.knockback`).
4. **Last minute.** Esc to save and quit, Run again: same map, same spot,
   same HP, allocation and coins. That is the whole save path.

Pass = "I want to keep playing this". Fail = write why into section 9 and
stop; phase 2 planning does not start on a fail.

### Known rough edges (W3c report + W4 pass)

- Thrown-weapon knockback is subtle (3.5 vs the sword's 10) and the wall
  bounce is small (`wall_bounce_loss` 0.4) - intended as a starting point.
- Hit-stop is 3 steps (5 on a kill); some will want more.
- Dragons barely move (their walk speed is the old rip's) and keep the
  MapleStory art for now (decision 2 Dec).
- Crits only come from the roll (`stats.crit` chance); there is no guaranteed
  crit, so a 0% build never sees the big number.
- Levelling several times in a row queues one banner per level, so a stale
  "Level 3" can show while the HUD already says 5 (cosmetic).
- Dialog text (shop, inventory, bank) is still the old Arial `scr_text_*`
  style - phase 2 restyles it with the Item structs. The `obj_show_debug_game_controls`
  text in `room_test_mobs` is placed at x 140 and runs off the left edge.
- Mobile touch controls compile but are untested on this pass (`M` toggles
  the mobile view).

### Tuning keys to tweak each feel

All in `scripts/GameTuning/GameTuning.gml` (`global.tuning`), live after a Run:

- **Hit weight:** `combat.hit_stop_steps` / `hit_stop_kill_steps`,
  `combat.flash_steps`, `combat.shake_crit` / `shake_launch` / `shake_kill_large`.
- **Shove:** `combat.knockback.{sword,bow,thrown}`, `crit_knockback_mult`,
  `kill_knockback_mult`, `knockback_decay_ground` / `_air`, `knockback_stop`,
  `wall_bounce_loss`; per mob `knockback_resist` (0-1) in its Create.
- **Launch / juggle:** `combat.launch_vspeed`, `combat.juggle_vspeed`,
  `combat.stun_steps` (or a mob's `hit_stun_time`).
- **Falling off:** `combat.fall_death_margin`, `combat.land_dust_min_vspeed`.
- **Player hit reaction:** `player.hit_knockback_x` / `hit_knockback_y`,
  `player.can_be_hit_time` (i-frames).
- **Stats:** `stats.base.*` (level-1 numbers) and `stats.per_point.*` (what a
  point buys), `level.tiers` (exp per level), `stats.points_per_level`.
- **Movement:** `player.friction_power`, `player.grav_speed`, `stats.base.jump`
  / `move_speed`.
- **Camera:** `camera.*` (follow smoothing, zoom, shake decay).
- **Damage numbers:** `combat.max_damage_texts`.

### What W4 fixed (branch `rework-w4-integration`)

- `obj_player` owns `hit_stop` from Create; the `player_hit_stop()` fallback
  getter is gone.
- `obj_coin` / `obj_vent` read `global.pfx.*`; the `global.fx_coin_pickup` /
  `fx_steam_vent` aliases are deleted.
- Dragon dead body is a grey-tinted dragon frame (`dead_blend = c_gray`);
  `spr_player_legacy_dead`, `spr_player_attack_2`, `spr_player_attack_5`
  (all unreferenced) deleted with their `.yyp` / `.resource_order` lines.
- `_local/run-windows.ps1` takes `-ProjectDir`, `-OutDir`, `-CacheDir`;
  `win-screenshot.ps1` takes `-Pid`; the `run-windows` skill documents
  stop/capture by PID, the UTF-16 log, the shared-cache hazard, one output
  folder per worktree and the `Runner.exe -game` rerun.
- Dead code removed: `obj_controller` KeyPress_8 (commented-out Android
  pause), `__view_get` / `global.error` comment leftovers; the damage-number
  cap moved into `tuning.combat.max_damage_texts`.
- **Merge fallout:** W2e's camera-zoom hotkeys had landed outside
  `debug_controls()` (ran once at init) while the in-function copies stayed
  commented out - `-`/`=` did nothing. Fixed.
- **YYC traps:** `mob_attack_ground_slam` wrote `p.vel_x` through
  `var p = obj_player`, `obj_joystick` wrote `move_*` through `obj = obj_player`
  - both now hold `instance_find(obj_player, 0)`.
- Dead `object63` (unregistered `path0`, placed nowhere) deleted.
- `obj_player` Create guards the `CollisionTiles` tilemap lookup (only
  `room_template_playable` has that layer - the warning fired in every other
  room).
- `get_player_stats_text` used GM1 `#` newlines - real `\n` now.
- `.gitattributes` with `* text=auto eol=lf` + binary rules; one
  "Normalise line endings to LF" commit (235 files).
- Audits run clean: `.yyp` <-> disk <-> `.resource_order` both ways, every
  room instance and creation-order id resolves, every object `spriteId` /
  `parentObjectId` / event file exists, no reserved-word locals, no
  `break`/`continue` outside a loop.
- Smoke-tested on the Windows VM build (evidence in the W4 report): every
  room boots; debug keys 1/3/4/5/6/-/=/F2; save -> quit -> reboot keeps
  map/position/coins/level/allocation, `0` resets; level-up gives points,
  Stats +/- and Respec change the live damage; sword / bow shove, launch,
  kill fling, ledge fall, no mob dies at spawn, NPC dialog closes on
  walk-away; nametags, health bars, damage numbers, banners; F9 fullscreen
  keeps the 1280x720 GUI framing.

### Round 1 gate notes (3 Dec 2026)

Ben's notes from the gate play, done on `rework-w5-gate-notes`:

- Nametags back to the pre-rework Arial 12 / 12 bold (`draw_nametag` with its
  `bold` parameter again - `parent_npc` / `obj_seeker` had been passing `true`
  into the colour slot), pill 20px high hugging the text, outline kept.
- `obj_hud` text outlined (`draw_text_outline_colour`), same Arial 20 bold /
  12 bold fonts and positions. `obj_coin_display` is shop-dialog only, untouched.
- Stats dialog button reads "Reset (n)" (`stats_respec` keeps its name).
- Map / level-up banner text `font_body_small` (20) instead of `font_main_small` (28).
- NPC speech bubble: black Arial 12, no outline, measured with the same font.
- Player skins back as placeholders: `spr_skin_1-3_*` restored from c0e1165 with
  baked origins (x = w/2, y = h - 34, dead y = h/2 + 12, the old swing x
  offsets for Shadow +10 / Knight +8) under `folders/Sprites/Player/skins`,
  `scripts/Skins` (`global.skins`, `skin_sprite`, `skin_attack_sprite`,
  `player_apply_skin`, `skin_next`), `store.meta.skin` random on a new game and
  kept by `0` reset, `K` / mobile debug "Next skin" cycles, `obj_ai_3` rolls a
  random skin. Items still name attack animations as `spr_player_*` and
  `skin_attack_sprite` maps them onto the skin.
- Drones: `spr_mob_drone` / `spr_mob_drone_commander` origins back at the art's
  feet; the hover is `hover_height` (10 / 14) applied in `ai_parent` Draw only
  (body, flash, thrust, health bar, bullet spawn). Drops: `mob_drop_spawn` starts
  at `bbox_bottom` and nudges up out of any `obj_block` (a drop that starts
  embedded had its speed zeroed by `basic_collision_and_gravity` and stayed in
  the floor).

## 9. Open questions

(Moved to section 2 as answered. Agents stop on anything listed here.)

- Stat screen: SDP's `obj_dialog_stats` layout (label left, value right) or
  a new Deployables-style dialog? W3b defaults to restyling the existing
  dialog with +/- buttons per stat and a Respec button.
- Character and mob art replacement (own SVG vs bought pack): not needed
  for the gate; decide in phase 2 planning.
- Online or not: deferred until after the gate. Nothing in phase 1 depends
  on it.
