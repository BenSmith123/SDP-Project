---
name: run-windows
description: Build and run SDP on Windows from the terminal (Igor, Windows VM target) and screenshot the game window - use to verify a change in the real game without the GameMaker IDE.
---

# Run SDP on Windows

`_local/run-windows.ps1` does what the IDE's Run button does for the Windows
target: Igor compiles with the VM asset compiler (`Developer` config) and
launches the game window. The IDE does not need to be open. Prereq (already met
on this machine): the project has been opened + run from the IDE once, which
creates the per-project cache (`%APPDATA%\GameMakerStudio2-LTS2026\Cache\GMS2CACHE\SDPproject_<hash>`,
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
- The log is **UTF-16** (every other byte is NUL, so `grep foo` matches but
  prints spaced-out text and multi-word patterns miss). Strip it first:
  `tr -d '\0' < "$LOG" | grep -n "ERROR"` or `iconv -f UTF-16 -t UTF-8 "$LOG" | grep ...`.
  `Select-String` reads it natively.

Parameters (all optional, defaults = the main project folder):

- `-ProjectDir <path>` - build a worktree instead of the folder the script lives in.
- `-OutDir <name>` - build output folder under `%LOCALAPPDATA%\GameMakerStudio2-LTS2026\GMS2TEMP`
  (default `SDPproject7_CLI_WIN`). **One output folder per worktree**: two builds
  writing the same `.win` race each other, and the runner's command line names
  this folder, which is how you find *your* PID (below).
- `-CacheDir <name>` - cache folder under `GMS2CACHE` (default: the real
  `SDPproject_<hash>`). **Shared-cache hazard:** Igor keeps its incremental asset
  cache inside that folder, so two parallel builds (parallel worktrees) corrupt
  each other's sprites/scripts. Copy the real folder to `SDPproject_<tag>` and
  pass `-CacheDir SDPproject_<tag>`; delete the copy when the branch is merged.

## Find your runner (PID)

Every GameMaker game on this machine runs as `Runner.exe` and every SDP build
is titled `SDP Game`, so with parallel worktrees neither name nor title is
unique. The command line is - it contains the `-OutDir` folder:

```powershell
$pid_ = (Get-CimInstance Win32_Process -Filter "Name = 'Runner.exe'" |
         Where-Object { $_.CommandLine -like "*SDPproject7_CLI_WIN*" } | Select-Object -First 1).ProcessId
```

Use that PID for everything below.

## Screenshot the running game

The window can be captured (and driven with SendKeys, see below).
`_local/win-screenshot.ps1` finds the window (`-Pid <pid>` preferred; otherwise
the first `Runner` titled `SDP Game`, `-Title` overrides), waits for a stable
non-zero rect (the game resizes its window at boot), foregrounds it, and saves a
PNG. Then Read the PNG. Capture within a few seconds of `Total memory used` -
another window raised over the game later ends up in the capture.

```powershell
powershell -ExecutionPolicy Bypass -File _local/win-screenshot.ps1 -Pid $pid_ -OutPath "$SCRATCHPAD/win-shot.png"
```

The game boots into the last saved map (`store.game.current_map_name`, default
`room_test`), or `room_test` when the save is missing. To force a room for a
capture, add a temporary `room_goto(room_village)` to `obj_controller`'s
Game Start (`Other_2.gml`, marked `// TEMP`) and remove it after. The save
file is `%LOCALAPPDATA%\SDPproject7\save_v001` - delete it for a fresh boot.

## Drive it with keys

`[System.Windows.Forms.SendKeys]::SendWait("1")` after `SetForegroundWindow`
reaches the runner (debug hotkeys in the Developer build: 1 overlay, 2 teleport
to cursor, 3 give exp, 4 spawn mob at cursor, 5 coins, 6 kill all mobs, 0 hard
reset, R reload map, M mobile toggle, T slow-mo, -/= zoom, F2 full view, F10/F11
prev/next map, F12 soft restart, F1 help, F9 fullscreen, P pause, Esc
save+quit; `{F2}`, `{ESC}` in SendKeys syntax). Hold movement keys with a
loop of short `SendWait` calls - SendKeys cannot hold a key down.

## Stop

Stop the SDP runner **by PID, never by process name** (seen 2 Dec 2026: an
ElectroBall runner alongside SDP; a name-based kill from another session also
ended SDP runs early):

```powershell
Stop-Process -Id $pid_ -Force
```

The background build command then completes (non-zero exit after a kill is
expected). A game crash also exits non-zero, so check the log for
`ERROR in action number` rather than trusting the exit code. `###game_end###0`
right after `Entering main loop.` with nothing else means the window was closed
from outside, not a crash.

## Rerun a build without recompiling

Igor leaves the compiled game in the output folder; launching it directly skips
the 30-60s compile (same binary, same `Developer` macros), handy for repeating
a smoke test or a boot-with-save check:

```powershell
$rt = Get-ChildItem "C:\ProgramData\GameMakerStudio2-LTS2026\Cache\runtimes\runtime-*" -Directory | Sort-Object Name | Select-Object -Last 1
$out = "$env:LOCALAPPDATA\GameMakerStudio2-LTS2026\GMS2TEMP\SDPproject7_CLI_WIN"
Start-Process "$($rt.FullName)\windows\x64\Runner.exe" -ArgumentList "-game `"$out\SDPproject7.win`"" -WorkingDirectory $out -RedirectStandardOutput "$SCRATCHPAD\rerun.log"
```

The log is then UTF-8, not UTF-16. Output + logs for a normal run live under
`%LOCALAPPDATA%\GameMakerStudio2-LTS2026\GMS2TEMP\<OutDir>`.
