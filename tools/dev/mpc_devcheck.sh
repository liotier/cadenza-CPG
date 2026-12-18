#!/bin/sh
# The device-run checklist (docs/development/device-run-test-build.md), run ON the device as root over SSH. It walks a checklist: for
# each check it shows what to do and what to expect; you do it on the MPC and answer y (passed), n (failed) or s (skipped), optionally
# followed by a note on the same line ("n the drawer restarted twice"). It records which Cadenza is installed (the plugin folder, its
# plugin.json version, the .so's md5) and, where a check plays and aseqdump (alsa-utils, absent from a stock MPC: the owner's MPC One
# has none) is there, the notes Cadenza sends per MIDI
# channel for ten seconds. The results go to the terminal and to /tmp/mpc-devcheck.md as a table to paste into the document. It reads
# the device and writes nothing but its log; it never touches MPC or its files.
#   scp tools/dev/mpc_devcheck.sh root@<mpc>:/tmp/ && ssh -t root@<mpc> sh /tmp/mpc_devcheck.sh [CHECKLIST]
# CHECKLIST: build (default: a test build's device run, device-run-test-build.md section 7), or a file of lines "id|what to do|what to
# expect|midi" (midi: capture Cadenza's notes during that check). q at a prompt ends early. ROOTS="<dir> ..." looks for the plugin
# folder elsewhere (for trying the script anywhere).
out=/tmp/mpc-devcheck.md
list=${1:-build}
roots=${ROOTS:-"/media/*/VST2?Plugins /sdcard/Synths"}

checks_build() {   # device-run-test-build.md sections 6 and 7: a test build's device run, after a wrapper or toolchain change
  echo "mark|Open GLOBAL; look at its title row and the tab bar|the mark reads CPG, the draft's version and the commit its release notes name, without DIAG; five tabs|"
  echo "new-instance|Add Cadenza to a new track; open GLOBAL|MIDI channels 1, 2 and 3; GATE 100 %|"
  echo "play|Load House 124 and play, PLAY open, for a minute (the probe listens to Cadenza's notes meanwhile)|it plays as before: chords on channel 1, bass on 2, melody on 3|midi"
  echo "preset-drawer|While it plays, open MPC's PRESET drawer|the drawer opens and stays open; its slide-in restarts at most once a bar, never on every beat|"
  echo "tiles|On CHORDS PHRASE, open a bar's editor; tap LOCK then UNLOCK three times in a row, then DONE; again with CANCEL|every tap acts: LOCK and UNLOCK alternate, DONE and CANCEL close the editor each time|"
  echo "init|Load INIT and play|chords, bass and melody sound on their tracks|"
  echo "save-reopen|Change something you can recognise (a chord picked on PHRASE), save the project, open it again|it reopens as saved: key, chords, sound|"
  echo "travel-out|Swap the official 0.28.1 back in (device-run-test-build.md section 4), restart, open the project you just saved|it opens and plays the same chords|"
  echo "travel-in|With the official build, save a project; swap the test build back in, restart, open it|it opens and plays as saved|"
  echo "other|Anything else you noticed|nothing differs from the previous build, but what the build is meant to change|"
}
steps=/tmp/mpc-devcheck.list
case "$list" in
  build) checks_build > "$steps" ;;
  *) [ -r "$list" ] || { echo "mpc_devcheck: no checklist '$list' (build or a file)" >&2; exit 1; }; grep -v '^#' "$list" > "$steps" ;;
esac
total=$(grep -c . "$steps")

# The installed Cadenza: folder, plugin.json version, the .so's md5
installed=""
for r in $roots; do
  d="$r/Cadenza - VST - Cadenza"
  [ -d "$d" ] || continue
  so=$(ls "$d"/*.so 2>/dev/null | head -n 1)
  ver=$(sed -n 's/.*"version" *: *"\([^"]*\)".*/\1/p' "$d/plugin.json" 2>/dev/null | head -n 1)
  installed="$installed${installed:+; }$d: ${so##*/} $(md5sum "$so" 2>/dev/null | cut -c1-12)..., plugin.json version ${ver:-?}"
done

set -f   # from here, no filename expansion: a note may hold * or ?
# midi: Cadenza's note-ons per channel over ten seconds, from its ALSA sequencer port (aseqdump, if the device has it)
midi() {
  command -v aseqdump >/dev/null 2>&1 || { echo "aseqdump not found: notes not captured"; return; }
  port=$(aseqdump -l 2>/dev/null | awk '/Cadenza/ { print $1; exit }')
  [ -n "$port" ] || { echo "no Cadenza port in aseqdump -l: notes not captured"; return; }
  aseqdump -p "$port" > /tmp/mpc-devcheck.midi 2>/dev/null & mp=$!
  sleep 10; kill "$mp" 2>/dev/null; wait "$mp" 2>/dev/null
  awk '/Note on/ && !/velocity 0([^0-9]|$)/ { for (i = 1; i < NF; i++) if ($i == "on") { c = $(i + 1); sub(",", "", c); n[c + 1]++; t++ } }
       END { if (!t) { print "no note from Cadenza in 10 s"; exit } s = ""; for (c = 1; c <= 16; c++) if (n[c]) s = s (s ? ", " : "") "ch " c ": " n[c]; print "notes in 10 s: " s }' /tmp/mpc-devcheck.midi
  rm -f /tmp/mpc-devcheck.midi
}

{
  echo
  echo "Device run, $(date -u +%Y-%m-%dT%H:%M:%SZ), kernel $(uname -r), checklist $list."
  echo "Installed: ${installed:-no Cadenza folder found under $roots}."
  echo
  echo "| # | Check | Result | Note |"
  echo "|---|---|---|---|"
} | tee -a "$out"
echo "mpc_devcheck: $total checks. At each, do it, then answer y (passed), n (failed) or s (skipped), a note after it if you like; q ends. Log: $out" >&2
n=0; passed=0; failed=0; skipped=0
exec 3< "$steps"
while IFS='|' read -r id what expect auto <&3; do
  [ -n "$id" ] || continue
  n=$((n + 1))
  printf '\n[%d/%d] %s\n  do:     %s\n  expect: %s\n' "$n" "$total" "$id" "$what" "$expect" >&2
  extra=""
  if [ "$auto" = midi ] && command -v aseqdump >/dev/null 2>&1; then
    printf '  Enter when it plays: the probe listens for ten seconds ' >&2
    IFS= read -r _ || break
    extra=$(midi); echo "  $extra" >&2
  elif [ "$auto" = midi ]; then
    echo "  (no aseqdump on this device, as on a stock MPC: judge it by ear)" >&2
  fi
  while :; do
    printf '  result (y / n / s, then a note if you like): ' >&2
    IFS= read -r ans || break 2
    set -- $ans
    case "$1" in
      y|Y) res=passed; passed=$((passed + 1)) ;;
      n|N) res="**failed**"; failed=$((failed + 1)) ;;
      s|S) res=skipped; skipped=$((skipped + 1)) ;;
      q|Q) break 2 ;;
      *) echo "  y, n or s first" >&2; continue ;;
    esac
    shift; note=$(echo "$*${extra:+${*:+; }$extra}" | tr '|' '/')
    echo "| $n | $id | $res | $note |" | tee -a "$out"
    break
  done
done
exec 3<&-
rm -f "$steps"
echo "$((passed + failed + skipped)) of $total checks answered: $passed passed, $failed failed, $skipped skipped." | tee -a "$out"
echo "mpc_devcheck: done; $out holds the table" >&2
