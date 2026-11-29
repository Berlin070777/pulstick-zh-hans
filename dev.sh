#!/bin/bash
set -e
cd "$(dirname "$0")"

pkill -f 'Paulin节拍.app/Contents/MacOS/Pulstick$' 2>/dev/null || true
sleep 0.3
./build.sh
open './build/Paulin节拍.app'
