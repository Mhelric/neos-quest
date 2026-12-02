#!/bin/bash
# Runs the game's verify_* test scripts with Godot.
#
#   tests/run_tests.sh                 # every 16 px suite
#   tests/run_tests.sh legacy          # the legacy 64 px suites
#   tests/run_tests.sh verify_hits     # one suite
#   tests/run_tests.sh verify_player headless
#
# Set GODOT to your console executable if it isn't at the default below.
# Screenshots go to tests/shots/ (git-ignored). Full logs: tests/shots/<suite>.log
# The player's settings.cfg is backed up and restored, since tests change settings.

cd "$(dirname "$0")/.." || exit 1
GODOT="${GODOT:-/c/Users/mhelric/OneDrive/Desktop/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
OUT="tests/shots"
mkdir -p "$OUT"

# New class_names are only visible after an import pass.
timeout 300 "$GODOT" --headless --path . --import > "$OUT/import.log" 2>&1
grep -E "SCRIPT ERROR|Parse Error" "$OUT/import.log" | sort -u | head -10

CFG="$APPDATA/Godot/app_userdata/Neo's Quest/settings.cfg"
[ -f "$CFG" ] && cp "$CFG" "$OUT/settings_backup.cfg"

# Default: the 16 px game only (the reboot). The legacy 64 px suites
# (verify_run, verify_dbox, verify_ari, verify_hits, verify_breakables,
# verify_nature, verify_seat, verify_fire, verify_house, verify_yard,
# verify_peapod, verify_player) still run when named, or with "legacy".
LEGACY="verify_run verify_dbox verify_ari verify_hits verify_breakables verify_nature verify_seat verify_fire verify_house verify_yard verify_peapod verify_player"
if [ "$1" = "legacy" ]; then SUITES="$LEGACY"; elif [ -n "$1" ]; then SUITES="$1"; else SUITES="verify_anim_events verify_field verify_ui16 verify_house16 verify_vibe verify_water verify_terrain verify_catalog verify_map_data verify_map_widgets verify_map_maker"; fi
H=""
[ "$2" = "headless" ] && H="--headless"

for t in $SUITES; do
	echo "== $t"
	timeout 300 "$GODOT" $H --path . -s "res://tests/$t.gd" > "$OUT/$t.log" 2>&1
	grep -E "^FAIL|RESULT|DONE|SCRIPT ERROR|Parse Error" "$OUT/$t.log" | sort | uniq -c | sort -rn | head -30
done

[ -f "$OUT/settings_backup.cfg" ] && cp "$OUT/settings_backup.cfg" "$CFG"
