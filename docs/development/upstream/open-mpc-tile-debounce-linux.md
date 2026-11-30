<!--
Draft of a small pull request to open-mpc/mpc-vst-plugins, from liotier/mpc-vst-plugins branch tile-debounce-linux
(40771dd, 61d8ed1, on open-mpc main 86b2d60): the two optional follow-ups sd88me named when merging #1273 (2026-11-30).
In open-mpc's template. To be opened by the owner.
-->

**Title:** Wrapper: the Gen2 tile debounce on aarch64 Linux only; poc/wrapopts header

## What and why

The two optional follow-ups from the review of #1273:

1. **`TILE_DEBOUNCE_MS` on aarch64 Linux only** (`40771dd`). `defined(__aarch64__)` is also true for an Apple-silicon macOS
   build of `vst2_wrap.c`, a host test or a desktop build on a Mac, which would have taken Gen2's 150 ms tile debounce. The
   default is now 150 for `defined(__aarch64__) && defined(__linux__)` and 0 otherwise. `gen_vst.py`'s docstring and
   comment, `docs/PORTING.md` and a dated line in `docs/NOTES.md` say so.
2. **`poc/wrapopts`' header** (`61d8ed1`, comment only) no longer calls all five options opt-in: `ECHO_GUARD_POLLED_ONLY`
   is on by default since #1273, and the header says which four are set in `vst.json`.

## Checks
- [x] Offline first: `tools/test_port.sh` PASSED with `poc/wrapopts`, `poc/steptest` and `poc/selfset`. The default,
      preprocessed with clang for each target: 150 for aarch64 Linux, 0 for arm64 macOS, armv7 Linux, x86 Linux and x86
      macOS.
- [ ] Device-verified: offline only; no device behaviour changes (the MPC builds resolve as before).
- [ ] Catalog-conformant: not a port or a release.
- [ ] Catalog entry or skin: none.
- [ ] New catalog entry: none.
- [ ] Catalog PR: none.
- [x] Docs synced: `docs/NOTES.md` (dated, offline), `docs/PORTING.md`, `tools/gen_vst.py` docstring and comment, the
      wrapper's comments.
- [x] Repo stays device-generic.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01SiR8t8wwquqFGyk5vnvMbe
