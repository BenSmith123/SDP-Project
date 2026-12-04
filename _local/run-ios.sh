#!/bin/bash
# Build this project for iOS (copied from Deployables, generic: name from the .yyp) from the terminal and open it in Xcode - same as the
# IDE's Run button with the iOS target: Igor compiles with the VM asset
# compiler, stages the Xcode project under $OUT (GMS2TEMP/<name>_CLI_VM), then opens
# it in Xcode. Pick a device/simulator and hit Run there.
#
# Usage:
#   ./_local/run-ios.sh            stage + open in Xcode (pick a device, hit Run)
#   ./_local/run-ios.sh --device   ...then also xcodebuild, install and launch on
#                                  the first paired iPhone - no Xcode clicking.
#                                  Igor still pops Xcode open; ignore it.
#
# Prereqs: GameMaker LTS installed, the project opened + run from the IDE at
# least once (that creates the per-project cache this reuses), Xcode set up.
# The IDE does NOT need to be running. --device needs the phone plugged in
# (or on wifi and paired) and unlocked.
set -euo pipefail

DEVICE_MODE=0
FROM_IDE=0 # --from-ide: skip Igor, build + install the project the IDE's own Run just staged
for arg in "$@"; do
    case "$arg" in
        --device)   DEVICE_MODE=1 ;;
        --from-ide) FROM_IDE=1; DEVICE_MODE=1 ;;
    esac
done

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT_YYP="$(ls "$PROJECT_DIR"/*.yyp | head -1)"
NAME="$(basename "$PROJECT_YYP" .yyp)" # the IDE names its cache + Xcode project after the .yyp

GM_SHARED="/Users/Shared/GameMakerStudio2-LTS2026"
GM_SUPPORT="$HOME/Library/Application Support/GameMakerStudio2-LTS2026"
GM_APP="/Applications/GameMaker LTS 2026.app"

# newest installed runtime
RUNTIME="$(ls -d "$GM_SHARED/Cache/runtimes"/runtime-* 2>/dev/null | sort -V | tail -1)"
[ -n "$RUNTIME" ] || { echo "no GameMaker runtime found under $GM_SHARED/Cache/runtimes" >&2; exit 1; }

# per-project IDE cache (macros.json etc.) - created by running once from the IDE
CACHE_DIR="$(ls -d "$GM_SUPPORT/Cache/GMS2CACHE"/"${NAME:0:10}"_* 2>/dev/null | head -1)"
[ -n "$CACHE_DIR" ] && [ -f "$CACHE_DIR/macros.json" ] || {
    echo "project cache not found - open the project in the GameMaker IDE and run iOS once first" >&2; exit 1; }

# licensed-user folder (e.g. benjiiman12_507331) - there's also an
# unknownUser_unknownUserID stub; prefer the real login, newest-modified if
# several. Override with GM_USER_DIR if this ever picks wrong
if [ -n "${GM_USER_DIR:-}" ]; then
    USER_DIR="$GM_USER_DIR"
else
    USER_DIR="$(ls -dt "$GM_SUPPORT"/*_* 2>/dev/null | grep -v '/Cache$' | grep -v 'unknownUser' | head -1)"
fi
[ -n "$USER_DIR" ] && [ -d "$USER_DIR" ] || { echo "no GameMaker user folder under $GM_SUPPORT - log into the IDE once" >&2; exit 1; }

TEMP="/tmp/GameMakerStudio2-LTS2026/GMS2TEMP"
OUT="$TEMP/${NAME}_CLI_VM"
mkdir -p "$OUT"

# --from-ide: the IDE's Run stages (and compiles the game for) its own copy under
# ~/gamemakerstudio2/GM_IOS, then hands off to Xcode - which can't restamp the SDK
# for iOS 27 phones and chokes on an unpatched YYC project. Take that fresh staging
# and run only the build/install half below. For when the CLI Igor won't load the
# project (the 10 Nov 2026 crash streak) but the IDE still builds
if [ "$FROM_IDE" -eq 1 ]; then
    OUT="$HOME/gamemakerstudio2/GM_IOS/$NAME"
    IDE_GAME="$OUT/$NAME/$NAME/Supporting Files/games/game.ios"
    [ -f "$IDE_GAME" ] || { echo "no IDE-staged project at $OUT - press Run (iOS target) in the IDE first" >&2; exit 1; }
    if ls "$OUT/$NAME/$NAME/Game"/*.cpp >/dev/null 2>&1; then
        RUNTIME_KIND=YYC
        python3 "$(dirname "$0")/patch_yyc_xcodeproj.py" "$OUT/$NAME/$NAME.xcodeproj/project.pbxproj"
    else
        RUNTIME_KIND=VM
    fi
    echo "using the IDE's staged project ($RUNTIME_KIND, game.ios from $(stat -f '%Sm' -t '%H:%M' "$IDE_GAME")) - Igor skipped"
fi

if [ "$FROM_IDE" -eq 0 ]; then

# GM_RUNTIME=YYC compiles native (the store compiler) instead of the VM - slow,
# silent crashes, but the only way to catch YYC-only behaviour on the phone.
# GM_CONFIG=Default builds the shipping config (prod leaderboard, no debug menu).
# Defaults stay VM + Developer for everyday runs (see run-mac.sh for the same switches)
RUNTIME_KIND="${GM_RUNTIME:-VM}"
# projects without a Developer config build Default
CONFIG="${GM_CONFIG:-$(grep -q '"name":"Developer"' "$PROJECT_YYP" && echo Developer || echo Default)}"
CONFIG_PARENTS="$([ "$CONFIG" = "Default" ] && echo "" || echo "Default")"
echo "build config: $CONFIG  runtime: $RUNTIME_KIND"
# the IDE's cached targetoptions.json pins "runtime": "VM" and overrides Igor's
# --runtime flag, so Igor gets a copy with the requested kind
TARGET_OPTS="$TEMP/targetoptions-cli-ios.json"
sed -E "s/\"runtime\": *\"[A-Za-z]+\"/\"runtime\": \"$RUNTIME_KIND\"/" "$CACHE_DIR/targetoptions.json" > "$TARGET_OPTS"
IGOR_EXTRA=""
if [ "$RUNTIME_KIND" = "YYC" ]; then
    # stale generated .cpp (anonymous-function names are source offsets) fails to link
    # after any script edit - start from a clean staged project + script cache
    rm -rf "$OUT"/* "$CACHE_DIR/$CONFIG/Scripts"/llvm-* 2>/dev/null
    IGOR_EXTRA="--ignorecache"
fi

BFF="$TEMP/build-cli.bff"
# the IDE cache's macros.json names the runtime the IDE last used. After an IDE
# update it can lag behind (1 Dec 2026: IDE 2026.1.0 re-saved the extensions and
# notes in its new format while macros still named runtime 2026.0.0.23, whose
# asset compiler then failed with "ProjectTool Failed ... change GMExtension
# version"). Igor gets a copy pointed at the runtime this script picked
MACROS="$TEMP/macros-cli.json"
sed -E "s#\"runtimeLocation\": *\"[^\"]*\"#\"runtimeLocation\": \"$RUNTIME\"#" "$CACHE_DIR/macros.json" > "$MACROS"
cat > "$BFF" <<EOF
{
    "targetFile": " ",
    "assetCompiler": "",
    "debug": "False",
    "rerun": "False",
    "compile_output_file_name": "$OUT/$NAME.win",
    "useShaders": "True",
    "steamOptions": "$CACHE_DIR/steam_options.yy",
    "config": "$CONFIG",
    "configParents": "$CONFIG_PARENTS",
    "outputFolder": "$OUT",
    "projectName": "$NAME",
    "macros": "$MACROS",
    "projectDir": "$PROJECT_DIR",
    "preferences": "$CACHE_DIR/preferences.json",
    "projectPath": "$PROJECT_YYP",
    "tempFolder": "$TEMP",
    "tempFolderUnmapped": "$TEMP",
    "userDir": "$USER_DIR",
    "runtimeLocation": "$RUNTIME",
    "targetOptions": "$TARGET_OPTS",
    "targetMask": "4",
    "applicationPath": "$GM_APP/Contents/MacOS/arm64/GameMaker.dll",
    "verbose": "False",
    "targetDevice": "",
    "lastTargetDevice": "",
    "helpPort": "51290",
    "debuggerPort": "6509",
    "prefabs": "$GM_SHARED/Prefabs",
    "projecttool": "$HOME/gmpm-lts/GMTools/gm-tools/project-tool-osx-arm64/Contents/MacOS/ProjectTool"
}
EOF

echo "runtime: $RUNTIME"
echo "building for iOS - Xcode will open when done..."
# the asset compiler's concurrent project loader intermittently
# AccessViolation-crashes (exit 134) at a random file on runtime 2026.0.0.23 (not listed as fixed in the 2026.1.1 notes),
# before compiling anything - retry a few times rather than give up (see run-mac.sh)
staged=0
STAMP="$TEMP/.igor-ios-stamp"; touch "$STAMP"
GAME_IOS="$OUT/$NAME/$NAME/Supporting Files/games/game.ios"
for attempt in 1 2 3 4; do
    if "$RUNTIME/bin/igor/osx/arm64/Igor" -j="${IGOR_JOBS:-1}" -options="$BFF" --runtime="$RUNTIME_KIND" $IGOR_EXTRA -v -- iOS Run; then staged=1; break; else code=$?; fi
    # YYC: Igor stages the whole project, then its own run-on-device step dies
    # ("The given key (type) was not present") because the CLI targetoptions has no
    # device entry. We build/install ourselves below, so a fresh staging is enough
    if [ "$code" -ne 134 ] && [ -f "$GAME_IOS" ] && [ "$GAME_IOS" -nt "$STAMP" ]; then
        echo "Igor's run step failed (exit $code) but the project is freshly staged - continuing" >&2
        staged=1; break
    fi
    [ "$code" -eq 134 ] || exit "$code"
    echo "Igor crashed while loading the project (attempt $attempt) - retrying..." >&2
done
[ "$staged" -eq 1 ] || { echo "Igor kept crashing while loading the project - try again or run from the IDE" >&2; exit 134; }
# YYC: make the staged project build from the Xcode GUI too (Run / Archive for the
# store) - the Objective-C++ + CoreHaptics fixes below used to live only on the
# --device xcodebuild line, so a GUI archive hit "unknown type name 'class'" (10 Nov 2026)
if [ "$RUNTIME_KIND" = "YYC" ]; then
    python3 "$(dirname "$0")/patch_yyc_xcodeproj.py" "$OUT/$NAME/$NAME.xcodeproj/project.pbxproj"
fi
fi # FROM_IDE

[ "$DEVICE_MODE" -eq 1 ] || exit 0

# --device: compile + sign the staged Xcode project, then push it to the phone.
# Igor stages the project (with the fresh game.ios) under $OUT - NOT under
# ~/gamemakerstudio2/GM_IOS, which only the IDE refreshes. Building that copy
# ships stale game data (2026-10-31: a day-old build with no sound)
# xcodebuild wants the hardware UDID, devicectl its own CoreDevice id - both
# come from devicectl's JSON listing (first paired device that's reachable)
XCODE_PROJ_DIR="$OUT/$NAME"
[ -f "$XCODE_PROJ_DIR/$NAME/Supporting Files/games/game.ios" ] || { echo "no staged game.ios under $XCODE_PROJ_DIR" >&2; exit 1; }
DERIVED="$TEMP/DerivedData"
DEVICES_JSON="$TEMP/devices.json"
xcrun devicectl list devices --json-output "$DEVICES_JSON" >/dev/null
read -r DEV_ID DEV_UDID DEV_NAME < <(python3 - "$DEVICES_JSON" <<'PY'
import json, sys
for d in json.load(open(sys.argv[1]))["result"]["devices"]:
    if d["connectionProperties"]["tunnelState"] != "unavailable" and d["connectionProperties"].get("pairingState") == "paired":
        print(d["identifier"], d["hardwareProperties"]["udid"], d["deviceProperties"]["name"]); break
PY
) || true
[ -n "${DEV_ID:-}" ] || { echo "no paired iPhone reachable - plug it in / unlock it and retry" >&2; exit 1; }

echo "building for $DEV_NAME..."
# YYC: the generated project applies the C++ prefix header (Game/pch.hpp) to every
# source, and the extensions' Objective-C files (Game/iOSSource/*.m) then fail with
# "unknown type name 'class'" - compile everything as Objective-C++ like the IDE does
XCODE_EXTRA=()
# XCODE_TEAM=<id> signs with another team than options_ios.yy names (build-time only, the project is untouched)
[ -n "${XCODE_TEAM:-}" ] && XCODE_EXTRA+=("DEVELOPMENT_TEAM=$XCODE_TEAM")
# ...and the YYC-staged project drops the haptics extension's CoreHaptics link
# that the VM staging carries, so add it back on the linker line
if [ "$RUNTIME_KIND" = "YYC" ]; then
    XCODE_EXTRA+=("GCC_INPUT_FILETYPE=sourcecode.cpp.objcpp" "OTHER_LDFLAGS=\$(inherited) -framework CoreHaptics")
fi
(cd "$XCODE_PROJ_DIR" && xcodebuild -scheme "$NAME" -configuration Release \
    -destination "id=$DEV_UDID" -derivedDataPath "$DERIVED" -allowProvisioningUpdates ${XCODE_EXTRA[@]+"${XCODE_EXTRA[@]}"} build -quiet)
APP="$DERIVED/Build/Products/Release-iphoneos/$NAME.app"
BUNDLE_ID="$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$APP/Info.plist")"

# Xcode 27+ ships only the iOS 27 SDK, and UIKit in that SDK traps at launch
# (EXC_BREAKPOINT in UIApplicationEvaluateRuntimeIssueForNoSceneLifecycleAdoption)
# for apps that haven't adopted the UIScene lifecycle - which GameMaker's iOS
# runner hasn't (runtime 2026.0.0.23, Nov 2026). The check keys off the SDK
# version stamped in the binary, so restamp it to 26.0 and re-sign. Dev installs
# only - App Store builds need YoYo's runtime fix (Apple requires the 27 SDK for
# submissions from Apr 2027). Skips itself once the runner declares a scene
# manifest - LTS 2026.1 (runtime 30, Nov 2026) lists Xcode 27 support, so a
# runtime upgrade needs no edit here: no manifest = old runner = restamp.
SDK_STAMP="$(xcrun vtool -show-build "$APP/$NAME" | awk '/^ *sdk / && !f {print $2; f=1}')"
HAS_SCENES=0
/usr/libexec/PlistBuddy -c 'Print :UIApplicationSceneManifest' "$APP/Info.plist" >/dev/null 2>&1 && HAS_SCENES=1
[ "$HAS_SCENES" = 1 ] && echo "runner declares a scene manifest - no SDK restamp needed (built with SDK $SDK_STAMP)"
if [ "$HAS_SCENES" = 0 ] && [ "${SDK_STAMP%%.*}" -ge 27 ] 2>/dev/null; then
    echo "restamping SDK $SDK_STAMP -> 26.0 (iOS 27 SDK scene-lifecycle trap workaround)..."
    SIGN_ID="$(codesign -dvv "$APP" 2>&1 | awk -F= '/^Authority=Apple Development/ && !f {print $2; f=1}')"
    ENT="$TEMP/entitlements.plist"
    codesign -d --entitlements - --xml "$APP" > "$ENT" 2>/dev/null
    xcrun vtool -set-build-version ios 15.0 26.0 -replace -output "$APP/$NAME" "$APP/$NAME" 2>/dev/null
    # since Xcode 27.1 (27A9275) + iOS 27.0.1 (5 Nov 2026) the Mach-O stamp alone no
    # longer satisfies the check - UIKit also reads the SDK keys in Info.plist
    for key in DTPlatformVersion:26.0 DTSDKName:iphoneos26.0 DTSDKBuild:23A5260 DTPlatformBuild:23A5260; do
        plutil -replace "${key%%:*}" -string "${key#*:}" "$APP/Info.plist" >/dev/null
    done
    for nested in "$APP"/PlugIns/*; do [ -e "$nested" ] && codesign -f -s "$SIGN_ID" "$nested" >/dev/null 2>&1; done
    codesign -f -s "$SIGN_ID" --entitlements "$ENT" "$APP" >/dev/null 2>&1
    codesign --verify --deep --strict "$APP" || { echo "re-sign after SDK restamp failed" >&2; exit 1; }
fi

echo "installing on $DEV_NAME..."
xcrun devicectl device install app --device "$DEV_ID" "$APP" --quiet
echo "launching..."
if ! xcrun devicectl device process launch --device "$DEV_ID" "$BUNDLE_ID" --quiet; then
    echo "installed, but the launch was refused - unlock $DEV_NAME and tap the icon" >&2; exit 2
fi
echo "running on $DEV_NAME"
