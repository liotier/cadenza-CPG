<!--
Draft of a follow-up pull request to open-mpc/mpc-vst-plugins, from liotier/mpc-vst-plugins branch echo-guard-default
(f243894, 02f3bc0, b21c66c, on open-mpc main 4232b77), as the maintainer invited when merging #1223 ("a follow-up PR is welcome").
In open-mpc's template. To be opened by the owner. Revised 2026-11-29 at the owner's request: the tile debounce by
architecture (0 on Gen1, 150 ms on Gen2), the 150 ms margin flagged as provisional.
-->

**Title:** Wrapper: unpolled list tiles act at every touch by default, debounced on Gen2 only

## What and why

Follow-up to #1223 / #1254, as invited there. Today a list tile with `"poll": false` that never lights, a button drawn as
a tile, acts on its **first touch only**, on every device: MPC reads it back as 0 and sends 1 at each touch, and the
list-tile echo guard drops every 1 after the first until a poll resets it, which an unpolled tile never gets. In
`poc/wrapopts` (#1223), without `ECHO_GUARD_POLLED_ONLY`, one touch in three reached the engine.

This PR makes `ECHO_GUARD_POLLED_ONLY` the default. Taking unpolled tiles out of the echo guard has one side effect: the
guard was also absorbing, by accident, the second press of a tap that a Gen2 MPC delivers as two presses. The source is
this repository's [`docs/NOTES.md`](https://github.com/open-mpc/mpc-vst-plugins/blob/main/docs/NOTES.md), section
"2026-10-30: one tap on a drawn button arrives as two presses 30-140 ms apart": a user's trace on one Live III (MPC OS
3.9.1), with the plugin manager's trace and a polling recorder, of its drawn keys, search button, BACK, CLEAR, HIDE and
next-page arrow; eight presses, 30, 50, 90, 90, 100, 100, 110 and 140 ms apart, at 10 ms resolution. So an unpolled tile
is now **debounced, on Gen2 builds only**:

| Build | `TILE_DEBOUNCE_MS` | Why |
|---|---|---|
| armv7 (Gen1: Force, MPC One, Live, X) | 0 | no doubled press seen; every deliberate tap acts, no timing change |
| aarch64 (Gen2) | 150 | just above the longest doubled press in the Live III trace (140 ms) |

The first press always acts at once; only a repeat of the same tile within the window is dropped. People tap at 4 to 6 a
second at their fastest, 170 to 250 ms apart (the finger-tapping test of the Halstead battery,
[Tapping rate](https://en.wikipedia.org/wiki/Tapping_rate); computerised norms for 1 519 adults,
[PubMed 24175464](https://pubmed.ncbi.nlm.nih.gov/24175464/)), so a 150 ms window keeps nearly every deliberate tap (the
momentary params' 250 ms would not, which is why this PR does not reuse it).

**The 150 ms margin is provisional.** It rests on that single trace, and has three limits: eight samples from one device
and one plugin say little about how long the interval can get; at 10 ms resolution the logged 140 ms may be up to about
150, so the window covers the worst case observed with almost no margin; and the trace is of drawn buttons and keys, not
list tiles, which may not double at all. A doubled press later than 150 ms would still act twice; if list tiles do not
double, the window could go to 0 on Gen2 as well. It is one constant, `TILE_DEBOUNCE_MS`, for that reason. A Gen2 owner's
trace of a list tile would settle it.

What a port can set: `"defines": {"TILE_DEBOUNCE_MS": <ms>}` changes the window, `"debounce_ms"` on a tile overrides it
for that tile, `"ECHO_GUARD_POLLED_ONLY": 0` restores the old behaviour exactly (the guard on every tile, no tile
debounce). Polled tiles are unchanged: they keep the echo guard, which their `<key>_on` poll resets.

Commits: the wrapper and `gen_vst.py` change with `poc/wrapopts`' checks (`f243894`); the docs (`02f3bc0`); the trace's
source and limits stated wherever the 150 ms appears (`b21c66c`, comments and docs only).

## Checks
- [x] Offline first: `tools/test_port.sh` PASSED with `poc/wrapopts` (the option now by default, `TILE_DEBOUNCE_MS` set to
      Gen2's 150 so that the x86 test checks it: three touches 200 ms apart act three times, two presses 50 ms apart once;
      with `"ECHO_GUARD_POLLED_ONLY": 0` the first fails, with `"TILE_DEBOUNCE_MS": 0` the second), `poc/steptest`,
      `polltest`, `selfset`, `chunktest`, `songpos`, and Cadenza, whose own suite (5 240 checks, many tapping a tile twice
      in a row) passes without any opt-out. The default resolves to 150 for aarch64 and to 0 for armv7 and x86 (clang,
      preprocessed).
- [ ] Device-verified: offline only. The fix itself was verified on a Force (MPC OS 3.9.1) and an MPC One (MPC OS 3.10.1)
      as the opt-in option (#1223). Not verified: whether list tiles on a Gen2 see the doubled press as drawn buttons do,
      and how far apart; see "provisional" above.
- [ ] Catalog-conformant: not a port or a release.
- [ ] Catalog entry or skin: none.
- [ ] New catalog entry: none.
- [ ] Catalog PR: none.
- [x] Docs synced: `docs/PORTING.md` (the entry is no longer optional), `docs/NOTES.md` (dated, offline only, the margin
      flagged), `tools/gen_vst.py` docstring and comment, the skill's line, the wrapper's comments. README and
      `docs/COMPATIBILITY.md`: no docs needed. `vst3_wrap.c`: unchanged (MPC's VST2 host behaviour).
- [x] Repo stays device-generic.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01SiR8t8wwquqFGyk5vnvMbe
