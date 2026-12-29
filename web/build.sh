#!/bin/sh
# A game for the browser, on Mac and Linux: web/build.sh examples/hello
# The folder out/web/NAME/page is then what a web server gives out. To look at it: python3 -m http.server -d out/web/hello/page
set -e
to=$(python3 "$(dirname "$0")/app.py" "$1")
cd "$to"
blood pkg lock > /dev/null
blood build door --release --emit cdylib --target wasm32-unknown-unknown -o page/game.wasm
echo "$to/page"
