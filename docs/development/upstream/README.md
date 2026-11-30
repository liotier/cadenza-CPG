# Upstream

Documents this project writes for other repositories, kept here so that they are reviewed in the open with the rest of
the work. Each is written in its destination's own format and conventions, and its relative links resolve there, not
here. Once a draft has been submitted, the submission is the reference and the draft leaves this folder; the table below
links each submission.

## Drafts

| Document | For | Where it goes | Status |
|---|---|---|---|
| [cadenza-issue-plugin-path.md](cadenza-issue-plugin-path.md) | Cadenza ([Shrekage2024/cadenza-force](https://github.com/Shrekage2024/cadenza-force)) | not posted: its matter goes into the design note (O17) | on hold since 2026-11-26: the release's two packages name the plugin file differently, so saved states do not travel between them (lesson 16), but they are the README's two installation routes, which a user following it never mixes |
| [open-mpc-tile-debounce-linux.md](open-mpc-tile-debounce-linux.md) | the mpc-vst-plugins toolchain ([open-mpc/mpc-vst-plugins](https://github.com/open-mpc/mpc-vst-plugins)) | a pull request from [liotier/mpc-vst-plugins `tile-debounce-linux`](https://github.com/liotier/mpc-vst-plugins/tree/tile-debounce-linux), opened by the owner | drafted 2026-11-30: #1273's two optional follow-ups, the Gen2 tile debounce on aarch64 Linux only (an Apple-silicon Mac build no longer takes it) and `poc/wrapopts`' header |

The design note to Cadenza's author (milestone M2, offer A3 of [upstream-relations.md](../upstream-relations.md)) will
join this list.

## Submitted

| Submission | For | Outcome |
|---|---|---|
| [liotier/AkaiMPC#100](https://github.com/liotier/AkaiMPC/pull/100): the CPG's [spec 18, row 4 the same in every key](https://github.com/liotier/AkaiMPC/blob/main/AkaiMPCChordProgressionGenerator/docs/improvements/18-row4-key-invariance.md) | the MPC Chord Progression Generator ([liotier/AkaiMPC](https://github.com/liotier/AkaiMPC)) | implemented and merged, 2026-11-24 (`a0a6bf6`, merged as `5f091e7`); the fork's submodule follows (spec 04, §8.4) |
| [open-mpc/mpc-vst-plugins#1223](https://github.com/open-mpc/mpc-vst-plugins/pull/1223): the six wrapper commits of Cadenza's toolchain branch, credited to their author, with their docs; the owner's answer to its first review is in its conversation | open-mpc ([open-mpc/mpc-vst-plugins](https://github.com/open-mpc/mpc-vst-plugins)) | merged 2026-11-29, re-applied on current `main` as [#1254](https://github.com/open-mpc/mpc-vst-plugins/pull/1254) (`4232b77`); Cadenza's pin names it |
| [open-mpc/mpc-vst-plugins#1273](https://github.com/open-mpc/mpc-vst-plugins/pull/1273): `ECHO_GUARD_POLLED_ONLY` as the default, unpolled tiles debounced on Gen2 only (`TILE_DEBOUNCE_MS`, its 150 ms flagged as provisional) | open-mpc | merged 2026-11-30 (`f094c7c`), the review asking two optional follow-ups (the draft above) |
