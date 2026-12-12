#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p .tools
cd .tools
tool() {
 curl -fLsS --retry 2 -o "$1.zip" "https://github.com/$2"
 echo "$3  $1.zip" | shasum -c -
 unzip -oq "$1.zip"
}
tool lune lune-org/lune/releases/download/v0.11.2/lune-0.11.2-macos-aarch64.zip 36f4fddf552d1f18d33dfde431085a57a849f4f76b400dcaeca4d81a95557593
tool luau luau-lang/luau/releases/download/0.750/luau-macos.zip e8f395aa1e9451e1d0fd24d5a4a24be98e54b525e3a38ac10ece717efe028e01
./lune --version
