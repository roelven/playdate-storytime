#!/bin/bash
# Speelt het hele spel in de Playdate Simulator (headless) en maakt schermfoto's.
#   tests/simulate.sh [kies|typ|live|uitval|opname|toetsen] [uitvoermap]
# live = AI-verteller met nagebootste verbinding, uitval = die valt weg op beurt 3, opname = microfoon, toetsen = echt schermtoetsenbord
set -euo pipefail
cd "$(dirname "$0")/.."
MODE=${1:-kies}; OUT=$(realpath -m "${2:-build/shots-$MODE}")
R=build/robot-$MODE
rm -rf "$OUT" "$R"; mkdir -p "$OUT" "$R"
cp -r Source $R/Source
rm -f $R/Source/data/relay.json
case $MODE in live|uitval) echo '{"host":"nep","port":1,"ssl":false,"token":"mock"}' > $R/Source/data/relay.json;; esac
sed "s#@OUT@#$OUT#; s#@MODE@#$MODE#" tests/driver.lua > $R/Source/driver.lua
echo 'import "driver"' >> $R/Source/main.lua
sed -i "s/^bundleID=.*/bundleID=nl.verhalenmachine.robot$MODE/" $R/Source/pdxinfo
"${PLAYDATE_SDK_PATH:?}/bin/pdc" $R/Source $R/Robot.pdx
D=$PLAYDATE_SDK_PATH/Disk/Data/nl.verhalenmachine.robot$MODE
rm -rf "${D:?}"
# De echte A-knop van de Simulator beantwoordt toestemmingsvensters (vereist xdotool)
export SIM="$PLAYDATE_SDK_PATH/bin/PlaydateSimulator" PDX="$R/Robot.pdx" MODE OUT
timeout "${LIMIT:-60}" xvfb-run -a -s "-screen 0 1280x1024x24" bash -c '
  "$SIM" "$PDX" & P=$!
  case $MODE in toetsen)
    # letter kiezen (A), naar rechts naar het menu, OK
    sleep 4; xdotool mousemove 640 560 click 1; sleep 1; xdotool mousemove 692 581 click 1
    until ls "$OUT"/*typ* >/dev/null 2>&1; do sleep .5; done; sleep 1.5
    tik() { xdotool mousemove $1 $2 mousedown 1; sleep .15; xdotool mouseup 1; sleep .5; }
    tik 771 515; tik 771 515; tik 538 525; tik 771 515; tik 538 525; import -window root $OUT/venster.png 2>/dev/null; tik 771 515;;
  opname)
    # eenmalige vensters van de Simulator zelf wegklikken (OK, daarna Cancel bij de nieuwsbrief)
    sleep 4; xdotool mousemove 640 560 click 1; sleep 1; xdotool mousemove 692 581 click 1; sleep .5
    while kill -0 $P 2>/dev/null; do xdotool mousemove 771 515 mousedown 1; sleep .15; xdotool mouseup 1; sleep .6; done;;
  esac; wait $P' > "$OUT/sim.log" 2>&1 || true
cp "$D/robot.json" "$OUT/log.json" 2>/dev/null || { echo "robot niet klaar"; tail -20 "$OUT/sim.log"; exit 1; }
cat "$OUT/log.json"
# Wat het spel verstuurde moet de echte relay ook accepteren
[ "$MODE" = live ] && node relay/replay.mjs "$OUT/log.json"
grep -q '"KLAAR"' "$OUT/log.json"
