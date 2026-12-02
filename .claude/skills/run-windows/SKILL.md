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
captured. `_local/win-screenshot.ps1` finds the `Runner` window titled
`SDP Game` (`-Title` overrides; the title filter matters because other games'
runners may be open), waits for a stable non-zero rect (the game resizes its
window at boot), foregrounds it, and saves a PNG. Then Read the PNG. Capture
within a few seconds of `Total memory used` - another window raised over the
game later ends up in the capture.

```powershell
powershell -ExecutionPolicy Bypass -File _local/win-screenshot.ps1 -OutPath "$SCRATCHPAD/win-shot.png"
```

The game boots into the last saved map (`global.current_map_name`, default
`room_test`), or `room_test` when the save is missing. To force a room for a
capture, add a temporary `room_goto(room_village)` to `obj_controller`'s
Create (marked `// TEMP`) and remove it after.

## Stop

Stop the SDP runner **by PID, never by process name** - every GameMaker game on
this machine runs as `Runner.exe`, and other sessions may have their own game
open at the same time (seen 2 Dec 2026: an ElectroBall runner alongside SDP;
a name-based kill from another session also ended SDP runs early):

```powershell
Get-Process -Name Runner | Where-Object { $_.MainWindowTitle -like '*SDP Game*' } | Stop-Process -Force
```

The background build command then completes (non-zero exit after a kill is
expected). A game crash also exits non-zero, so check the log for
`ERROR in action number` rather than trusting the exit code. `###game_end###0`
right after `Entering main loop.` with nothing else means the window was closed
from outside, not a crash.

## Build config

Uses the `Default` config (SDP has no `Developer` config yet - W1 adds one; flip
the `"config"` line in the script when it lands). Output + logs live under
`%LOCALAPPDATA%\GameMakerStudio2-LTS2026\GMS2TEMP\SDPproject7_CLI_WIN`.
