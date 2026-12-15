#!/bin/sh
set -eu
cd "$(dirname "$0")"
sdk=$(cat "$HOME/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg")
export JAVA_TOOL_OPTIONS="-Djava.awt.headless=true"
mkdir -p ../bin
node check.cjs
"$sdk/bin/monkeyc" -f monkey.jungle -d fr945lte -y ../local.der -r -o ../bin/DBScript.prg
