#!/bin/sh
set -eu
cd "$(dirname "$0")"
sdk=${CIQ_SDK:-$(cat "$HOME/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg")}
export JAVA_TOOL_OPTIONS="-Djava.awt.headless=true"
target=${1:-fr945lte}
mkdir -p ../bin
node check.cjs
if [ "$target" = "store" ]; then
    "$sdk/bin/monkeyc" -e -f monkey.jungle -y ../local.der -r -o ../bin/QuillQuartz.iq
else
    grep -Fq "<iq:product id=\"$target\"/>" manifest.xml || { echo "Unsupported watch profile: $target" >&2; exit 1; }
    out="../bin/$target"
    mkdir -p "$out"
    "$sdk/bin/monkeyc" -f monkey.jungle -d "$target" -y ../local.der -r -o "$out/DBScript.prg"
    if [ "$target" = "fr945lte" ]; then cp "$out/DBScript.prg" ../bin/DBScript.prg; fi
fi
