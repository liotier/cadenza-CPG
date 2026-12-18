# Implementation strategy

Status: strategy, revision 2, after steps 0 to 2 (the [revision history](#revision-history) closes the document). It turns
the decisions of the [integration study](cpg-integration-study.md) (§10, decisions 1 to 21) into an order of work:
principles, infrastructure, budgets, main steps, milestones, the owner's pending decisions, next steps, risks. Each step
gets its own specification in `docs/development/specs/` before any code is written.

**The decisions waiting for the owner are listed in one place: [§8](#8-decisions-for-the-owner).**

## Contents

1. [Where the work stands](#1-where-the-work-stands)
2. [Principles](#2-principles)
3. [What steps 0 to 2 taught](#3-what-steps-0-to-2-taught)
4. [Workflow and infrastructure](#4-workflow-and-infrastructure)
5. [Budgets](#5-budgets)
6. [Main steps](#6-main-steps)
7. [Milestones](#7-milestones)
8. [Decisions for the owner](#8-decisions-for-the-owner)
9. [Next steps](#9-next-steps)
10. [Risks](#10-risks)
11. [Not scheduled](#11-not-scheduled)
12. [Before and after the first release](#12-before-and-after-the-first-release)

---

## 1. Where the work stands

| Step | State | Evidence |
|---|---|---|
| 0. Infrastructure | implemented; verified on the device (run 1, O1) | [spec 00](specs/00-infrastructure.md); CI run 1 green; the CI build byte-identical to the official 0.28.1 |
| 1. Key-aware spelling | implemented; verified on the device in F, A♭, D♭ and E♭ major (run 1, O1) | [spec 01](specs/01-key-aware-spelling.md); over the old binary budget (CI run 4), then decision 21 |
| 2. Chromatic chords through the progression path | implemented; on the device with run 1 (nothing on screen) | [spec 02](specs/02-chromatic-progression-path.md); CI run 3 green |
| Decision 21 | room in the binary: dead code dropped, budget 720 KB | test build 4 (commit `d9b619d`): 650 KB |
| 0a. Local tools | implemented | [spec 00, addendum A](specs/00-infrastructure.md#addendum-a-local-tools) |
| 3. The missing sonorities | implemented; heard on the device with step 5 | [spec 03](specs/03-missing-sonorities.md), §8: no pad, Classic chord or Scale Mode chord left that Cadenza cannot voice; parity unchanged; 0.28.1 opens every such state with its fallbacks |
| 4. The palette table | implemented; the CPG fix it found specified and implemented in the CPG, the submodule moved (O15); no chord category (O16) | [spec 04](specs/04-palette-table.md), §8: 184 palettes and 7 scale palettes, every chord exact, every root spelled as the CPG spells it in all twelve keys |
| 5. The part's palette | implemented: milestone M2, the engine complete | [spec 05](specs/05-part-palette.md), §8: load, clear, undo, save by value, the scale palette shown, the nearest palette; six loaded parts in 2.3 KB of state |

The draft release *Cadenza 0.28.1-cpg.1 (test build)* holds steps 0 to 5 and the collected binary; its device run passed on
2026-11-25 (O1), after one lesson about MPC's saved states (lesson 16). Steps 3 to 5 change nothing on screen and nothing in a state saved from the controls,
which cannot produce their values or load a palette yet.

## 2. Principles

1. **Specification before code.** Every step starts as a specification in the format the CPG's
   [improvement specifications](https://github.com/liotier/AkaiMPC/tree/main/AkaiMPCChordProgressionGenerator/docs/improvements)
   established: provenance, decisions, measurements, verification, implementation notes, status. The owner approves it
   before code begins; deviations found while building are recorded in its implementation notes.
2. **Engine before screens.** Each feature's engine part is built and tested offline first; its screen comes after, and is
   checked on the MPC One.
3. **Saved sound never moves.** The core parity hash ([tests/core_parity.sha256](../../tests/core_parity.sha256)) stays
   unchanged unless a step intends otherwise and says so; enumerations are appended, never renumbered; new behaviour takes
   a new identifier.
4. **Projects travel both ways.** A project saved by the fork opens in the official 0.28.1, its fork-only features
   degraded, never refused (decision 11). The fields an older build reads hold only values it can *use*, not merely
   parse: an old build checks some fields' ranges and trusts others (§3, lesson 8). The compatibility harness checks every
   step that touches the saved state.
5. **The CPG stays the source of truth.** Its code reaches Cadenza through the pinned submodule and a generator, never by
   hand (decisions 7 and 10); the generator refuses any chord it cannot represent exactly (decision 5).
6. **Small, separable steps.** Each step could be offered upstream on its own, as focused commits that can be
   cherry-picked.
7. **Budgets measured, not assumed.** Each specification starts from the last CI measurement, not from recorded notes;
   it estimates its own cost locally (the ARM cross-compiler, §4.6) before pushing, and CI's figure is the authority.
8. **Cadenza's way.** Harmony is sequenced inside Cadenza; no MIDI input (decision 20); everything happens on Cadenza's
   own screens.
9. **The author's tests are kept, not bypassed.** When a step changes behaviour that an existing check pins, the check is
   changed with a comment naming the specification, never deleted; the specification lists those checks.
10. **Interaction first** (decision 32). Screens are designed for the clearest interaction, with new views, icons and
   graphical elements where they help; their images are not a constraint, the device having shown that they cost it
   little (O10). The skin gauge stays as a tripwire against accidents, such as a large photograph. The budgets that guard
   responsiveness stay binding: MPC's UI thread, screen updates, the plugin's open time.

## 3. What steps 0 to 2 taught

| # | Lesson | Consequence, now practice |
|---|---|---|
| 1 | Recorded figures go stale: `vst/budget.json`'s notes said 666 KB and 78.8 MB; 0.28.1 measures 686 KB and 79.1 MB. The study's "22 KB of headroom" was 2.5 KB. | Principle 7: every specification starts from CI's last figures. |
| 2 | The binary budget bound first. Spelling alone cost about 4 KB on the device's build (690 KB against 688, CI run 4). Dropping the functions the plugin never calls freed about 40 KB (decision 21). | 70 KB of headroom now (§5); every step estimates its size before pushing. |
| 3 | Builds are reproducible: at the pinned toolchain, CI's binary was byte-identical to the official release. | An upstream merge can be verified the same way; since decision 21 the fork's own binary differs, but the same source still gives the same bytes. |
| 4 | 0.28.1's save, loaded and saved again, is not always the same bytes: a loop shortened after its drawn bars were filled saves the hidden bars once. | Round-trip tests compare chords and points and require the re-save to be a fixed point; the harness compares the official re-save with the fork's own. |
| 5 | The author's tests pin behaviour: steps 1 and 2 each moved three checks. | Principle 9. |
| 6 | One engine serves several front ends: some functions have no caller in the Force plugin (`seq_tweak_point_ok`, `theory_chord_card`) and serve the iOS app or the browser version. | Each specification lists its effects on other front ends, for the conversation with the author. With dead code dropped, an API's completeness no longer costs the plugin anything. |
| 7 | Names follow Cadenza's numerals, and `theory_numeral` preferred the flat of the degree above: D minor's major chord on F♯ read `Gb7`. Of the 2 804 Classic pads Cadenza can voice, 13 were spelled differently from the CPG in C (F♯→G♭ 5, D♯→E♭ 5, C♯→D♭ 3). | Fixed at the owner's request (O11; spec 01, addendum A): chromatic roots by the harmonic chromatic scale, leading-tone chords raised; no difference remains. A change to upstream's numerals, for the design note; step 4's report keeps measuring. |
| 8 | Old builds trust some fields: 0.28.1 decodes a Feel base code without checking its colour against the colour tables, and a change point's source is a `signed char` (127 at most). | Principle 4's "use, not parse"; step 3's save design follows from it. |
| 9 | This cloud session has no Docker daemon: the toolchain's scripts run only in CI. A native test runner and an ARM cross-compiler did the local work. | Step 0a commits both as tools (§4.6). |
| 10 | GitHub offers manual runs only for workflows on the default branch, and `main` holds upstream's tree. | Test builds start from a commit message marker (§4.4). |
| 11 | The CPU bench needs root SSH on the device (`tools/bench.sh`). I assumed the owner's MPC One had none; it has (owner, 2026-11-23). | The device bench and an MPC memory probe are possible: the CPU and skin budgets can be measured on the device, not only by offline proxies (§5). Ask before assuming what the owner's setup allows. |
| 12 | 30 Classic pads exist in Cadenza only as some scale's own chord (24 half-diminished sevenths, 3 minor-major sevenths, 3 minor sixths), not as chromatic chords. | Step 3's new qualities serve twice: the 134 Classic pads Cadenza cannot voice at all, and the palette table's storage independent of the scale (step 4). |
| 13 | The scale palettes of decision 18 (the CPG's Scale Mode) hold a chord the catalogue does not: the tonic's dominant 7sus4 with its fifth, in Minor, Dorian, Mixolydian and Phrygian. | A ninth sonority in step 3, as a colour; measure every source of data a step will use before specifying it. |

Step 3 added two:

| # | Lesson | Consequence, now practice |
|---|---|---|
| 14 | A range's probes include its colours: spec 03 foresaw the three source probes past `THEORY_SRC_MAX` and missed three at `COL_COUNT`, which became a valid colour. | When a range grows, search the tests for every bound of it, sources and colours alike, and list them in the specification before building. |
| 15 | A measuring tool changed with the thing it measures can change the measure. | The coverage tool's new lines were run on the previous enumeration first, reproducing its figures, before measuring the step. |
| 16 | MPC ties a saved plugin state to the plugin's file path (drive, folder, file name) and uid; the official release's two packages name the file differently (`cadenza.so`, `cadenza-arm32.so`), so their states do not travel between them. The packages are the README's two installation routes (3.9.1: an installer into `/sdcard/Synths`; 3.10.1: a folder in Akai's SDK format, which names the binary by architecture), and the owner's installation used the first's portable folder on 3.10.1. The compatibility harness, which tests the engine's text, cannot see this layer. | A device run installs the fork from the same package as the installation it is compared with; a refusal is read from the saved states' `<PLUGIN>` descriptions before any guess. |
| 17 | The MPC's BusyBox 1.36.1 is a trimmed build: the tab probe's first runs stopped on `head -3`, which it refuses (no `getconf` either); the script had been tried under dash only. | Scripts for the device are tried under BusyBox with only the applets the device lists (`busybox --list` there), and use POSIX forms (`awk 'NR <= 3'`, not `head -3`). |

## 4. Workflow and infrastructure

### 4.1 Specifications

One file per step, `docs/development/specs/NN-short-title.md`, listed in [specs/README.md](specs/README.md). Status:
draft → approved → implemented → verified on the device. Steps 3 to 5 are specified for approval; steps 6 onwards will be
specified after milestone M2 (§6.3).

Decision identifiers are global, so that no two decisions share a name: `SNN-Dk` is specification NN's decision k
(`S04-D3`), `S00-Ak` a decision of spec 00's addendum A; `On` is the owner's list in §8; *decision N* is the study's
[decision log](cpg-integration-study.md#10-decision-log); the CPG's own specifications are cited by name ("the CPG's spec
13, D1"). The fork's code comments cite them the same way.

Decisions put to the owner come with their dependencies: which decision another presupposes, which one's answer
informs another, and which are independent, so that they can be taken in a sensible order and none is taken on a
premise a pending one may overturn. A list of decisions given without that structure (as at the end of revision 2's
first presentation) reads as independent when it is not.

### 4.2 Branches

| Branch | Role |
|---|---|
| `main` | upstream's `56e95a0`, left as it is for now (decision 33): those interested in the development look for the branch |
| one Claude branch, at present `claude/gifted-carson-j102ab` | the development line: specifications, code, tests, CI |
| no release branches for now (decision 33) | the project is opportunistic while it settles: one development line, `main` left as it is; feature and release branches come when the project stabilises |

Upstream releases are fetched from [Shrekage2024/cadenza-force](https://github.com/Shrekage2024/cadenza-force) and merged
into the Claude branch. A new Claude session is told to continue on the existing Claude branch.

### 4.3 Tests

| Level | What | Where |
|---|---|---|
| Engine and plugin | [tests/run_tests.sh](../../tests/run_tests.sh), with each step's tests added to it | CI (Docker); locally with the native runner (§4.6) |
| Compatibility | [tests/compat/run.sh](../../tests/compat/run.sh): each scenario saved by the fork, loaded and saved by 0.28.1 (`56e95a0`), identical or as [expected.txt](../../tests/compat/expected.txt) pins | CI and locally |
| Generator | [tools/cpg/coverage.sh](../../tools/cpg/coverage.sh) now; the palette table's regeneration from step 4 | CI and locally (Node) |
| Device | screens, sound, timing on the MPC One, recorded as runs | the owner |

### 4.4 Continuous integration and builds

- [ci.yml](../../.github/workflows/ci.yml), on every push to the Claude branch and to `release/*`, and on pull requests
  to `main`: the toolchain's build with its budget check, the offline suite, the compatibility harness, the coverage
  check. About 13 minutes.
- [build.yml](../../.github/workflows/build.yml): a test build, as a **draft release only** (no run artifacts: anyone
  signed in can download those from a public repository). It runs on a push to the Claude branch whose head commit
  message holds `[test build]`, and on every push of a `release/*` branch.
- A draft is named by the version: test builds of one version replace each other's draft until a device run passes;
  then `versions.json` moves to the next version, so that the passed build's draft stays as it was (§4.5, decision 33).
- The toolchain: [.github/toolchain](../../.github/toolchain) names open-mpc's own repository, `main` at `4232b77`, which
  carries the wrapper options since the pull request was merged (O18, O20; [spec 00, addenda B and
  C](specs/00-infrastructure.md#addendum-c-the-toolchain-on-open-mpcs-main)). The pin moves deliberately, each move
  followed by CI and, when the wrapper changed, a device run.
- MPC OS 3.9.1 and earlier (decision 31): both packages are still built, as upstream builds them, but the fork's device
  runs are on 3.10.1 and nothing is added for the older route.

### 4.5 Versions and identity

Fork builds keep Cadenza's plugin identity (decision 11) and replace the official plugin on the device; `versions.json`
holds `0.28.1-cpg.N`, which names the zips, the drafts and the build's mark. `N` moves to `N + 1` after each device run
that passes (decision 33), in a commit of its own whose subject begins `Version 0.28.1-cpg.N+1:`; the passed build's draft
is thereby kept. The official release's zip is kept for restoring. Since 2026-11-24 every fork build carries
a mark on GLOBAL's title row, in magenta between the part's name and TEMPO: `CPG`, the version and the commit it was built
from, `+` when the tree differed from that commit (`vst/build.sh` passes it to `vst/make_skin.py`, which bakes it into the
page's artwork: no parameter, no code). The owner asked for it after the first device run, to see without doubt which build
runs; it is the fork's and stays out of any patch offered upstream.

### 4.6 Local tools (step 0a)

The toolchain's scripts need Docker, which a cloud session lacks. Two tools in `tools/dev/`
([spec 00, addendum A](specs/00-infrastructure.md#addendum-a-local-tools)): `native_tests.sh` runs `tests/run_tests.sh`'s
steps with the host's gcc, and `armsize.sh [REF]` builds the plugin with an ARM cross-compiler for the working tree and
a commit and prints the difference. Their figures guide; CI's decide, and CI's summary gives the binary's bytes and
headroom.

### 4.7 A web simulation (not pursued for now: O8b, 2026-11-25)

*The owner's decision (study, decision 28): the web build would be nice to have and its potential is kept, but with root
SSH on the MPC One, on-device testing is fast, and the device is where the trickiness lies. What follows is kept for when
it is taken up again.*

Upstream's browser version (cadenzajam.com/try, built from upstream commit `2b2862a` with the toolchain at `8fbeffc`)
runs the release's own engine and wrapper as a standalone WebAssembly module (`chordseq.wasm`: two imports, MIDI out and
a clock; fifteen `wh_*` exports) behind a small C host, `web/web_host.c`, built by `web/build.sh`; the page draws the
built skin (`TUI.json` and its images) with a renderer its comment calls not specific to Cadenza, and plays the lanes
with SoundFonts in an AudioWorklet. None of `web/`, `tests/web_*` or `tools/release_web.sh` is in the release export;
the page's JavaScript is readable on the site but carries no licence granting its use; `web_host.c` and `build.sh` are
not published.

**Can `web_host.c` be inferred from the calls to it?** Not entirely. Its interface is fully visible: the published page
names every function, its arguments and what it returns. Part of its behaviour can be inferred: the toolchain's wrapper
is open, the author's own test hosts (`tests/test_plugin.c`, the toolchain's `host_test.c`) imitate MPC's touches and
Q-Links, and the page shows when each call is made. One essential mechanism is not visible: in this export the engine
sends its MIDI only to an ALSA port it opens with `dlopen` (`engine.c`, `alsa_open`), and nothing in it reaches the
module's `host_midi` import, so the web build routes MIDI by a means the export does not show. A rewrite would design its
own and could match the published module only by testing against it, which means running code no licence grants us.
Route chosen by the owner, 2026-11-23 (§8.3, O8): ask the author for `web/`; the message was sent the same day (O9). A
rewrite or a page of our own only if the author declines (§8.2, O8b).

**Is the compiler a risk?** Measured, 2026-11-23: the published module was built with Emscripten in standalone mode (its
exports name it; its compiler records are stripped). With an unrelated C-to-wasm toolchain, Zig 0.17.1's clang and WASI
libc, the core parity trace compiled to wasm and run in Node gives the pinned hash, byte for byte; and the whole plugin,
engine and toolchain wrapper with `vst.json`'s defines, links needing one platform import, `clock_time_get`, the one the
published module also imports beside its own MIDI callback. The engine is written to compute the same on every target,
and the parity test proves it there. What a rewrite could get wrong is not the compiler but the host's imitation of MPC
in `web_host.c` (when texts are read, what a touch and a Q-Link send, which parameters are polled), and the published page
already encodes that behaviour on its side of the interface.

## 5. Budgets

| Budget | Limit | Now | Headroom | Checked by |
|---|---|---|---|---|
| Binary | 720 KB (decision 21) | 662 KB (CI run 34: the toolchain from open-mpc, whose per-parameter `automatable` field adds 8 KB of data; 654 KB after step 5) | about 58 KB | CI, every build |
| Skin images, decoded | 160 MB, a tripwire (decision 32) | 79.1 MB | 80.9 MB | CI, every build; on the device, the whole window holds at most 34 MB of MPC's memory, a shown page about 2.4 MB ([probe](device-memory-probe.md#4-results)) |
| Parameters | none set | 2 037 | n/a | each costs about 110 bytes of binary (0.22: 152 parameters, about 17 KB) and, when polled, audio-thread time |
| Audio p99, worst block | 49 %, 80 % | 24.2 %, 65.5 % (the last device bench, [vst/bench.txt](../../vst/bench.txt), the author's Force) | | `tools/bench.sh` over the owner's root SSH, on the MPC One |
| Screen updates | 80 a second | 71 a second at 160 BPM with FOLLOW on (the plugin test) | | offline |
| Saved state | 8 KB | about 1.6 KB for a six-part genre preset | | offline |

**Planned spending.** Step 3 about 2 to 4 KB of binary (measured: 3.3 KB of code); step 4's table 12 to 15 KB (measured: 16.1
KB, 13.1 KB once chords lost their category, decision 26; it joins the plugin when a screen calls the front end); step 5 about 2 to 4 KB (CI: 650 to 654 KB; the local estimate
said 1.4 KB, CI's compiler decides): some 25 KB of the 70, about 21 KB once phase B's first screen links the table. The screens of phase B cost parameters and images. The skin was the binding budget (0.9 MB
of headroom, where a new full-panel view has cost 1.6 MB or more) until the MPC One memory probe showed the device holding
the shown page only (about 2.4 MB) and Cadenza at most 34 MB in all; the gauge is now a tripwire at 160 MB (O10, decision
32), and phase B's screens are designed for interaction first (principle 10). What binds them is MPC's UI thread and the
screen updates; and parameters, which each cost binary and perhaps device memory (the probe's 17.6 MB with the window
closed).

## 6. Main steps

### 6.1 Overview

| Step | Content | Study | Depends on | Screens | Size | State |
|---|---|---|---|---|---|---|
| 0 | Infrastructure | | | no | M | implemented |
| 0a | Local tools: native runner, ARM size estimate | §4.6 | 0 | no | S | implemented |
| 1 | Key-aware chord spelling | avenue A | 0 | labels | S-M | implemented |
| 2 | Chromatic chords through the progression path | §6.2 | 0 | no | S-M | implemented |
| 3 | The missing sonorities: the catalogue's eight and Scale Mode's 7sus4 | avenue H | 2 | no | M | implemented |
| 4 | The palette table, generated from the CPG | avenues B, K | 0, 3 | no | M | implemented |
| 5 | The part's palette in the engine | §4.3, avenue D | 2, 4 | no | M | implemented |
| 5a | Live and preparation tabs | O21 | 0 | yes | M | specified, for approval (O22) |
| 6 | The palette browser | avenue C | 5 | yes | M-L | after M2 |
| 7 | The palette in the bar editor | avenue D | 5 | yes | M | after M2 |
| 8 | Live palette pads | avenue L | 5 | yes | M-L | after M2 |
| 9 | Turnarounds | avenue D | 5 | a control | M | after M2 |
| 10 | The palette walk | avenue E | 5 | a tile | M | after M2 |
| 11 | Pedal voicing, then Smooth+ | avenue F, §6.6 | 0 | a mode | S-M each | after M2 |
| 12 | ~~Genre crosswalk~~ | avenue G | | | | dropped (decision 24) |
| 13 | Heptatonic scales (optional) | avenue I | 3 | GLOBAL | M | after M2 |

### 6.2 Phase A: the engine

**Step 0a. Local tools.** The native runner and the ARM size estimate as committed tools; CI's summary gains the exact
binary size in bytes and the headroom. *Done when* both reproduce, locally, what CI reports for the current commit.

**Step 3. The missing sonorities** ([spec 03](specs/03-missing-sonorities.md)). Five chromatic qualities in a second
range of sources (52 to 111) and three colours outside the controls' set (quartal, seventh without fifth, 7sus4), each
saved exactly in new fields with a fallback older builds can use, chosen by one rule. *Done when* the coverage tool
reports no pad needing a new sonority, every Classic pad with a chromatic form (lesson 12) and every Scale Mode chord
voiced (lesson 13); the parity hash is unchanged; and 0.28.1 loads every such state with its fallbacks.

**Step 4. The palette table** ([spec 04](specs/04-palette-table.md)). A Node generator writing `src/cpg_palettes.c`,
linked by the plugin's front end only: per catalogue entry an identifier, genre, nickname, tonality, sixteen chords stored
independently of the scale, a starting order; a palette per Cadenza scale, relative to it; and a report comparing
Cadenza's spellings with the CPG's. *Done when* the generator is strict without exceptions, CI regenerates and compares,
every stored chord voices the CPG's pitch classes, and the binary stays within budget.

**Step 5. The part's palette** ([spec 05](specs/05-part-palette.md)). A palette per part, held by value in the core and
saved; loading a palette and its starting order in one undo step; in the front end, the scale palette shown for a part
without one and the nearest catalogue palette as a query, so the core never links the table. *Done when* the verbs, their
undo, the save and the compatibility harness pass, and the parity hash is unchanged for projects without palettes. The end of phase A, milestone M2: a design note to the author before any screen (study, §9).

### 6.3 Phases B to D: screens, performance, generation

Specified after M2, each from the budgets of §5 at that moment.

**Step 5a. Live and preparation tabs** ([spec 05a](specs/05a-live-and-preparation-tabs.md)). O21's answer: the views
used while playing stay on the first five tabs, one tap apart (PLAY, each lane's JAM and its CHORDS or BASS page,
GLOBAL), and each lane's preparation (PHRASE, its editors, the browsers) goes to a tab of its own after the fifth,
behind MPC's strip arrow. Front end and skin only: no change to the core or the saved state. It comes first in phase B
because steps 6 to 8 put their screens on these tabs. *Done when* every view sits on one tab, each tab's knobs turn what
it shows, a live tab switches within S05a-D5's target on the device, and the device run passes.

**Step 6. The palette browser.** The PROGRESSIONS browser reused: a genre selector in place of its static row labels, the
palettes filtered by the project scale's family (decision 6), sixteen tiles a page, DONE and CANCEL as today (study,
avenue C). Its view and tiles exist: no new image, few new parameters. *Done when* every genre and palette is reachable,
the skin gauge shows no new full-panel image, and the device run passes.

**Step 7. The palette in the bar editor.** A source toggle on the BORROW row, SCALE · BORROW · PALETTE, chords coloured by
spice and ranked by how smoothly they connect their neighbours (study, avenue D and §6.6). *Done when* palette chords can
be picked on any hit, mid-bar included, and the device run passes. Phase B ends with the first fork build worth playing
with.

**Step 8. Live palette pads.** A PALETTE view of sixteen pads with the PROGRESSIONS browser's behaviour for single chords:
each tap lands at SWITCH AT and holds until the next, KEEP captures the last loop's worth, CANCEL restores (decision 17).
The engine's new piece is a harmony queue that swaps all three lanes at one boundary. Probably a view of its own: the
first screen to need the skin decision (§8.2, O10). *Done when* taps land in time at every SWITCH AT setting and tempo, capture
writes exactly what sounded, and the device run passes.

**Step 9. Turnarounds.** Palette chords tagged by their function relative to the next phrase's first chord, ranked by the
relation's strength, then voice-leading distance, then a seed; a control choosing the family, plagal, dominant or
chromatic (study, avenue D). *Done when* the choice is deterministic and the device run passes.

**Step 10. The palette walk.** A seeded generator version beside `gen_progression_v2`, walking the part's palette by
common tones, voice-leading distance and root motion, starting on the tonic and leading home (study, avenue E). *Done
when* the same seed gives the same walk, locks are kept, and a tile starts it.

**Step 11. Pedal voicing, then Smooth+.** The CPG's Pedal treatment as an appended voicing mode; then Smooth+, adopted only
if it measures better than Smooth over the whole catalogue (study, avenue F, §6.6). Independent of the palettes: it can
move earlier if wanted.

**Step 12.** Dropped by decision 24 (O14): no genre crosswalk; the user chooses voicing and bass styles freely.

**Step 13 (optional). Heptatonic scales.** The twelve seven-note scales the CPG adds, each with its three borrowed chords,
and the GLOBAL selector to match (study, avenue I).

## 7. Milestones

| Milestone | After step | What it delivers |
|---|---|---|
| M1 | 1, and its device run | the first upstream offer, as two patches: dropping dead code from the ARM build, which frees about 40 KB, and the spelling, which needs about 4 KB; with a field report from the MPC One |
| M2 | 5 | the engine complete: palettes, chords on any root, the full vocabulary, all tested offline; a design note to the author |
| M3 | 7 | palettes usable on the MPC One: browser and bar editor |
| M4 | 9 | performance: live palette pads and turnarounds |
| M5 | 11 | generation and colour: the palette walk and the new voicings |

## 8. Decisions for the owner

Every decision only the owner can take, with what it rests on (a decision it presupposes) and what it informs (a decision
whose answer it changes), in two groups: those that can be taken now, and those waiting for a further step or event.
Nothing else is waiting for the owner. Numbers stay as first given, so references hold; taken decisions leave this list
for the record below it, and the ones concerning the integration as a whole go to the study's
[decision log](cpg-integration-study.md#10-decision-log).

### 8.1 Decidable now

| # | Decision | Options | Rests on | Informs | Needed before |
|---|---|---|---|---|---|
| O22 | Approve [specification 05a](specs/05a-live-and-preparation-tabs.md), live and preparation tabs: its §2.1, S05a-D1 to S05a-D6 (what is live, the links into preparation, where the browsers go, GLOBAL's place, a live tab's switch target, the preparation tabs' names) | proposed answers in the specification | O21 | the tab layout | implementing step 5a, then specs 06 and 07 |

### 8.2 Depend on a further step or event

| # | Decision | Waits for | Options then | Informs | Needed before |
|---|---|---|---|---|---|
| O3 | Send the author milestone M1 (offer A2 of [upstream-relations.md](upstream-relations.md#3-offers-to-the-author)): the dead-code patch (about 40 KB freed) and the spelling (about 4 KB) as a patch series, with a field report | the author's interest (the message offered them; no answer yet); O1 passed | send, hold | | nothing in the fork |
| O12 | Do the fallbacks of the new chords sound acceptable in the official 0.28.1? ([spec 03, §2.2](specs/03-missing-sonorities.md#22-for-the-owner-after-a-further-step)) | step 5's device run | accept, or amend a fallback | | nothing in the fork |
| O19 | A question to the author (offer A4 of [upstream-relations.md](upstream-relations.md#3-offers-to-the-author)): how the author would like to receive the work, and whether others may try the fork's builds meanwhile | milestone M3, when the fork has screens to show | ask, or not yet | | sharing any build with anyone: the licence permits it only with the author's agreement (upstream-relations.md, §2) |

### 8.3 Taken since the list was made

| # | Decision | Taken | Recorded in |
|---|---|---|---|
| O21 | Where preparation work goes: "Separate prep tabs", after the fifth, behind MPC's strip arrow, rather than second pages of the lane tabs. Measured beforehand on the MPC One ([device-tab-probe.md, §6.1](device-tab-probe.md#61-run-3-results)): a tab of live views only switches in 172 ms where a dense one takes 415; MPC builds only the page shown and pages its tab strip after five tabs. Specified as step 5a (O22) | 2026-12-18 | study, decision 34; [spec 05a](specs/05a-live-and-preparation-tabs.md) |
| O2 | No release branch for now: "Parties interested in development will know to look for a branch... No need to change Main yet. Let's continue with that single branch: later when the project stabilize, actual feature branches will be useful - but for now we are quite opportunistic. Do bump version in metadata and record version bumps in commits." The version moves after each passed device run, in a commit that says so | 2026-11-26 | study, decision 33; §4.2, §4.5 |
| O10 | The skin budget, after the memory probe: "we have been overly prudent with bitmaps. [...] whatever icons and graphical elements we add are none of that. So, let's prioritize optimizing for user interaction." The gauge goes to 160 MB as a tripwire against accidents ("wantonly plastering high definition images everywhere is a bad idea"); principle 10 | 2026-11-26 | study, decision 32; [device-memory-probe.md, §4](device-memory-probe.md#4-results); `vst/budget.json` |
| O20 | The six wrapper options offered to open-mpc: "Sure, @ Schrey" (the author mentioned), the text rearranged for open-mpc's maintainers at the owner's request, then submitted by the owner as [open-mpc/mpc-vst-plugins#1223](https://github.com/open-mpc/mpc-vst-plugins/pull/1223). After one review (a test port, the prefix as a string literal, the engine table's retry kept), merged on 2026-11-29, re-applied on current `main` as #1254 (`4232b77`); the pin now names open-mpc's `main` | 2026-11-26 | [open-mpc/mpc-vst-plugins#1223](https://github.com/open-mpc/mpc-vst-plugins/pull/1223); [upstream-relations.md](upstream-relations.md), B3 |
| O18 | The toolchain from its origin: the owner forked open-mpc's repository ([liotier/mpc-vst-plugins](https://github.com/liotier/mpc-vst-plugins)); its branch `cadenza/toolchain` holds open-mpc's `main` at `34b964c` plus the author's six wrapper commits, the same patch; `.github/toolchain` names it. Measured before the move: Cadenza builds (+8 KB of data, open-mpc's per-parameter `automatable` field) and the offline suite passes; CI run 34 green (662 KB); run 2 on the device passed, 2026-11-26 ([device-run-test-build.md, §6](device-run-test-build.md#6-run-2-the-toolchain-from-open-mpc)) | 2026-11-26 | [spec 00, addendum B](specs/00-infrastructure.md#addendum-b-the-toolchain-from-open-mpc); study, decision 30 |
| O17 | A1, the two packages naming the plugin file differently: "ok" to a paragraph in the design note, for the author's install notes, rather than an issue | 2026-11-26 | [upstream-relations.md, §3](upstream-relations.md#3-offers-to-the-author) |
| Decision 31 | MPC OS 3.9.1 and earlier kept but not catered for: nothing removed ("we remain upstream-friendly"), nothing added for them; the fork's device runs are on 3.10.1 | 2026-11-26 | study, decision 31 |
| Decisions 29 and 30 | Relations with upstream: "pursue dual goals: appealing to upstream, and also being prepared to pursue our own way if we do not get any answer" (29); then, the same day, the form: "for now we endeavour a gentle feature branch", and the toolchain taken from open-mpc, its origin, rather than from the author's branch, "to align on the actual origin and benefit from its improvements" (30). The plan: [upstream-relations.md](upstream-relations.md); O17 to O20 come from it. The same messages corrected the memory probe (the MPC One and the Force both have 2 GB) and set neutral pronouns in these documents | 2026-11-26 | study, decisions 29 and 30 |
| O3 (in part) | The author has not answered the owner's message (2026-11-23): "let's not let that slow us". Nothing waits for an answer; O3, the patches offered, stays open until one comes | 2026-11-25 | study, decision 27 |
| O8b | The web simulation: not pursued for now, its potential kept (nothing removed, §4.7 stays as written). With root SSH the owner tests on the MPC One quickly, and the device is where this project's difficulties have been (lesson 16): "it would be nice to have [...] but with SSH access I can test fairly rapidly on the device now, so web version wouldn't buy us more productivity" | 2026-11-25 | study, decision 28 |
| O1 | The device run of the draft (the checks of §9, item 1): **passed**. It loads, plays, spells in F, A♭, D♭ and E♭ major, saves and reloads, and states and projects travel both ways between it and the official 0.28.1, once both builds come from the same package; the first attempt mixed the release's two packages, which name the plugin file differently, and MPC ties a state to that path (lesson 16) | 2026-11-25 | [device-run-test-build.md, §5](device-run-test-build.md#5-results) |
| O4 | Step 0a, the local tools: S00-A1 (the native runner) and S00-A4 (the ARM size estimate), "as you see fit" | 2026-11-23 | [spec 00, addendum A](specs/00-infrastructure.md#addendum-a-local-tools) |
| O8 | The web simulation's route: ask the author for upstream's `web/` folder first | 2026-11-23 | §4.7 |
| O9 | The message to the author, introducing the fork and asking for `web/`: sent | 2026-11-23 | §4.7 |
| O5 | Step 3 approved: the new sonorities stay off every control (S03-D3), the fallbacks computed at save time (S03-D6; the answer ended on a colon, read as accepting them), the CPG's names (S03-D7) | 2026-11-23 | [spec 03, §2.1](specs/03-missing-sonorities.md#21-for-the-owner-decidable-now) |
| O6 | S04-D9 and S05-D4: a starting order is laid out by decision 4's rule ("the established common practices of competent composers"), one chord a bar, and loading writes it as Feel's presets do, the loop grown to fit. Specs 04 and 05 approved | 2026-11-23 | [spec 04, §2.1](specs/04-palette-table.md#21-for-the-owner-decidable-now), [spec 05, §2.1](specs/05-part-palette.md#21-for-the-owner-decidable-now) |
| O11 | The numerals that read D minor's F♯ major as `bIV`, `Gb7`: "fix it in the musically most correct way". Done in the fork: chromatic roots by the harmonic chromatic scale, leading-tone chords raised (S01-A1, S01-A2); upstream's numerals change, for the design note | 2026-11-23 | [spec 01, addendum A](specs/01-key-aware-spelling.md#addendum-a-chromatic-roots) |
| O14 | Step 12, the genre crosswalk: dropped. "No need to constrain the user: they'll choose coherent options, maybe, or they'll be free to get weird" | 2026-11-23 | study, decision 24 |
| O6, S04-D3 | The palette table takes the Classic style, its colours kept: "a solid foundation"; other styles' colourings ("jazzy frills") to be considered after a first version | 2026-11-23 | [spec 04, §2.1](specs/04-palette-table.md#21-for-the-owner-decidable-now) |
| O15 | The CPG's row 4 depends on the key (1 175 of 12 144 variants over its six styles): "clearly fix it in the CPG". Specified for its repository and implemented there as its spec 18 (`5f091e7`); the submodule moved, 11 palettes changed, and the generator stops on any palette that is not C's transposed | 2026-11-24 | [the CPG's spec 18](https://github.com/liotier/AkaiMPC/blob/main/AkaiMPCChordProgressionGenerator/docs/improvements/18-row4-key-invariance.md); study, decision 25 |
| O16 | Chord categories: "pads should not be categorized - only the palettes (and Cadenza's rhythms, independently) are categorized". The field is gone from the palette chord, the table and `.pl` | 2026-11-24 | [spec 04, §8.4](specs/04-palette-table.md#84-found-while-building-two-questions-for-the-owner-answered); study, decision 26 |
| O7 | Step 5's questions: a project keeps its palette by value (S05-D2); the genre presets get no palettes (S05-D9). Its approval follows step 4's, which it rests on | 2026-11-23 | [spec 05, §2.1](specs/05-part-palette.md#21-for-the-owner-decidable-now); study, decisions 22 and 23 |

## 9. Next steps

In order:

1. **Done (O1, passed 2026-11-25):** the device run of the draft *Cadenza 0.28.1-cpg.1 (test build)*. It holds steps 0 to 5 and the collected
   binary. Checks: the plugin loads from `VST2 Plugins` under MPC OS 3.10.1; INIT and House 124 play; a project saves and
   reopens, and opens again after the official 0.28.1 is restored; CHORDS, PHRASE, PLAY and GLOBAL read correctly in F,
   E♭, A♭ and D♭ major and C♯ and D♯ minor (PLAY's title: `Eb MAJOR`, `D# MINOR`). Steps 2 to 5 show nothing. The
   procedure, with the expected chord names: [device-run-test-build.md](device-run-test-build.md).
2. **It passed:** no release branch (O2, decision 33); `versions.json` moved to `0.28.1-cpg.2` after run 3 passed
   (2026-12-18); M1's offer (O3) waits for the author.
3. **Step 0a**: done (spec 00, addendum A); its tools serve every later step.
4. Steps 3 to 5 are implemented (specs 03 to 05, §8): milestone M2. The CPG's spec 18 (O15) is implemented and the
   submodule follows it.
5. ~~The web simulation~~: not pursued for now (O8b, study decision 28); testing is on the device, over root SSH.
6. **M2 is reached:** the MPC memory probe over root SSH (run 2026-11-26: the device does not bind the skin), the skin
   budget (O10, taken: a tripwire at 160 MB, interaction first), the design note to the author (specs 01 to
   05's "other front ends" sections hold its material), then specifications 06 and 07.
7. **Tab-switch latency** (principle 10): measured (runs 1 to 3 of [device-tab-probe.md](device-tab-probe.md)): MPC
   builds every view of a tab at a switch, shown or not, and only the page shown. O21 taken (separate preparation tabs);
   [spec 05a](specs/05a-live-and-preparation-tabs.md) for approval (O22), then step 5a, before specifications 06 and 07.
8. **Working with upstream** (decisions 29 to 31, [upstream-relations.md, §5](upstream-relations.md#5-order)): the
   README's notice (done on this branch); the toolchain from open-mpc (O18: the fork made, the branch pushed, the pin
   moved; CI green; run 2 on the device passed, [§6](device-run-test-build.md#6-run-2-the-toolchain-from-open-mpc)); then
   the six wrapper options offered to open-mpc (O20: merged, 2026-11-29; the pin on open-mpc's `main`); the design note (A3) with specifications 06 and 07, holding A1 (O17); the
   question at M3 (O19).

## 10. Risks

| Risk | Mitigation |
|---|---|
| Screens slow MPC's UI thread or the plugin's opening | the UI-thread, screen-update and open-time budgets stay binding (principle 10); the device bench and `tools/soak.sh` over root SSH at each step with screens; the skin gauge a tripwire at 160 MB (decision 32) |
| The binary budget runs out again | 70 KB of headroom after decision 21; each step estimated locally, measured in CI; further raises are the owner's |
| CPU costs invisible offline | the device bench over root SSH at each step with screens; offline, few polled parameters and the plugin test's screen-update count |
| A save-format change breaks projects in older builds | principle 4 (old fields hold usable values only); the harness at every step touching the state |
| Upstream releases reshape `seq_core` | small, local changes; upstream releases merged promptly; generated data kept apart from logic |
| Changes reach front ends the fork does not build | each specification lists them (lesson 6); the design note to the author |
| Faults visible only on the device | a device run per step with screens or timing; CI zips that install as they are |
| A CPG change breaks generation | the pinned submodule, bumped deliberately; the strict generator fails loudly |
| The licence | builds for testing only, the fork being personal; sharing only with the author's agreement (O19); the README's notice ([upstream-relations.md](upstream-relations.md), §2) |
| The toolchain moves under the fork | the pin moved deliberately, each move followed by CI and, when the wrapper changed, a device run (O18) |
| No answer from the author | nothing in the fork waits for one (decision 27) |
| Scope creep | each specification lists what it excludes; parked topics stay parked |

## 11. Not scheduled

Set aside by decision, or parked: parts to clips (parked, study §7); MIDI input and hardware pads (decision 20); the
genre crosswalk (decision 24); other CPG styles' colourings, to consider after a first version (S04-D3);
`.progression` import and export (decision 16); a C port of the palette builder (decision 18); Euclidean rhythms and
polymeter, the Chord Matcher (study, §7).

## 12. Before and after the first release

Found on the device and sorted by the owner, 2026-12-18 ("let's deliver a working version"; device run 3,
[device-run-test-build.md, §7](device-run-test-build.md#7-run-3-the-normal-build-on-open-mpcs-main)).

**Before the first release:**

| Improvement | What it is | Condition |
|---|---|---|
| The PRESET drawer's once-a-bar restart | MPC restarts the drawer's slide-in at each UpdateDisplay; the playhead tiles no longer ask for one (`ON_NO_UPDATE_PREFIX`), but the readouts that change at the bar line (PLAY's position, the playing chord) still do, once a bar: "ugly, but acceptable". Those readouts could report without a full UpdateDisplay, as the playhead does (pictures keyed on a value, or the same prefix) | only "if it has no side-effects elsewhere": every readout must still refresh, on every page, playing or stopped |

**After the first release:**

| Improvement | What it is |
|---|---|
| A **stutter** when a preset (Techno, House...) is picked while playing | short; the likeliest cause, unverified: the preset's load takes longer than an audio block while the wrapper runs one engine call at a time, so the audio thread waits. Not a priority: "a live session is meant to be tweaked inside a project, not by loading projects" |
| A **hiccup** when a saved project is loaded while playing | distinct from the stutter (the owner's words, kept apart on purpose); "a little hiccup, but went fine"; none when the official 0.28.1 loaded |
| Presets beside saved states | the owner's question: why keep Cadenza's presets (MPC's PRESET drawer: Init and the six genre presets, the list the plugin gives MPC, flat and of fixed length in VST2) apart from the states one saves, rather than one list with a submenu for each. To study: what "saved" covers, what the plugin can list |

---

## Revision history

- Revision 1 set the principles, the workflow and infrastructure, the fourteen main steps in four phases, the milestones
  and the risks, and adopted the owner's branch model.
- Revision 2, after steps 0 to 2: where the work stands (§1); thirteen lessons and the practice each led to (§3); CI, test
  builds and versions as built (§4.4, §4.5); local tools as step 0a (§4.6); a budgets table from CI's measurements, with
  the skin as the binding budget (§5); steps 3 to 5 restated from their revised specifications, and the budget each later
  screen is known to need (§6); M1 as two patches (§7); next steps in order (§8); risks for the skin, the CPU bench and
  other front ends (§9). Amended the same day: root SSH is available (lesson 11 corrected; the device bench and a memory
  probe become the measures of CPU and skin); decisions are put with their dependencies (§4.1); the web simulation the
  owner proposed, with what upstream's browser version is made of (§4.7, §8). Amended again: the owner's pending
  decisions gathered in one table with their dependencies (§8, O1 to O11), next steps renumbered (§9); whether
  `web_host.c` can be inferred from its calls (§4.7), and the route the owner chose. Then: the list split into decisions
  that can be taken now and those waiting for a further step or event (§8.1, §8.2), and the taken ones kept below them
  (§8.3: step 0a approved, the message to the author sent). Then: O5 to O7 name the questions of their specifications,
  whose decisions are split the same way (§2.1 decidable now, §2.2 after a further step, §2.3 following from
  decisions taken); the two deferred ones join §8.2 as O12 and O13; O1 postponed by the owner. Then the owner's answers:
  step 3 approved (O5), step 5's questions answered (O7; study, decisions 22 and 23), step 4's S04-D3 studied at the owner's request
  and the owner's question on S04-D9 answered (O6); O14 asks whether step 12 survives decision 23. Then: decision identifiers
  made global (§4.1), `S04-D3` for specification 04's decision 3, in every document and code comment. Then: S04-D3
  answered (Classic, its colours kept); O14 answered (step 12 dropped, study decision 24); S04-D9 shown to need no new
  mechanism, and S05-D4 found to be the same choice, both now O6; O13 merged into it. Then O6 answered: decision 4's
  rule, one chord a bar, the loop grown as Feel's presets grow it; specs 03 to 05 all approved. Then O11 answered:
  chromatic roots fixed (spec 01, addendum A); lesson 7 updated; only O1 remains decidable now. Then step 3 built:
  §1 and §6.1 updated, lessons 14 and 15, the budget after step 3 (§5), next steps (§9). Then step 4 built: O15 and O16,
  found in the CPG while building it, join §8.1. Then step 5 built: milestone M2 (§1, §6.1, §9). Then O15 and O16 answered
  (§8.3): the CPG fix specified for its repository (`upstream/`), chords without a category. Then the CPG's spec 18
  implemented there and the submodule moved (O15). Then the device run passed (O1, lesson 16); O2 decidable now. Then the
  owner's two decisions of 2026-11-25: the author's silence slows nothing (decision 27), the web simulation not pursued
  (O8b, decision 28); the memory probe for O10 prepared (`device-memory-probe.md`). Then decisions 29 and 30, working with
  upstream as a feature branch ([upstream-relations.md](upstream-relations.md)): O17 (A1 on hold) and O18 (the toolchain
  from open-mpc) decidable now, O19 at M3, O20 after O18; lesson 16 completed with the two installation routes. Then O17
  and O18 taken (A1 to the design note; the owner's fork of open-mpc, the pin moved), and decision 31 (MPC OS 3.9.1 kept,
  not catered for). Then run 2 passed on the device: O20 decidable now, then taken (the pull request submitted). Then the memory probe's
  first run: O10 decidable now, with the device's figures, then taken (decision 32: a tripwire at 160 MB, principle 10,
  interaction first). Then O2 taken: no release branch for now, `main` left as it is, the version bumped after each passed
  device run (decision 33); lesson 17 (BusyBox); the tab-switch probe and its diagnostic build. Then the open-mpc pull
  request merged (O20): the pin on open-mpc's `main`. Then the tab probe's runs 2 and 3 (O21 decidable), §12 (before and
  after the first release), and O21 taken: separate preparation tabs, step 5a and its specification (§6.1, §6.3), O22.
