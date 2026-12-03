# Build + run SDP on Windows from the terminal - the same as the IDE's
# Run button with the Windows (VM) target: Igor compiles and launches the game
# window. The IDE does NOT need to be open. Prereq: the project has been opened
# + run from the GameMaker IDE at least once (creates the per-project cache this
# reuses). Mirrors _local/run-mac.sh for the Windows target.
#
# Usage (from anywhere):
#   powershell -ExecutionPolicy Bypass -File _local/run-windows.ps1
#   ... -LogPath C:\path\to\win-run.log      # default: <GMS2TEMP>\win-run-sdp.log
#   ... -ProjectDir D:\...\SDPproject7-w3c   # build a worktree (default: this script's parent)
#   ... -OutDir SDPproject7_CLI_WIN_w3c      # build output folder name under GMS2TEMP (default
#                                            # SDPproject7_CLI_WIN) - one per worktree; the runner's
#                                            # command line names it, which is how you find your PID
#   ... -CacheDir SDPproject_w3c             # IDE cache folder name under GMS2CACHE (default: the
#                                            # real SDPproject_<hash> one) - a private copy for
#                                            # parallel builds, Igor's asset cache in it is not
#                                            # safe to share between two builds
#
# Run it in the BACKGROUND: the command stays alive while the game window is
# open, and show_debug_message/print output lands in the log.
param([string]$LogPath = "", [string]$ProjectDir = "", [string]$OutDir = "SDPproject7_CLI_WIN", [string]$CacheDir = "")

$ErrorActionPreference = "Stop"
if (-not $ProjectDir) { $ProjectDir = Join-Path $PSScriptRoot ".." }
$ProjectDir  = (Resolve-Path $ProjectDir).Path
$ProjectYyp  = Join-Path $ProjectDir "SDPproject7.yyp"

$GmData    = "C:\ProgramData\GameMakerStudio2-LTS2026"
$GmProgram = "C:\Program Files\GameMaker-LTS2026"
$GmRoaming = "$env:APPDATA\GameMakerStudio2-LTS2026"
$GmTemp    = "$env:LOCALAPPDATA\GameMakerStudio2-LTS2026\GMS2TEMP"

# newest installed runtime
$Runtime = Get-ChildItem "$GmData\Cache\runtimes\runtime-*" -Directory |
    Sort-Object Name | Select-Object -Last 1
if (-not $Runtime) { throw "no GameMaker runtime under $GmData\Cache\runtimes" }
$Igor = Join-Path $Runtime.FullName "bin\igor\windows\x64\Igor.exe"

# per-project IDE cache (macros.json etc.) - created by running once from the IDE
if ($CacheDir) { $Cache = Get-Item "$GmRoaming\Cache\GMS2CACHE\$CacheDir" -ErrorAction SilentlyContinue }
else {
    $Cache = Get-ChildItem "$GmRoaming\Cache\GMS2CACHE\SDPproject_*" -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match "^SDPproject_[0-9A-F]{8}$" } | Select-Object -First 1
}
if (-not $Cache -or -not (Test-Path (Join-Path $Cache.FullName "macros.json"))) {
    throw "project cache not found - open + run the project in the GameMaker IDE once first" }

# licensed-user folder (e.g. benjiiman12_507331) - skip Cache/download/unknownUser
$UserDir = Get-ChildItem $GmRoaming -Directory |
    Where-Object { $_.Name -match "_" -and $_.Name -notmatch "unknownUser" } |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $UserDir) { throw "no GameMaker user folder under $GmRoaming - log into the IDE once" }

$AppDll = Join-Path $GmProgram "GameMaker-LTS2026.dll"
$Out    = Join-Path $GmTemp $OutDir
$Bff    = Join-Path $GmTemp "build-$OutDir.bff"
New-Item -ItemType Directory -Force $Out | Out-Null
if (-not $LogPath) { $LogPath = Join-Path $GmTemp "win-run-sdp.log" }

function J($p) { $p -replace '\\','/' }   # Igor wants forward slashes

# compile_output_file_name MUST end .win (not .zip) or the runner can't load it
$bffJson = @"
{
    "targetFile": " ",
    "assetCompiler": "",
    "debug": "False",
    "rerun": "False",
    "compile_output_file_name": "$(J $Out)/SDPproject7.win",
    "useShaders": "True",
    "steamOptions": "$(J $Cache.FullName)/steam_options.yy",
    "config": "Developer",
    "configParents": "Default",
    "outputFolder": "$(J $Out)",
    "projectName": "SDPproject7",
    "macros": "$(J $Cache.FullName)/macros.json",
    "projectDir": "$(J $ProjectDir)",
    "preferences": "$(J $Cache.FullName)/preferences.json",
    "projectPath": "$(J $ProjectYyp)",
    "tempFolder": "$(J $GmTemp)",
    "tempFolderUnmapped": "$(J $GmTemp)",
    "userDir": "$(J $UserDir.FullName)",
    "runtimeLocation": "$(J $Runtime.FullName)",
    "targetOptions": "$(J $Cache.FullName)/targetoptions.json",
    "targetMask": "64",
    "applicationPath": "$(J $AppDll)",
    "verbose": "False",
    "targetDevice": "",
    "lastTargetDevice": "",
    "helpPort": "51290",
    "debuggerPort": "6509",
    "prefabs": "$(J $GmData)/Prefabs",
    "projecttool": ""
}
"@
[System.IO.File]::WriteAllText($Bff, $bffJson, (New-Object System.Text.UTF8Encoding($false)))

Write-Host "runtime: $($Runtime.Name)"
Write-Host "building for Windows - the game window opens when done; log: $LogPath"
& $Igor -j=4 "-options=$Bff" -v -- Windows Run > $LogPath 2>&1
exit $LASTEXITCODE
