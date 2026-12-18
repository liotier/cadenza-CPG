#!/bin/sh
# The MPC tab-switch probe (docs/development/device-tab-probe.md), run ON the device as root over SSH. Read-only: it reads /proc and
# /var/tmp/filmstrips and writes nothing but its own log. It walks a plan of steps, each with its label and what to do: press Enter to
# start a step, do it on the MPC (switch the tab), wait until the page has drawn, press Enter to end it. An idle step times itself
# (touch nothing). Between start and end it measures the CPU time MPC's threads used (in ms, the main thread apart, and the three
# busiest threads by name) and what MPC added to its filmstrip cache (files, kB), as CSV on the terminal and appended to
# /tmp/mpc-tabprobe.csv. The wall time between the Enters is yours, not MPC's: read the CPU times.
# At the start prompt: Enter starts the step, s skips it, r measures the previous step again (label "<label>-again"), q ends.
#   scp tools/dev/mpc_tabprobe.sh root@<mpc>:/tmp/ && ssh -t root@<mpc> sh /tmp/mpc_tabprobe.sh [PLAN]
# PLAN: pages (default: the nested-pages diagnostic build, device-tab-probe.md section 6), copies (alias diag: BASS's three copies,
# section 5), tabs (each tab and BASS's views, section 3), or a file of lines "label|what to do|seconds", seconds only for an idle step.
# PID=<pid> probes another process (for trying the script anywhere: PID=$$ sh mpc_tabprobe.sh); FS=<dir> another cache folder.
out=/tmp/mpc-tabprobe.csv
fs=${FS:-/var/tmp/filmstrips}
plan=${1:-pages}
pid=${PID:-$(pidof MPC 2>/dev/null | cut -d' ' -f1)}
[ -n "$pid" ] && [ -r "/proc/$pid/stat" ] || { echo "mpc_tabprobe: no MPC process (pidof MPC); PID=<pid> to name one" >&2; exit 1; }
hz=$(getconf CLK_TCK 2>/dev/null || echo 100)   # BusyBox has no getconf: Linux reports these in 1/100 s (USER_HZ)
line() { echo "$1" | tee -a "$out"; }
# ticks FILE: utime + stime of a /proc stat file (the name in parentheses may hold spaces: fields counted after the last ')')
ticks() { awk '{ sub(/.*\) /, ""); print $12 + $13 }' "$1" 2>/dev/null; }
# threads: "tid ticks name" for every thread of the process
threads() {
  for t in /proc/$pid/task/*; do
    [ -r "$t/stat" ] || continue
    echo "${t##*/} $(ticks "$t/stat") $(tr ' ,' '__' < "$t/comm" 2>/dev/null)"
  done
}
# cache: "files kB" in the filmstrip cache
cache() { if [ -d "$fs" ]; then ls -l "$fs" 2>/dev/null | awk '/temp_/ { n++; b += $5 } END { printf "%d %d\n", n, b / 1024 }'; else echo "0 0"; fi; }
uptime_ms() { awk '{ printf "%d\n", $1 * 1000 }' /proc/uptime; }

# The plans: "label|what to do|seconds" (seconds: a self-timed idle step)
plan_diag() {   # device-tab-probe.md, section 5: BASS and its three diagnostic copies, three times, each from PLAY
  echo "idle|touch nothing|10"
  for k in 1 2 3; do
    for t in BASS BNODOT BMAIN BNOQ; do
      echo "to-$(echo "$t" | tr 'A-Z' 'a-z')-$k|tap $t|"
      echo "to-play|tap PLAY|"
    done
  done
  for k in 1 2; do
    echo "to-bass-c$k|tap BASS|"
    echo "close-on-bass-$k|close Cadenza's window|"
    echo "open-on-bass-$k|open it again through Program Edit (note which tab it opens on)|"
    echo "to-play|tap PLAY|"
  done
  echo "idle-2|touch nothing|10"
}
plan_pages() {   # device-tab-probe.md, section 6: BASS, BLIVE (its live views only) and BPAGED (LIVE and PREP sub-pages), each from PLAY
  echo "idle|touch nothing|10"
  for k in 1 2 3; do
    echo "to-bass-$k|tap BASS|"; echo "to-play|tap PLAY|"
    echo "to-blive-$k|tap BLIVE|"; echo "to-play|tap PLAY|"
    echo "to-bpaged-$k|tap LIVE, the last tab (BPAGED: MPC names a tab after its first page; it should open on LIVE)|"
    echo "to-prep-$k|go to its PREP page (MPC's arrow or the page's name)|"
    echo "to-live-$k|go back to its LIVE page|"
    echo "to-play|tap PLAY|"
  done
  echo "idle-2|touch nothing|10"
}
plan_tabs() {   # device-tab-probe.md, section 3: each tab, BASS again and its views, the window
  echo "idle|touch nothing|10"
  echo "to-chords|tap CHORDS|"; echo "to-bass|tap BASS|"; echo "to-melody|tap MELODY|"; echo "to-global|tap GLOBAL|"
  echo "to-play|tap PLAY|"; echo "to-bass-again|tap BASS|"
  echo "bass-phrase|on BASS, show its PHRASE view|"; echo "bass-jam|on BASS, show its JAM view|"
  echo "bass-bass|on BASS, show its BASS view|"; echo "to-play-2|tap PLAY|"
  echo "close|close Cadenza's window|"; echo "open|open it again|"
  echo "idle-2|touch nothing|10"
}
steps=/tmp/mpc-tabprobe.plan
case "$plan" in
  pages) plan_pages > "$steps" ;;
  copies|diag) plan_diag > "$steps" ;;
  tabs) plan_tabs > "$steps" ;;
  *) [ -r "$plan" ] || { echo "mpc_tabprobe: no plan '$plan' (pages, copies, tabs or a file)" >&2; exit 1; }; grep -v '^#' "$plan" > "$steps" ;;
esac
total=$(grep -c . "$steps")

# measure LABEL SECONDS: one step, from now; SECONDS empty: until Enter
measure() {
  t0=$(uptime_ms); m0=$(ticks /proc/$pid/task/$pid/stat); p0=$(ticks /proc/$pid/stat); set -- "$1" "$2" $(cache); c0=$3; k0=$4
  threads > /tmp/mpc-tabprobe.t0
  if [ -n "$2" ]; then
    printf '  measuring %s s, touch nothing... ' "$2" >&2; sleep "$2"; echo >&2
  else
    printf '  measuring: Enter when the page has drawn ' >&2
    IFS= read -r _ || return 1
  fi
  t1=$(uptime_ms); m1=$(ticks /proc/$pid/task/$pid/stat); p1=$(ticks /proc/$pid/stat); set -- "$1" "$2" $(cache); c1=$3; k1=$4
  threads > /tmp/mpc-tabprobe.t1
  top=$(awk -v hz="$hz" 'NR == FNR { a[$1] = $2; next } ($1 in a) { d = $2 - a[$1]; if (d > 0) printf "%d %s\n", d * 1000 / hz, $3 }' \
        /tmp/mpc-tabprobe.t0 /tmp/mpc-tabprobe.t1 | sort -rn | awk 'NR <= 3' | awk '{ printf "%s%s:%d", (NR > 1 ? " " : ""), $2, $1 }')
  line "$1,$((t1 - t0)),$(( (m1 - m0) * 1000 / hz )),$(( (p1 - p0) * 1000 / hz )),$top,$((c1 - c0)),$((k1 - k0))"
}

line "# $(date -u +%Y-%m-%dT%H:%M:%SZ) pid $pid ($(cat /proc/$pid/comm)), CLK_TCK $hz, kernel $(uname -r), plan $plan"
line "label,wall_ms,main_cpu_ms,mpc_cpu_ms,top_threads_ms,filmstrip_files_added,filmstrip_kb_added"
echo "mpc_tabprobe: $total steps. At each: Enter to start, do it, Enter when the page has drawn (s: skip, r: redo the previous, q: end). Log: $out" >&2
n=0; prev=""; prev_secs=""
exec 3< "$steps"
while IFS='|' read -r label what secs <&3; do
  [ -n "$label" ] || continue
  n=$((n + 1))
  while :; do
    if [ -n "$secs" ]; then
      printf '[%d/%d] %s: %s for %s s. Enter to start ' "$n" "$total" "$label" "$what" "$secs" >&2
    else
      printf '[%d/%d] %s: %s. Enter, then do it ' "$n" "$total" "$label" "$what" >&2
    fi
    IFS= read -r ans || break 2
    case "$ans" in
      q*) break 2 ;;
      s*) break ;;
      r*) if [ -n "$prev" ]; then echo "  again: $prev" >&2; measure "$prev-again" "$prev_secs" || break 2; else echo "  nothing to redo yet" >&2; fi ;;
      *) measure "$label" "$secs" || break 2; prev=$label; prev_secs=$secs; break ;;
    esac
  done
done
exec 3<&-
rm -f /tmp/mpc-tabprobe.t0 /tmp/mpc-tabprobe.t1 "$steps"
echo "mpc_tabprobe: done; $out holds the log" >&2
