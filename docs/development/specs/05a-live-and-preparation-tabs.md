# 05a - Live and preparation tabs

| | |
|---|---|
| Status | draft, for approval (§2.1) |
| Type | screens: the skin (`vst/make_skin.py`) and the plugin's front end (`src/engine.c`); no change to the core or the save format |
| Size | M |
| Depends on | 00 |
| Blocks | 06 to 08: their screens go on the tabs this specification lays out |

## 1. Problem

Switching tabs in Cadenza takes MPC's UI thread long enough for a player to see it: 0.3 to 0.4 s on CHORDS, BASS and
MELODY, 0.1 s on PLAY and GLOBAL ([device-tab-probe.md](../device-tab-probe.md), §4). The probe's three runs on the MPC
One located the cost and the remedy:

- MPC builds every `when=` view of a tab at each switch, shown or not. Hidden views are the larger part of the cost,
  then the dot meters; the Q-Link map costs nothing (§5.1).
- MPC builds only the sub-page it shows. A tab carrying only BASS's live views, JAM and the BASS page (BLIVE), switches
  in 172 ms, against 415 ms for the whole BASS tab (§6.1).
- MPC's tab strip shows five tabs at a time and pages the rest behind a lateral arrow, natively (§6.1).

The owner's principle (2026-12-03): what is used live gathers in the main tabs, one tap apart; preparation work goes
elsewhere, a short step away, "but be careful what to move away: we don't want the user juggling with tabs to access a
much-needed function while playing live". Of the two ways measured, the owner chose separate preparation tabs after the
fifth, behind MPC's strip arrow (O21, 2026-12-18: "Separate prep tabs"), rather than second pages of the lane tabs.

This specification sorts every view into live or preparation, lays out the tabs, and states what the front end must do
so that a tab never depends on another one's state. The engine is never told which tab MPC shows (no host event is
known to say so, and the toolchain's notes record none), and that fact shapes most of §3.

## 2. Decisions

Approving this specification means answering §2.1. §2.2 waits for a later step, with a proposed answer meanwhile. §2.3
follows from decisions already taken or from the code, and needs no answer of its own. *Rests on*: what a decision
presupposes.

### 2.1 For the owner: decidable now

| # | Question | Proposed answer | Alternatives considered | Rests on |
|---|---|---|---|---|
| S05a-D1 | Which views are live and which are preparation? | **The table of §3.1.** Live: PLAY; each lane's JAM; the CHORDS and BASS pages (their steppers, OCTAVE, PEDAL, RESET KNOBS and knobs). Preparation: PHRASE and everything it opens (the bar editors, COPY TO..., the RHYTHMS browser, MELODY's ANSWER BLOCK), and the three browsers (S05a-D3). The rule behind it: **live is playing and turning what has been chosen; preparation is choosing among many and shaping bar by bar.** | the sound pages to preparation too, the live lane tabs holding JAM alone (cheaper, unmeasured; but the sound pages' knobs INVERSION, STRUM, PUSH, DYNAMICS, APPROACH, REGISTER and PEDAL are not on JAM, and they are gestures one makes while playing) | O21 |
| S05a-D2 | What do the live tabs' links into PHRASE do? Today the CHORDS and BASS pages' four bar cells, their EDIT BARS ON PHRASE cell and their centre open PHRASE or a bar's editor | **They become display only, and EDIT BARS ON PHRASE leaves the page.** A plugin cannot switch MPC's tab, so a link could only open something on a tab the user is not looking at. The bars and the centre keep showing what plays; the freed cell is room for later | a tap opens that bar's editor on the preparation tab, and the message line says where (*BAR 3 OPEN ON CHORDS PREP*): one tap kept, but it opens an editor out of sight, which pauses FOLLOW and is closed again by the next live action (§3.5) | S05a-D1 |
| S05a-D3 | Where do the PROGRESSIONS, VOICING and STYLE browsers go? | **To the preparation tabs.** Picking among 16 progressions, 52 voicings or 48 styles is choosing material; the ◀ ▶ steppers stay on the live pages for a quick change in time. The live tabs then hold exactly the set measured as BLIVE (172 ms); left there, the browsers would add views of unmeasured cost. On a live page, a tap on the field shows on the message line where to browse (*BROWSE ON CHORDS PREP*) | the browsers stay on the live tabs, one tap from their field as today, their cost measured in the first device run and the decision revisited if the target of S05a-D5 is missed | S05a-D1, S05a-D5 |
| S05a-D4 | Does GLOBAL stay the fifth tab? | **Yes, for now.** It is cheap (no views, about 0.1 s), it holds KEY, which a performer may change live, and the five tabs stay where 0.28.1's users find them. When step 8's PALETTE pads need a live tab, the fifth place goes to them and GLOBAL moves after the preparation tabs; step 8's specification decides | GLOBAL after the preparation tabs now, the fifth place left empty until step 8 (the strip's first window would then show CHORDS PREP as its fifth tab) | S05a-D1 |
| S05a-D5 | What switch time must a live tab meet? | **At most 200 ms of MPC's main thread, net of its idle rate, median of three switches from PLAY** (`tools/dev/mpc_tabprobe.sh`), BLIVE's 172 ms plus a margin. A preparation tab has no target; the probe records it | no target, the measurement only reported; a tighter one (175 ms) that would forbid adding anything to a live tab later | the probe's method (device-tab-probe.md, §2) |
| S05a-D6 | What are the preparation tabs called? | **CHORDS PREP, BASS PREP, MELODY PREP.** MPC names a tab after its first Q-Link page's title (device-tab-probe.md, §6), its strip is narrow (the toolchain's NOTES: keep names to one or two words), and *prep* is the word of the owner's principle | EDIT CHORDS and so on (but *edit* already names the bar editor); C PHRASE and so on (short, but cryptic) | S05a-D1 |

### 2.2 For the owner: after a further step

| # | Question | Waits for | Meanwhile |
|---|---|---|---|
| S05a-D7 | Where step 8's PALETTE pads go, and with them GLOBAL | step 8's specification | S05a-D4: GLOBAL fifth |

### 2.3 Following from decisions already taken or from the code

| # | Decision | Rationale | Rests on |
|---|---|---|---|
| S05a-D8 | **Eight tabs, in this order:** PLAY, CHORDS, BASS, MELODY, GLOBAL, CHORDS PREP, BASS PREP, MELODY PREP. | Live first, as MPC's first window shows five; each lane's preparation in the lanes' order. | O21, S05a-D4, S05a-D6 |
| S05a-D9 | **One preparation tab per lane,** not one for all three. | A tab costs all its views at each switch: one tab holding the three lanes' PHRASE pages would cost about three of today's dense tabs. | device-tab-probe.md, §5.1 |
| S05a-D10 | **No change to the core** (`src/seq_core.c`, `seq_t`) **nor to the saved state.** The split lives in the front end and the skin. | The core serves the author's other front ends (lesson 6); views are not saved (`src/engine.c`: "views are never saved"), so no state changes and the parity hash and the compatibility harness stay as they are. | principle 4, lesson 6 |
| S05a-D11 | **Each tab draws only its own views, on a view parameter of its own** (engine-set, appended to `params.json`). The core keeps its single user view and its one open transaction; the front end remembers each lane's last live view and last preparation view, shows each tab its own, and, when a set comes from a tab, gives the core that tab's view first. | MPC may show a tab whose views hang on a parameter another tab moved: a shared parameter would leave the CHORDS tab blank while the core's view is PHRASE. | the engine is not told the tab (§1) |
| S05a-D12 | **Each tab's Q-Links turn keys of its own.** The live tabs keep theirs (`k_s1..8`, `k_b1..8`, MELODY's `cx_3` and `k_j2..8`), following their own views (JAM, the lane's page) and no longer PHRASE; each preparation tab gets new keys, appended, following its views (PHRASE's knobs; on the VOICING browser, the voicing knobs, as the slots do today), except where an existing key already means the knob in every one of them (`cx_1`, `cx_2` and `cx_3`, each lane's COMPLEXITY on PHRASE). | A Q-Link's meaning cannot depend on the tab MPC shows, which the engine does not know; it can depend on the key. | S05a-D11 |
| S05a-D13 | **Leaving a tab's transaction keeps today's rule (ruling 24):** a set that acts, from any other tab, first closes the open browser, picker or editor as DONE. A live tab is another tab than its lane's preparation tab. | Today a tap on PLAY closes CHORDS's open editor as DONE; the same holds between CHORDS and CHORDS PREP. One transaction at a time is the core's. | S05a-D10 |
| S05a-D14 | **A live tab shows the playing bar while FOLLOW is on,** whatever its lane's preparation tab has paused (an open editor or browser, a paged strip). The pause and BACK TO PLAYING belong to the preparation tab. | A player looks at a live tab to see what plays. | S05a-D1 |
| S05a-D15 | **What every lane view has today stays on both of a lane's tabs:** the header (the lane's name, its page cells, the bar counter, the part cells) and KEYS, the 5-octave keyboard. | The part cells switch parts from any lane tab, as today; KEYS lights what plays live and what is picked in preparation. | |
| S05a-D16 | **PLAY and GLOBAL are unchanged.** | They have no hidden views (0.1 s a switch). | |

## 3. Specification

### 3.1 What each view is for, and where it goes

Views by their skin condition (`vst/make_skin.py`). The retired views `cview` Pick and Fix draw nothing and are left
out.

| Today's tab | View (condition) | What it does (MANUAL.md) | Goes to | Why |
|---|---|---|---|---|
| PLAY | none | parts, bars, steps, mutes, UNDO, six knobs (§7) | PLAY | made for playing |
| CHORDS | JAM (`cview:Jam`) | the 30 blocks, SWITCH AT, eight knobs (§11) | CHORDS | "made for playing" (§11) |
| CHORDS | the CHORDS page (`cview:Chords`; status row `cmode:Ideas`) | PROGRESSION and VOICING steppers, OCTAVE, RESET KNOBS, COMPLEXITY, COLOUR, INVERSION, SPREAD, STRUM, PUSH, GATE, DYNAMICS (§12) | CHORDS | turns what was chosen, in time |
| CHORDS | PROGRESSIONS browser (`cview:Progressions`) | 16 progressions in four rows, DONE, CANCEL (§12) | CHORDS PREP | choosing among many (S05a-D3) |
| CHORDS | VOICING browser (`cview:Voicing`) | 52 styles in 13 genres, DONE, CANCEL (§12) | CHORDS PREP | idem |
| CHORDS | PHRASE (`cview:Rhythm`; strip `cmode:Shape`) | the strip of bars, RHYTHM, LOCK WITH, ANTICIPATE, eight knobs (§14) | CHORDS PREP | "edit bar by bar" (§5) |
| CHORDS | bar editor, COPY TO..., RHYTHMS browser (`cview:Bar`, `Copy`, `Rhythms`) | hits, chords, octaves; copies; 24 rhythms (§14, §15) | CHORDS PREP | opened from PHRASE |
| BASS | JAM (`bview:Jam`) | as CHORDS's (§11) | BASS | made for playing |
| BASS | the BASS page (`bview:Bass`; status row `yview:Bass`) | STYLE stepper, PEDAL, OCTAVE, RESET KNOBS, COMPLEXITY, MOVEMENT, OCTAVES, APPROACH, REGISTER, PUSH, GATE, DYNAMICS (§13) | BASS | PEDAL and the knobs are gestures made while playing |
| BASS | STYLE browser (`bview:Style`) | 48 styles in 12 genres, DONE, CANCEL (§13) | BASS PREP | choosing among many (S05a-D3) |
| BASS | PHRASE, bar editor, COPY TO..., RHYTHMS browser (`bview:Rhythm`, `Bar`, `Copy`, `Rhythms`; strip `yview:Edit`, `Other`) | as CHORDS's, with the bass's piano and FOLLOW CHORD (§14, §15) | BASS PREP | bar by bar |
| MELODY | JAM (`mgroup:Jam`, `mview:Jam`) | the 30 melody blocks, eight knobs (§11) | MELODY | made for playing |
| MELODY | PHRASE (`mview:Phrase`; strip `mgroup:Phrase`) | FORM, ANSWER, ANSWER PLAYS, the strip, eight knobs (§16) | MELODY PREP | composing the call and answer |
| MELODY | ANSWER BLOCK, bar editor (`mview:Pick`, `Edit`) | 30 blocks; notes, rests, octaves (§17) | MELODY PREP | opened from PHRASE |
| GLOBAL | none | KEY, SCALE, LOOP and CHORD LENGTH, MIDI CHANNELS, FOLLOW, CHORDS SHOW, TEMPO (§8) | GLOBAL | S05a-D4 |

### 3.2 The tabs

| # | Tab | Pages (the header's cells) | Q-Links |
|---|---|---|---|
| 1 | PLAY | | as today |
| 2 | CHORDS | JAM · CHORDS | `k_s1..8`, following JAM or the CHORDS page |
| 3 | BASS | JAM · BASS | `k_b1..8`, following JAM or the BASS page |
| 4 | MELODY | JAM | `cx_3`, `k_j2..8`: JAM's |
| 5 | GLOBAL | | none, as today |
| 6 | CHORDS PREP | PHRASE · PROGRESSIONS · VOICING | `cx_1` and seven new keys: PHRASE's knobs; on VOICING, the voicing knobs |
| 7 | BASS PREP | PHRASE · STYLE | `cx_2` and seven new keys: PHRASE's knobs; on STYLE, the BASS page's |
| 8 | MELODY PREP | PHRASE | `cx_3` and seven new keys: MELODY PHRASE's knobs |

A preparation tab opens on PHRASE. Its header's title is the lane's name in the lane's colour, as today; the tab's name
in MPC's strip is its Q-Link page title (S05a-D6). On a browser, DONE and CANCEL go back to PHRASE. A browser's knobs
behave as today's (the VOICING browser's turn COLOUR to STRUM as a try).

### 3.3 Views and the core

The front end holds, per lane, the last live view (JAM or the lane's page) and the last preparation view (PHRASE, a
browser, the bar editor, COPY TO..., RHYTHMS, ANSWER BLOCK), and reports them on the tabs' own view parameters
(S05a-D11). Before a set from a key of one tab, it gives the core that tab's view (`seq_set_cview`, `seq_set_bview`,
MELODY's view), after ruling 24 has closed any open transaction of another tab. Which keys belong to which tab is
`vst/make_skin.py`'s key flags (`KEEP_*`), split per tab. A new instance or a project load opens every live tab on JAM
and every preparation tab on PHRASE, as today's views open on JAM (views are not saved).

### 3.4 Q-Links

The live tabs' keys stay, so a project saved with 0.28.1 keeps its Q-Link map on them; they no longer take PHRASE's
meanings. The preparation tabs' 21 new keys are appended, each with `dynamic_display` and
`dynamic_name` as the slots have, and routed to the handlers PHRASE's slots use today. The live slots' PHRASE branch
stays reachable for nothing: the slots' code is not trimmed in this step.

### 3.5 Links into preparation

S05a-D2 and S05a-D3: on the CHORDS and BASS pages the four bar cells and the centre stop acting on a tap; EDIT BARS ON
PHRASE (`cse_1`, `use_1` and its baked *ON PHRASE*) leaves the skin; a tap on the PROGRESSION, VOICING or STYLE field
sets the message line (*BROWSE ON CHORDS PREP*, *BROWSE ON BASS PREP*). The retired keys keep their slots in
`params.json` (append-only) and do nothing, as earlier retirements.

### 3.6 FOLLOW

S05a-D14: the live pages' readouts that show "the shown bar" (the CHORDS and BASS pages' centre) take the playing bar
while FOLLOW is on, even while the lane's preparation tab holds a pause; the header's FOLLOW line on a live tab reads
FOLLOW ON. With FOLLOW off, a live tab shows the bar PLAY picked, as today.

### 3.7 Documents

MANUAL.md (§6 the screen, §11 to §17, §18's knob table, §22's cheat sheet), the README's *The pages* and this branch's
section, in the same commit as the change (docs sync). The README's screenshots are the author's, of 0.26 on a Force;
the fork's own come with the device run (§7, point 5).

## 4. Measurements

From [device-tab-probe.md](../device-tab-probe.md), MPC One, MPC OS 3.10.1, main thread net of its idle rate:

| Switch | Median | Run |
|---|---|---|
| to BASS, every view | 390 to 415 ms | 2, 3 |
| to BLIVE: JAM, the BASS page, the header and KEYS (the live BASS tab of §3.2) | 172 ms | 3 |
| to BMAIN: the BASS page without JAM | 148 ms | 2 |
| to PLAY | 78 to 135 ms | 2, 3 |
| LIVE to PREP on one tab (nested pages, not taken) | 330 ms | 3 |

Expected, to be measured: the live CHORDS tab near BLIVE (its JAM and page are BASS's counterparts); the live MELODY tab
below it (JAM only); the preparation tabs near today's dense tabs or above (PHRASE and its views, plus the browsers).

The skin: the views move rather than copy; each new tab adds its own base images (the header, the panels, KEYS). The
diagnostic build's two extra BASS-sized tabs added 28 MB to the gauge (79 to 107 MB); three preparation tabs should add
less, well under the 160 MB tripwire (decision 32). The binary: 24 parameters (21 keys, three view parameters) and the
routing, a few KB against 58 KB of headroom.

## 5. Verification

**Offline:**

1. `tests/run_tests.sh` passes; the core parity hash and the compatibility harness are unchanged (S05a-D10).
2. `vst/make_skin.py` checks that every `when=` view sits on exactly one tab, that the tabs come in S05a-D8's order with
   S05a-D6's names, and that `params.json` only grew.
3. The front end's test (`tools/host_test` through `tools/test_port.sh`) sets keys of a live tab and of its preparation
   tab in turn and checks: each tab's view parameter keeps its own view; a live set closes an open editor as DONE; a
   preparation Q-Link key turns PHRASE's knob while the live slot of the same number turns JAM's.
4. The skin preview (`tools/studio.py preview`) of each of the eight tabs at each of its views: no empty main area, no
   view of another tab.

**On the device** (`tools/dev/mpc_devcheck.sh`, a checklist for this step; `tools/dev/mpc_tabprobe.sh`, a plan for the
eight tabs):

1. The eight tabs show, the strip's names legible; how many taps from MELODY PREP back to PLAY.
2. Each live tab switches within S05a-D5's target.
3. On each tab, the Force's knobs turn what the page shows: JAM's and the lane page's on the live tabs, PHRASE's on the
   preparation tabs, the voicing knobs on the VOICING browser.
4. A bar editor left open on CHORDS PREP, then a block tapped on CHORDS: the edit is kept (DONE) and CHORDS PREP shows
   PHRASE.
5. FOLLOW: a paged strip on BASS PREP, then BASS: its centre shows the playing bar.
6. A project saved with the previous build opens, and the reverse (nothing saved changed).

## 6. Out of scope

- Nested pages (O21's other option): not taken; the toolchain change they would need (mode images tagged by page) is
  not requested.
- Step 8's PALETTE view and GLOBAL's move (S05a-D7).
- Any redesign of the pages themselves: the views move as they are, apart from §3.5's cells.
- Trimming the slots' PHRASE code (§3.4).

## 7. Open points

1. **The strip's arrow:** whether `<` and `>` move by one tab or by five, hence how many taps lie between a preparation
   tab and PLAY (verification, device 1). If the way back proves long, the order of S05a-D8 may change.
2. **How many tabs MPC accepts:** seven worked (run 3); eight are untested.
3. **Idle cost:** whether MPC polls the parameters of tabs it does not show. The idle rate before and after this step
   answers it.
4. **Whether MPC remembers, per project, the tab a plugin was left on,** and what it shows when that tab no longer
   exists (a project saved on tab 5 or below is unaffected).
5. **The fork's screenshots:** taken on the MPC One with the toolchain's `tools/screenshot.sh --plugin`, for the
   README and the manual.

## 8. Implementation notes

To be written as the step is built. The diagnostic sets in `vst/make_skin.py` (`vst/diag_tabs`: BNODOT, BMAIN, BNOQ,
BLIVE, BPAGED) stay inert until then; this step removes them, and the tab probe's `copies` and `pages` plans give way to
a plan for the eight tabs.
