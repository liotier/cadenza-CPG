# Upstream

Documents this project writes for other repositories, kept here so that they are reviewed in the open with the rest of
the work. Each is written in its destination's own format and conventions, and its relative links resolve there, not
here.

| Document | For | Where it goes | Status |
|---|---|---|---|
| [cpg-18-row4-key-invariance.md](cpg-18-row4-key-invariance.md) | the MPC Chord Progression Generator ([liotier/AkaiMPC](https://github.com/liotier/AkaiMPC)) | `AkaiMPCChordProgressionGenerator/docs/improvements/18-row4-key-invariance.md` | implemented in the CPG, 2026-11-24 (`a0a6bf6`, merged as `5f091e7`); the CPG's copy, with its implementation notes, is the reference; this one is the proposal as sent. The fork's submodule follows (spec 04, §8.4) |

| [cadenza-issue-plugin-path.md](cadenza-issue-plugin-path.md) | Cadenza ([Shrekage2024/cadenza-force](https://github.com/Shrekage2024/cadenza-force)) | a new issue, posted by the owner | drafted, 2026-11-26, then put on hold: the release's two packages name the plugin file differently, so saved states do not travel between them (lesson 16), but they are the README's two installation routes, which a user following it never mixes (O17) |
| [open-mpc-wrapper-options.md](open-mpc-wrapper-options.md) | the mpc-vst-plugins toolchain ([open-mpc/mpc-vst-plugins](https://github.com/open-mpc/mpc-vst-plugins)) | a pull request from [liotier/mpc-vst-plugins `wrapper-options`](https://github.com/liotier/mpc-vst-plugins/tree/wrapper-options) | merged 2026-11-29 (re-applied on current `main` as #1254, `4232b77`); submitted by the owner, 2026-11-26, as [open-mpc/mpc-vst-plugins#1223](https://github.com/open-mpc/mpc-vst-plugins/pull/1223): the six wrapper commits of Cadenza's toolchain branch, credited to their author, with the documentation open-mpc asks for (O20) |
| [open-mpc-wrapper-options-review-1.md](open-mpc-wrapper-options-review-1.md) | the same pull request | a comment on it, posted by the owner | posted by the owner, 2026-11-27: the answer to the first review (changes requested); its patches are on the pull request since `cadenza/toolchain` was fast-forwarded to `wrapper-options` (`42161aa`): the missing commits, a test port, the prefix as a string literal, the 44.1 kHz comment, the engine table's retry kept |
| [open-mpc-echo-guard-default.md](open-mpc-echo-guard-default.md) | the mpc-vst-plugins toolchain | a pull request from [liotier/mpc-vst-plugins `echo-guard-default`](https://github.com/liotier/mpc-vst-plugins/tree/echo-guard-default), opened by the owner | opened by the owner as [open-mpc/mpc-vst-plugins#1273](https://github.com/open-mpc/mpc-vst-plugins/pull/1273), 2026-11-30 (with `main` merged into the branch, cleanly: the wrapper and tests unchanged by it, `poc/wrapopts` and `poc/steptest` passing); drafted 2026-11-29, revised the same day at the owner's request: `ECHO_GUARD_POLLED_ONLY` as the default, unpolled tiles debounced on Gen2 only (`TILE_DEBOUNCE_MS`: 0 on armv7, 150 ms on aarch64, a margin from one Live III trace, flagged as provisional). Cadenza (armv7) needs no opt-out: its suite passes as it is |

The design note to Cadenza's author (milestone M2, offer A3 of [upstream-relations.md](../upstream-relations.md)) will
join this list.
