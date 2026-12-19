#!/bin/sh
# Start the Connect IQ simulator first. Run from the same SDK used to compile.
set -eu
cd "$(dirname "$0")"
sdk=${CIQ_SDK:-$(cat "$HOME/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg")}
node check.cjs
if [ "$#" -eq 0 ]; then
    set -- $(sed -n 's/.*<iq:product id="\([^"]*\)"\/>.*/\1/p' manifest.xml)
fi
for device in "$@"; do
    grep -Fq "<iq:product id=\"$device\"/>" manifest.xml || exit 1
    out="../bin/tests/$device"
    mkdir -p "$out"
    echo "Testing $device"
    JAVA_TOOL_OPTIONS=-Djava.awt.headless=true "$sdk/bin/monkeyc" -t -f monkey.jungle -d "$device" -y ../local.der -o "$out/test.prg"
    "$sdk/bin/monkeydo" "$out/test.prg" "$device" -t > "$out/result.log" 2>&1 || { cat "$out/result.log"; exit 1; }
    grep -F 'PASSED (' "$out/result.log" || { cat "$out/result.log"; exit 1; }
done
