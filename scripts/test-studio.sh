#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mode=${1:-studio}
.tools/lune run scripts/build.luau test
log="$PWD/.tools/${mode}-result.log"
rm -f "$log"
/Applications/RobloxStudio.app/Contents/MacOS/RobloxStudio --background --task RunScript --localPlaceFile "$PWD/.tools/trial.rbxl" --runScriptFile "$PWD/tests/$mode.luau" --outputFile "$log" --quitAfterExecution > ".tools/$mode-engine.log" 2>&1
cat "$log"
grep -q '^RESULT.*PASS' "$log"
