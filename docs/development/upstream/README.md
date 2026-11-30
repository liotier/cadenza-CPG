# Upstream

Documents this project writes for other repositories, kept here so that they are reviewed in the open with the rest of
the work. Each is written in its destination's own format and conventions, and its relative links resolve there, not
here. Once a draft has been submitted, the submission is the reference and the draft leaves this folder; its last version
stays in the history, linked below.

## Drafts

| Document | For | Where it goes | Status |
|---|---|---|---|
| [cadenza-issue-plugin-path.md](cadenza-issue-plugin-path.md) | Cadenza ([Shrekage2024/cadenza-force](https://github.com/Shrekage2024/cadenza-force)) | not posted: its matter goes into the design note (O17) | on hold since 2026-11-26: the release's two packages name the plugin file differently, so saved states do not travel between them (lesson 16), but they are the README's two installation routes, which a user following it never mixes |
| [open-mpc-tile-debounce-linux.md](open-mpc-tile-debounce-linux.md) | the mpc-vst-plugins toolchain ([open-mpc/mpc-vst-plugins](https://github.com/open-mpc/mpc-vst-plugins)) | a pull request from [liotier/mpc-vst-plugins `tile-debounce-linux`](https://github.com/liotier/mpc-vst-plugins/tree/tile-debounce-linux), opened by the owner | drafted 2026-11-30: #1273's two optional follow-ups, the Gen2 tile debounce on aarch64 Linux only (an Apple-silicon Mac build no longer takes it) and `poc/wrapopts`' header |

The design note to Cadenza's author (milestone M2, offer A3 of [upstream-relations.md](../upstream-relations.md)) will
join this list.

## Submitted

| Submission | For | Outcome | The draft's last version |
|---|---|---|---|
| The CPG's [spec 18, row 4 the same in every key](https://github.com/liotier/AkaiMPC/blob/main/AkaiMPCChordProgressionGenerator/docs/improvements/18-row4-key-invariance.md) | the MPC Chord Progression Generator ([liotier/AkaiMPC](https://github.com/liotier/AkaiMPC)) | implemented there, 2026-11-24 (`a0a6bf6`, merged as `5f091e7`); the fork's submodule follows (spec 04, §8.4) | [cpg-18-row4-key-invariance.md](https://github.com/liotier/cadenza-CPG/blob/3c47cda/docs/development/upstream/cpg-18-row4-key-invariance.md) |
| [open-mpc/mpc-vst-plugins#1223](https://github.com/open-mpc/mpc-vst-plugins/pull/1223): the six wrapper commits of Cadenza's toolchain branch, credited to their author, with their docs | open-mpc | merged 2026-11-29, re-applied on current `main` as #1254 (`4232b77`); Cadenza's pin names it | [open-mpc-wrapper-options.md](https://github.com/liotier/cadenza-CPG/blob/6a213c2/docs/development/upstream/open-mpc-wrapper-options.md) |
| The answer to #1223's first review, posted by the owner | open-mpc | its patches carried by the pull request (`42161aa`) | [open-mpc-wrapper-options-review-1.md](https://github.com/liotier/cadenza-CPG/blob/dda0c73/docs/development/upstream/open-mpc-wrapper-options-review-1.md) |
| [open-mpc/mpc-vst-plugins#1273](https://github.com/open-mpc/mpc-vst-plugins/pull/1273): `ECHO_GUARD_POLLED_ONLY` as the default, unpolled tiles debounced on Gen2 only (`TILE_DEBOUNCE_MS`, its 150 ms flagged as provisional) | open-mpc | merged 2026-11-30 (`f094c7c`), the review asking two optional follow-ups (the draft above) | [open-mpc-echo-guard-default.md](https://github.com/liotier/cadenza-CPG/blob/99b1d35/docs/development/upstream/open-mpc-echo-guard-default.md) |
