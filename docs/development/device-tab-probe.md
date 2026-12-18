# MPC tab-switch probe

Status: procedure, 2026-11-26; run 1 on 2026-11-26 (§4); run 2, the diagnostic build, on 2026-12-03 (§5.1); run 3, nested pages, on 2026-12-18 (§6.1). The owner sees each tab draw after a switch, slowly enough to notice:
"not annoyingly so, but [...] lower latency could be useful". This probe measures, on the MPC One, what a switch costs
MPC and where, so that any change to the skin aims at the actual cost (strategy, principle 10: interaction first).

## 1. What may cost

What MPC does when a plugin page is shown is not documented; three costs are known or likely:

- **Filmstrips written out.** "Every time a plugin screen loads, MPC decodes its filmstrip images (knobs, sliders,
  `meter`s [...]) into `/var/tmp/filmstrips/temp_<hex>.img`, raw RGBA, and never deletes them while running"
  (open-mpc's [NOTES](https://github.com/open-mpc/mpc-vst-plugins/blob/main/docs/NOTES.md), "MPC's filmstrip cache fills
  internal storage over a session", MPC One, 2026-10-01). If that happens at every tab switch, and for every meter, MPC
  decodes and writes megabytes to its internal storage each time. Cadenza's test history records a "filmstrips" figure of
  about 239 MB in its soaks, steady while playing (its [tested.json](../../tested.json), 0.24.1 to 0.28.1), probably that
  cache's size (the soak script is not public).
- **Components built.** Each tab is a set of MPC components, those of its hidden views (`when=`) included, unless MPC
  builds only the shown view's. Cadenza's tabs are dense (from `vst/layout.conf`; meters are filmstrips, the dots of the
  strips and centres; knob strips have 128 frames):

  | Tab | Lines | Meters | Their strips, per component | Distinct strips | Knobs | Buttons | Lists | Readouts |
  |---|---|---|---|---|---|---|---|---|
  | PLAY | 29 | 0 | 0 | 0 | 6 | 0 | 8 | 3 |
  | CHORDS | 444 | 150 | 9.6 MB | 0.7 MB | 24 | 66 | 37 | 73 |
  | BASS | 577 | 226 | 35.2 MB | 1.1 MB | 24 | 90 | 36 | 99 |
  | MELODY | 371 | 160 | 20.6 MB | 0.3 MB | 16 | 49 | 24 | 35 |
  | GLOBAL | 27 | 0 | 0 | 0 | 0 | 0 | 8 | 2 |

  "Per component" counts each meter's strip at frames x width x height x 4 bytes, as if MPC decoded it once per meter;
  "distinct" counts each strip file once. Which of the two MPC does is one of the things the probe shows.
- **Images decoded.** Each view's background and mode images, about 1.6 to 2.4 MB decoded each (`vst/budget.json`'s
  history). The memory probe showed a shown page costing about 2.4 MB, decoded again at each showing
  ([device-memory-probe.md, §4](device-memory-probe.md#4-results)).

## 2. The probe

`tools/dev/mpc_tabprobe.sh`, run on the device as root. It reads `/proc` and the filmstrip cache's folder, and writes
only its own log, `/tmp/mpc-tabprobe.csv`. It carries its plan of steps (since 2026-12-03; before, each label was typed):
at each it shows the step's label and what to do. Press Enter, do the step on the MPC, wait until the page has drawn, and
press Enter again; an idle step times itself (touch nothing). Between start and end it records the CPU time of MPC's main
thread and of the whole process, the three busiest threads by name, and the files and kilobytes MPC added to the filmstrip
cache. The wall time between your two Enters is yours: read the CPU times. At the start prompt, `s` and Enter skips a
step, `r` and Enter measures the previous one again (as `<label>-again`, for a step that went wrong), `q` and Enter ends.

The plan is the probe's argument: `pages`, the default, is run 3's (§6); `copies` (or `diag`) is run 2's (§5); `tabs` is
run 1's (§3); a file of lines `label|what to do|seconds` (seconds only for an idle step) makes any other.

```bash
scp tools/dev/mpc_tabprobe.sh root@<mpc-ip>:/tmp/
```

```bash
ssh -t root@<mpc-ip> sh /tmp/mpc_tabprobe.sh
```

## 3. Steps

Cadenza loaded, its window open on PLAY, the transport **stopped** (playing adds the screen's own updates). The plan
`tabs` (`sh /tmp/mpc_tabprobe.sh tabs`) walks these steps:

| Label | Between the two Enters |
|---|---|
| `idle` | touch nothing: the baseline, ten seconds timed by the probe |
| `to-chords` | tap CHORDS |
| `to-bass` | tap BASS |
| `to-melody` | tap MELODY |
| `to-global` | tap GLOBAL |
| `to-play` | tap PLAY |
| `to-bass-again` | tap BASS again: a second visit, cached or not |
| `bass-phrase`, `bass-jam`, `bass-bass` | BASS's three views in turn: a view switch inside a tab |
| `to-play-2` | tap PLAY |
| `close`, `open` | close Cadenza's window; open it again |
| `idle-2` | touch nothing: ten seconds, timed by the probe |

The probe ends after the last step (or `q`). Send the terminal's output, or the file:

```bash
scp root@<mpc-ip>:/tmp/mpc-tabprobe.csv .
```

The filmstrip cache grows by what the probe reports. A reboot clears it; between reboots
`rm -f /var/tmp/filmstrips/temp_*.img` frees it safely when no plugin screen is loading (open-mpc's NOTES).

## 4. Results

**Run 1, 2026-11-26**, by the owner: MPC One, MPC OS 3.10.1, the owner's project, test build `180f02c`, transport stopped.
The log: [measurements/mpc-tabprobe-2026-11-26.csv](measurements/mpc-tabprobe-2026-11-26.csv) (the first two runs stopped
on BusyBox's `head`, lesson 17; their idle lines are kept). MPC's main thread uses 24.9 ms a second at rest (the three idle
lines, 69.8 s in all); each step's cost is its main-thread time less that rate over the step's wall time. The steps took
9 to 13 s each between the Enters, so each figure is uncertain by about 50 to 80 ms (the idle rate varied from 19 to
25 ms a second between runs).

| Step | Main thread, net | Tab's lines (`vst/layout.conf`) |
|---|---|---|
| `to-play` (from GLOBAL), `to-play-2` (from BASS) | 79, 123 ms | 29 |
| `to-global` | 101 ms | 27 |
| `to-chords` | 283 ms | 444 |
| `to-melody` | 337 ms | 371 |
| `to-bass`, `to-bass-again` | 426, 384 ms | 577 |
| `bass-phrase`, `bass-jam`, `bass-bass` (views inside BASS) | 260, 347, 245 ms | |
| `close`, `open` (the window, on PLAY) | 196, 210 ms | |

**What it shows.**

1. **No filmstrip is written at a switch**: the cache did not grow at any step, opening the window included. That suspect
   is cleared, provided the cache is still `/var/tmp/filmstrips` under MPC OS 3.10.1 (the probe counts nothing if the
   folder is missing; to check).
2. **A switch costs the main thread 0.1 s on the light tabs and 0.3 to 0.4 s on the dense ones**, in rough proportion to
   the tab's lines, hidden views included: on the order of 0.6 ms a line above about 80 ms. This is the delay the owner sees.
3. **A view switch inside BASS costs nearly as much as a tab switch** (0.25 to 0.35 s). Each view switch is a parameter
   with `refresh_display` (as are 2 008 of the 2 037 parameters), so MPC is asked to refresh the screen; but a refresh alone
   was measured at about 1.2 ms on the Force (`vst/budget.json`, `_screen_updates_per_s`). The cost is therefore in what
   the view change makes MPC show, hide and draw, not in the refresh request.
4. **The process totals are MPC's audio threads** (`Audio_Processing`, `AudioWorker0` and `2`), busy at the same rate at
   rest: they say nothing about the switch.

**Open questions**, for a second run: which components cost most (the BASS tab's 226 dot meters, its 90 buttons, its
hidden views); whether a switch also costs MPC's Q-Link work (each dense tab binds 16 to 24 knobs, PLAY 6); and the
owner's observation that opening Cadenza from MPC's main screen through Program Edit feels quicker than switching tabs
inside it.

How they will be read, and what each outcome would lead to:

- **Filmstrip files written at each switch**, in proportion to the meters (the "per component" column): MPC decodes and
  writes a strip per meter. Then fewer frames (the dots' strips have 36 to 73, the knobs' 128), fewer or smaller strips,
  and lit list tiles or pictures instead of meters where they can do the same, cut the switch's cost directly.
- **Main-thread time in proportion to the tab's lines**, hidden views included: MPC builds every view of a tab. Then the
  rarer views can move where they cost only when shown, and static elements can go into the background art.
- **Main-thread time in proportion to the shown view only**, and a view switch inside a tab as costly as a tab switch:
  the images and components of the view itself are the cost. Then the view's own density is the lever.
- **A second visit much cheaper than the first**: MPC caches, and only first visits matter.

## 5. Run 2: where BASS's cost goes (diagnostic build)

A diagnostic test build adds three copies of BASS after GLOBAL, each without one suspect (`vst/make_skin.py`, `diag_tabs`,
active only while a file `vst/diag_tabs` exists; the mark on GLOBAL ends in `DIAG`). Never a release: the next build
removes them.

| Tab | Lines | What it lacks |
|---|---|---|
| BASS | 577 | nothing: the reference |
| BNODOT | 351 | the 226 meters (the dots of the strips, the centre and the editor) |
| BMAIN | 116 | every view but the BASS view: only the lines with no `when=` and those of `bview:Bass` and `yview:Bass` |
| BNOQ | 577 | its Q-Links (`qlinks "BNOQ" = -`) |

Install it as in [device-run-test-build.md, §6](device-run-test-build.md#6-run-2-the-toolchain-from-open-mpc) (the armv7
zip's `portable` folder); GLOBAL's mark ends in `DIAG`. The extra tabs share BASS's parameters: what one shows, the others
show, and a tap on one acts on BASS. The skin gauge reads more than usual (each copy repeats BASS's mode images), which is
why this build's budget is raised for it alone.

Before starting: transport **stopped**; on BASS, its BASS view (as `bass-bass` in run 1), so that BMAIN shows what BASS
shows; then PLAY. Run the probe as `sh /tmp/mpc_tabprobe.sh copies`: that plan (then the default, `diag`) walks the 34
steps below, showing each. **Press the second Enter as soon as the page has drawn** (2 to 3 s): the shorter the step, the
less the idle background blurs it. Each switch starts from PLAY, so that the page left is always the same light one.

| The plan's steps, three times over | Between the two Enters |
|---|---|
| `idle` | (once, first) touch nothing: the probe times ten seconds itself |
| `to-bass-1`, `to-play` | tap BASS; then tap PLAY |
| `to-bnodot-1`, `to-play` | tap BNODOT; then PLAY |
| `to-bmain-1`, `to-play` | tap BMAIN; then PLAY |
| `to-bnoq-1`, `to-play` | tap BNOQ; then PLAY |
| the same with `-2`, then `-3` | |
| `to-bass-c1`, `close-on-bass-1`, `open-on-bass-1`, `to-play` | (twice) tap BASS; close Cadenza's window; open it again through Program Edit, as you did when it felt quicker (which tab does it open on ?); tap PLAY |
| `idle-2` | (once, last) touch nothing: ten seconds, timed by the probe |

How it will be read: BNODOT's saving over BASS is the meters' share, BMAIN's the hidden views', BNOQ's the Q-Links'; the
three need not add up. `open-on-bass` against `to-bass` says whether opening the window costs less than switching tabs.

### 5.1 Run 2 results

**2026-12-03**, by the owner: MPC One, MPC OS 3.10.1, the diagnostic build `fd4389c`, transport stopped. The log:
[measurements/mpc-tabprobe-2026-12-03.csv](measurements/mpc-tabprobe-2026-12-03.csv): one whole run of the plan (`diag`)
and the first switches of a partial one, both counted. MPC's main thread used 22.4 ms a second at rest (the session's
seven idle lines, 186.5 s); each step's cost is its main-thread time less that over its wall time. The owner redid
`to-bnodot-2` twice (`r`): the two redone measures are counted, the first set aside. No filmstrip was written at any step.

| Switch from PLAY to | Lines | Main thread, net: median (range), samples |
|---|---|---|
| BASS | 577 | 390 ms (351 to 602), 6 |
| BNODOT: BASS without its 226 meters | 351 | 242 ms (137 to 352), 5 |
| BMAIN: BASS's BASS view only | 116 | 148 ms (110 to 365), 4 |
| BNOQ: BASS without its Q-Links | 577 | 501 ms (369 to 611), 3 |
| PLAY (from each of the others) | 29 | 135 ms (32 to 163), 17 |
| Closing the window on BASS, then opening it again through Program Edit | | 394 ms and 461 ms, 2 each |

**What it shows.**

1. **The hidden views are the larger share.** BMAIN, which holds only what the BASS view shows, costs 148 ms, close to
   PLAY's 135: about 240 of BASS's 390 ms go to building views that are not shown. MPC builds every view of a tab at a
   switch, shown or not.
2. **The meters are the next share.** BNODOT, BASS without its dots, saves about 150 ms (0.6 to 0.7 ms a meter); most of
   BASS's meters are in its hidden views, so the two shares overlap and need not add up.
3. **Q-Links cost nothing measurable.** BNOQ is no cheaper than BASS (its three samples are, if anything, higher: noise).
4. **About 130 ms is the floor of any switch.** PLAY, with 29 lines, and BMAIN, with 116, cost about the same.
5. **Opening the window on BASS costs the main thread no less than switching to BASS** (461 against 390 ms). If it feels
   quicker, it is in how the screen appears, not in MPC's work; which tab the window opened on was not recorded.

**Where that leaves the remedy** (principle 10): the lever is what each tab carries in views it does not show, then its
meters. A tab whose rarer views (browsers, the bar editor, COPY TO...) lived elsewhere would switch in about 150 ms
instead of 400; fewer or lighter dot meters would save up to 150 ms more. Both are design choices for the owner (strategy,
§8), not fixes: they change where things are on screen.

## 6. Run 3: MPC's nested pages for live and preparation work

The owner's proposal (O21, 2026-12-03): keep in the main tabs what is played live, and put preparation work a short
step away, so that moving between live pages is always one tap. MPC has a mechanism for it, nested pages: a tab can hold
several sub-pages, each with its own Q-Links, moved between by MPC's own navigation (arrows or dots in its tab strip). In
the skin file each sub-page is a separate component tree, so MPC may build only the one shown; unknown, as is whether
per-page content (the toolchain's `banks=`) works on a device: open-mpc has tried it offline only.

A diagnostic test build, version `0.28.1-cpg.1-diag` (its own draft, so `0.28.1-cpg.1`'s normal draft stays for the
device run of [device-run-test-build.md, §7](device-run-test-build.md#7-run-3-the-normal-build-on-open-mpcs-main)), adds two tabs after GLOBAL
(`vst/diag_tabs` holding `pages`):

| Tab | Lines | What it is |
|---|---|---|
| BASS | 577 | the reference |
| BLIVE | 183 | BASS's live views only: the lines with no `when=`, and those of the BASS view (`bview:Bass`, `yview:Bass`) and of JAM (`bview:Jam`) |
| BPAGED | 578 | all of BASS on two sub-pages: LIVE (those live views, 145 lines) and PREP (every other view, 394 lines), the 38 lines common to both. **On the MPC it is the last tab, named LIVE**: MPC names a tab after its first Q-Link page (the skin's `tabName` is the page's title), so BPAGED never shows; found 2026-12-18 when the owner looked for it |

Install it as before (the armv7 zip's `portable` folder); GLOBAL's mark ends in `DIAG`. Before starting: transport
**stopped**; on BASS, its BASS view; then PLAY. Run `sh /tmp/mpc_tabprobe.sh` (its default plan, `pages`): idle, then
three times over: PLAY to BASS, to BLIVE, to BPAGED, BPAGED's PREP page and back to LIVE, each from PLAY; idle again.

Worth noting besides the figures (a photograph will do): how MPC's tab strip shows seven tabs, and how it shows BPAGED's
two sub-pages (names, arrows, dots), and whether each sub-page shows what it should (LIVE: the BASS view; PREP: the
common header only, until a preparation view is chosen).

How it will be read:

- **BPAGED's LIVE page costs about what BLIVE does** (about 0.18 s, against BASS's 0.39): MPC builds only the sub-page
  shown, and nested pages can carry the preparation work at no cost to the live page.
- **BPAGED's LIVE page costs about what BASS does**: MPC builds all of a tab's sub-pages; the preparation work must go to
  tabs of its own.
- **The arrow to PREP** gives the cost of reaching preparation work: a sub-page switch.

### 6.1 Run 3 results

**2026-12-18**, by the owner: MPC One, MPC OS 3.10.1, the diagnostic build `7cf2135`, transport stopped. The log:
[measurements/mpc-tabprobe-2026-12-18.csv](measurements/mpc-tabprobe-2026-12-18.csv). Counted: the whole run (16:16), its
first visit to LIVE set aside (the owner toggled back and forth with PREP); the two partial runs before it are kept in the
log but not counted. MPC's main thread used 26.2 ms a second at rest (that run's two idle lines). No filmstrip written.

| Switch | Main thread, net: median (samples) |
|---|---|
| PLAY to BASS | 415 ms (3) |
| PLAY to BLIVE: BASS's live views only | 172 ms (3) |
| PLAY to the tab LIVE: BPAGED's first page | 174 ms (2) |
| LIVE to PREP: the page toggle | 330 ms (3) |
| PREP back to LIVE | 237 ms (3) |
| back to PLAY | 78 ms (9) |

The owner's photographs (three, not committed): BLIVE showing the BASS view complete; the PLAY screen; BPAGED's PREP page.

**What it shows.**

1. **MPC builds only the page shown.** BPAGED's LIVE page switches as fast as BLIVE, which has no preparation views at all:
   174 against 172 ms, where BASS takes 415. Work kept on a tab's other page costs its first page nothing.
2. **MPC's tab strip pages itself.** It shows five tabs at a time: with seven, PLAY's screen reads PLAY, CHORDS, BASS,
   MELODY, GLOBAL and an arrow `>`; BLIVE's reads `<`, BASS, MELODY, GLOBAL, BLIVE, LIVE. Tabs past the fifth sit behind a
   small lateral arrow: the owner's proposal for preparation work, given natively.
3. **A paged tab shows dots for its pages and toggles between them**, and is named after its first page (§6).
4. **Per-page content works for controls, not for a view's baked image.** On PREP, every control of the BASS view is
   gone (the STYLE, PEDAL and OCTAVE cells, the knobs, the bar cells), so `banks=` works on the device; but the view's
   baked frame and labels are still there, as empty boxes. The toolchain keys a `when=` view's baked image by its view
   only (`tools/shadow_skin.py`: a widget with both `when=` and `banks=` goes into the view's image, which is not tagged
   with the page), so it shows on every page of the tab. The preparation views did not show because BASS's view
   selector stood on its BASS view (and their selectors sit in it): a flaw of this diagnostic layout, not of nested
   pages.

**For O21** (strategy, §8; taken 2026-12-18, the first: "Separate prep tabs", specified as
[spec 05a](specs/05a-live-and-preparation-tabs.md)): two native ways to keep preparation work off the live tabs, both measured:

- **Preparation tabs after the fifth**, behind MPC's own strip arrow. Each costs only its own views when shown; the live
  tabs carry only live views (about 0.17 s a switch instead of 0.3 to 0.4); no toolchain change.
- **Each lane's preparation on a second page of its tab** (BASS and BASS EDIT, say), toggled in place: locality, but a
  toggle costs about 0.3 s, the pages are named by their titles, and a view's baked image would show on both pages until
  the toolchain tags it with its page (a small open-mpc change).

