---
name: run-windows
description: Build and run SDP on Windows from the terminal (Igor, Windows VM target) and screenshot the game window - use to verify a change in the real game without the GameMaker IDE.
---

# Run SDP on Windows

`_local/run-windows.ps1` does what the IDE's Run button does for the Windows
target: Igor compiles with the VM asset compiler and launches the game window.
The IDE does not need to be open. Prereq (already met on this machine): the
project has been opened + run from the IDE once, which creates the per-project
cache (`%APPDATA%\GameMakerStudio2-LTS2026\Cache\GMS2CACHE\SDPproject_*`,
holds `macros.json`) the script reuses. It auto-discovers the runtime, project
cache and licensed-user folder.

## Launch

Run it in the **background** and log to the scratchpad - the command stays alive
while the game window is open, and `show_debug_message` output lands in the log:

```powershell
powershell -ExecutionPolicy Bypass -File _local/run-windows.ps1 -LogPath "$SCRATCHPAD/win-run.log"
```

(set `run_in_background: true`). Compile takes ~30-60s. Wait for it with a
background until-loop:

```powershell
until grep -q -E "Total memory used|Error :|Fatal error|Igor complete" "$SCRATCHPAD/win-run.log"; do sleep 3; done
```

- `Total memory used` -> the game window is up.
- `Error :` -> GML compile error; the lines above name the file + line.
- The log is UTF-16 (spaced-out chars) - `grep`/`Select-String` still match.

## Screenshot the running game

The window can't be driven programmatically (no clicking), but it can be
captured. `_local/win-screenshot.ps1` finds the `Runner` process window, waits
for a stable non-zero rect (the game resizes its window at boot), foregrounds
it, and saves a PNG. Then Read the PNG.

```powershell
powershell -ExecutionPolicy Bypass -File _local/win-screenshot.ps1 -OutPath "$SCRATCHPAD/win-shot.png"
```

The game boots into the last saved map (`global.current_map_name`, default
`room_test`), or `room_test` when the save is missing. To force a room for a
capture, add a temporary `room_goto(room_village)` to `obj_controller`'s
Create (marked `// TEMP`) and remove it after.

## Stop

Close the game window, or `Get-Process -Name Runner | Stop-Process -Force`. The
background command then completes - a game crash still exits non-zero on the
runner, so check the log for `ERROR in action number`, don't just trust the code.

## Build config

Uses the `Default` config (SDP has no `Developer` config yet - W1 adds one; flip
the `"config"` line in the script when it lands). Output + logs live under
`%LOCALAPPDATA%\GameMakerStudio2-LTS2026\GMS2TEMP\SDPproject7_CLI_WIN`.
