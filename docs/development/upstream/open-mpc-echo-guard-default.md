<!--
Draft of a follow-up pull request to open-mpc/mpc-vst-plugins, from liotier/mpc-vst-plugins branch echo-guard-default
(5a4ee36, f5ba07d, on open-mpc main 4232b77), as the maintainer invited when merging #1223 ("a follow-up PR is welcome").
In open-mpc's template. To be opened by the owner.
-->

**Title:** Wrapper: unpolled list tiles act at every touch by default, debounced like momentary params

## What and why

Follow-up to #1223 / #1254, as invited there. Today a list tile with `"poll": false` that never lights, a button drawn as
a tile, acts on its **first touch only**, on every device: MPC reads it back as 0 and sends 1 at each touch, and the
list-tile echo guard drops every 1 after the first until a poll resets it, which an unpolled tile never gets. In
`poc/wrapopts` (#1223), without `ECHO_GUARD_POLLED_ONLY`, one touch in three reached the engine.

This PR makes `ECHO_GUARD_POLLED_ONLY` the default, with one addition. The echo guard was also absorbing, by accident, the
second press of a tap that a Gen2 MPC delivers as two presses 30 to 140 ms apart (NOTES, 2026-10-30, Live III; the
momentary params' debounce came from it). Taken out of the guard, an unpolled tile is therefore **debounced instead, as a
momentary param is**: `gen_vst.py` gives it `debounce_ms` 250 by default, and `set_param_now` ignores a second press
within that time.

The behaviour change, for existing ports:

- An unpolled tile that never lights now acts at every touch: the fix.
- A second touch of the same unpolled tile within 250 ms counts once, as for momentary params. A port that needs rapid
  repeats sets `"debounce_ms": 0` on those tiles. A test that taps the same tile twice in a row without waiting sees one
  action: Cadenza's own suite had 13 such checks fail until its 770 tiles got `"debounce_ms": 0`, the setting it already
  uses on its 21 momentary params.
- `"ECHO_GUARD_POLLED_ONLY": 0` restores the old behaviour exactly (the guard on every tile, no tile debounce).

Polled tiles are unchanged: they keep the echo guard, which their `<key>_on` poll resets.

Commits: the wrapper and `gen_vst.py` change with `poc/wrapopts`' checks (`5a4ee36`); the docs (`f5ba07d`).

## Checks
- [x] Offline first: `tools/test_port.sh` PASSED with `poc/wrapopts` (the option now by default: three touches 300 ms apart
      act three times, two presses 50 ms apart once; with `"ECHO_GUARD_POLLED_ONLY": 0` the first fails, with
      `"debounce_ms": 0` the second), `poc/steptest`, `polltest`, `selfset`, `chunktest`, `songpos`, and Cadenza.
- [ ] Device-verified: offline only. The fix itself was verified on a Force (MPC OS 3.9.1) and an MPC One (MPC OS 3.10.1)
      as the opt-in option (#1223). Not verified: that list tiles on a Gen2 see the doubled press as drawn buttons do; a
      Live III run would tell whether the tile debounce is needed there.
- [ ] Catalog-conformant: not a port or a release.
- [ ] Catalog entry or skin: none.
- [ ] New catalog entry: none.
- [ ] Catalog PR: none.
- [x] Docs synced: `docs/PORTING.md` (the entry is no longer optional), `docs/NOTES.md` (dated, offline only),
      `tools/gen_vst.py` docstring and comment, the skill's line, the wrapper's comments. README and
      `docs/COMPATIBILITY.md`: no docs needed. `vst3_wrap.c`: unchanged (MPC's VST2 host behaviour).
- [x] Repo stays device-generic.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01SiR8t8wwquqFGyk5vnvMbe
