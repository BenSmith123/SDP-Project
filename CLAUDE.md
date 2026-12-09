# CLAUDE.md

Guidance for Claude Code when working in this repository.

## Project

**SDP** (`SDPproject7`, codename until the gate passes) is the base project for the next game: a
side-scrolling physics platformer (GameMaker LTS 2026.1, GML) being reworked into an action-RPG
grind game. Maps are built from block **objects** (`obj_block*`, 150-430 instances per room) plus a
`CollisionTiles` tilemap; `room_village` is the hub, `room_menu` the menu, playable order is
`get_playable_maps_order` in `scripts/Maps`. Deployables (`../Deployables`, read-only reference)
is where systems get ported from.

- `_documentation/NEXT_GAME_BUILD_PLAN.md` - the binding decision log and wave-by-wave work
  breakdown (sections 2, 4, 6 bind every agent). Read it first.
- `_documentation/NEXT_GAME_DESIGN.md` - the what and why of the shared-world game (second in
  line since 9 Dec 2026).
- `_documentation/SQUAD_GAME_DESIGN.md` - **the priority game since 9 Dec 2026**: co-op party
  quests, roles, permadeath, host-based online. Design, timeline and grant fit. Not built yet; it
  reverses some build-plan decisions (its section 12).
- Branches: `main` is frozen (2026 IDE re-save), all work lands on `rework`. One branch per work
  item, merged into `rework` with `git merge --no-ff`. Git refuses `rework/<item>` while a `rework`
  branch exists, so item branches are `rework-<item>` (e.g. `rework-w2c-fonts-outline`).

## Commands

- **Build & run on Windows:** `powershell -ExecutionPolicy Bypass -File _local/run-windows.ps1
  -LogPath <log>` - Igor, Windows VM target, `Developer` config, launches the game window. Run it in
  the background and wait on the log; `_local/win-screenshot.ps1 -Pid <pid> -OutPath <png>` captures
  the window. Find and stop the runner by PID (its command line names the `-OutDir` build folder),
  never `Stop-Process -Name Runner` - every GameMaker game is `Runner.exe` and every SDP build is
  titled `SDP Game`. Parallel worktrees need their own `-OutDir` and `-CacheDir`. Details + gotchas
  in the `run-windows` skill (`.claude/skills/run-windows/SKILL.md`).
  Needs the per-project IDE cache (`%APPDATA%\GameMakerStudio2-LTS2026\Cache\GMS2CACHE\SDPproject_*`),
  created by running the project from the IDE once.
- **Otherwise:** the GameMaker IDE Run button. There is no test suite - verification is by running
  the game and reading the log / screenshot.
- **Sprites:** `python _local/new_sprite_win.py <name> <folders/Sprites/....yy> <size> <frame.svg>...`
  creates + registers a sprite from SVG (resvg + Pillow); `make_sprite_win.py <name> <svg> <size>`
  re-renders an existing single-frame one. Run from the project root.

## The `.yyp` registration trap (READ BEFORE ADDING/REMOVING ASSETS)

GameMaker tracks assets in project-level files that are easy to leave inconsistent, and
inconsistency breaks the build or the IDE load - not always at the file you edited:

- **`SDPproject7.yyp`** - every object/sprite/script/room must have a resource entry. An object whose
  folder + `.yy` exist on disk but is missing from the `.yyp` compiles as an *instance variable* and
  crashes at runtime (`Variable ... not set before reading it` on `instance_create`). Fix: add a
  `{"id":{"name":"...","path":"objects/.../....yy"},}` line. Deleted assets must also leave
  `SDPproject7.resource_order`.
- **Room `.yy` files** - `instanceCreationOrder` and layer `instances` reference instances by id
  (`inst_XXXXXXXX`). Delete an object whose instance is still placed in a room and the IDE fails to
  load with `Resource 'inst_XXXX' does not match the list type expected`. Grep the rooms for the
  object name before deleting it.

An open IDE holds the resource list from the moment it loaded the project and rewrites the `.yyp`
from that stale snapshot on every save, so entries added on disk get dropped **repeatedly** until the
project is reloaded. After adding or removing assets, run the audit both ways:

```sh
for d in objects/*/ sprites/*/ scripts/*/; do n=$(basename "$d"); grep -q "\"$n\"" SDPproject7.yyp || echo "MISSING: $n"; done
grep -oE '"path":"(objects|sprites|scripts)/[^"]+"' SDPproject7.yyp | cut -d'"' -f4 | while read p; do [ -f "$p" ] || echo "ORPHAN: $p"; done
```

Commit the `.yyp` promptly so restored entries survive as the git baseline.

## Linter (stitch) false positives

The stitch linter flags many **non-errors** - do not "fix" these:
- Instance variables created at runtime by helpers - flagged "Undeclared symbol" but the GML
  compiler resolves them fine.
- Members of dynamically-built structs (item structs, `global.*` tables) - "Undeclared symbol".

Trust a compile/run over the linter for these. The linter is also silent on the real compile error
of naming a `var` after a built-in (see Conventions).

## YYC vs VM (store builds are YYC - READ BEFORE PASSING INSTANCES AROUND)

Every dev build (IDE Run, `run-windows.ps1`) is **VM**; store builds are **YYC**. Same GML, but the
VM forgives things YYC does not (list carried over from Deployables, where each shipped a bug):

- **Never use an object index as if it were an instance.** `obj_player` is an object index, not the
  player. The VM resolves `user.hp = ...` / `user.method()` through a variable holding `obj_player`
  to the first instance; YYC does not - writes silently no-op and method calls crash natively (no
  GML error, nothing in the log, dead app). Reads (`obj_player.x`) work on both, which is why it
  survives testing.
- Pass `instance_find(obj_player, 0)` (or `id` from inside the player) whenever a parameter, struct
  field or stored variable will later be written to or called on. `with (obj_x)` and direct
  `obj_x.var = v` on a literal object name are fine on both; for writes through a stored reference
  prefer `with (user) { hp = max_hp }` over `user.hp = user.max_hp`.
- `break` / `continue` only inside a real loop, `switch` or `with` body. The VM lets `break` through
  from an `if` nested inside a `with`; YYC's C++ fails to compile. Use `return` / `exit`.
- YYC output is only as fresh as the asset compiler's cache: anonymous-function names are source
  offsets, so incremental YYC builds can fail to link or die at runtime with a bogus GML error
  (`target function for 'new' must be a constructor` on a working constructor). Treat any YYC-only
  error that makes no sense against the source as a cache problem first: Clean in the IDE.
- Community-documented divergences worth a grep when a YYC build misbehaves: `other` inside a
  function stored in an instance variable and called via `with` resolves to the function's caller on
  YYC (GameMaker-Bugs #10625); modifying a struct inline on a function's return value crashed YYC
  (#4509); nested/chained accessors inside `with` crashed YYC (#6128); `int64 * literal` differs
  unless the literal is wrapped in `int64()` (#9520); YYC is stricter about uninitialised locals,
  string/real mixing and comparing against `undefined`.
- Guard singletons before dereferencing in Step/Alarm/tap handlers: `instance_exists(obj_player)`
  before `obj_player.x` - the player is gone after death and the room keeps stepping.

## Conventions

- Macros: lowercase `snake_case`. Enums: `PascalCase`. Local `var`s and parameters: plain
  `snake_case` with **no leading underscore** (`var orb`, `function f(name)`). Unabbreviated names
  (`percent`, not `pct`).
- **NEVER use a GameMaker built-in instance variable as a `var` name** - compile error the linter
  does not catch; the errors that follow on the same line are cascades, read the first one. Not
  `speed`, `direction`, `gravity`, `friction`, `hspeed`, `vspeed`, `depth`, `visible`, `solid`,
  `persistent`, `alarm`, `id`, `layer`, `x`, `y`, `image_*`, `sprite_*`, `mask_index`, `bbox_*`,
  `path_*`, nor `other`/`self`/`all`. Prefix with what it is: `chase_speed`, `move_dir`,
  `fall_gravity`. Assigning a built-in (`speed`, `gravity`, `friction`) enables engine motion.
- No statement-ending semicolons (optional in GML; match the no-semicolon style). Old SDP code still
  has some - drop them when touching a line, don't sweep.
- **Draw / font state:** set a full baseline at the START of each text-drawing block via the
  `font_style_normal(font)` / `font_style_center_normal(font)` helpers in `scripts/Fonts` (W2c), then
  override only what differs. Do NOT reset draw state after drawing. Need a combo that doesn't exist?
  Add a sibling helper in `Fonts`, don't set everything inline.
- **Comments: short, and only where needed.** Comment *why*, not *what*, and only for a real gotcha
  (ordering requirement, runtime subtlety). One line is almost always enough.
- `instance_create` with a struct applies the struct BEFORE Create, so Create defaults clobber it -
  create then assign. `mask_index = -1` uses the sprite mask, it does not disable collisions.
- `_local/` holds machine-specific files (IDE settings backup, build scripts) and is not gitignored.
- **Never remind Ben to reload/clean the GameMaker IDE** after editing assets on disk - he knows the
  drill; skip the reminder entirely.
