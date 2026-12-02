# Local-model guidance reference

## Source

External testing of HDAE with a local open-weight reasoning model
(`Qwen3.8-27B Q8_0` via `llama.cpp` + Codex CLI) across HDAE `v0.1.1`
(`40cd3cf`) and `main` (`d2032a5`), following maintainer feedback that
non-GPT agents may need tuned guidance.

## Goal

Document the runtime guardrails and human-direction adjustments needed to run
HDAE reliably on local and non-GPT models, without altering gate semantics,
installer behavior, or the hosted Codex/GPT default workflow.

## Approved scope

- Add an optional reference document,
  `skills/hdae-development/references/local-models.md`, covering runtime
  guardrails (reasoning budget, output cap, mid-conversation system-message
  chat templates, reasoning preservation, intent-only turns) and observed
  27B-model behavior on `v0.1.1` vs `main` (`d2032a5`).
- Add one sentence in `skills/hdae-development/SKILL.md` linking the optional
  reference when running on local or non-GPT models.
- Synchronize `.hdae/skills/` and `.hdae/manifest` with the canonical `skills/`
  tree.
- Record this gate in `hdae/gates-todo/13-local-model-guidance/GATE.md` for
  maintainer checkpoint review.

## Non-goals

- No changes to HDAE gate semantics, lifecycle rules, or acceptance standards.
- No changes to `install.sh`, `Makefile`, or existing tests.
- No changes to the hosted Codex/GPT execution path.
- No runtime-specific wrapper scripts or vendor lock-in.

## Completed work

- [x] Re-validated local-model findings against HDAE `main` (`d2032a5`) using
  the same `Qwen3.8-27B Q8_0` + Codex CLI `0.164.0` + `gmkurtzer/ginux`
  `d3692e2` seed setup used on `v0.1.1`.
- [x] Confirmed that mandatory gate alignment and self-contained gate-bundle
  creation now work on `d2032a5` (fixing the v0.1.1 alignment-skip finding)
  while runtime guardrails (reasoning budget, output cap, mid-conversation
  system-message chat template) and alignment architecture checks remain
  necessary.
- [x] Added `skills/hdae-development/references/local-models.md` and linked it
  from `skills/hdae-development/SKILL.md`.
- [x] Synchronized `.hdae/skills/` and updated `.hdae/manifest` `skills_digest`.
- [x] Ran deterministic repository verification (`make check`,
  `./tests/gate-layout.sh`, `diff -qr skills .hdae/skills`, `git diff --check`,
  and YAML frontmatter parsing).

## Remaining work

- [ ] Maintainer checkpoint review and acceptance.

## Acceptance criteria

- `skills/hdae-development/references/local-models.md` is present, concise,
  and grounded only in reproduced evidence (including model, quantization,
  runtime version, settings, and v0.1.1 vs `d2032a5` observations).
- `skills/hdae-development/SKILL.md` links `references/local-models.md` as an
  optional read for local or non-GPT models, with no changes to gate semantics
  or hosted Codex/GPT defaults.
- Canonical `skills/` and installed `.hdae/skills/` trees match (`diff -qr`
  exits 0) and `.hdae/manifest` records the matching `skills_digest`.
- `make check`, `./tests/gate-layout.sh`, `git diff --check`, and YAML
  frontmatter validation on both canonical and installed `SKILL.md` files pass.
- This gate remains in `hdae/gates-todo/13-local-model-guidance/GATE.md`
  awaiting maintainer review.

## Verification plan

- `diff -qr skills .hdae/skills` -> exit 0, no differences.
- `./tests/gate-layout.sh` -> exit 0, valid bundle layout across all lifecycle
  directories.
- `make check` -> exit 0 (`sh -n`, `shellcheck`, `gate-layout-tests.sh`,
  `install.sh` tests).
- `git diff --check` -> exit 0, no whitespace errors.
- Ruby YAML frontmatter parse of `skills/hdae-development/SKILL.md` and
  `.hdae/skills/hdae-development/SKILL.md` -> valid `name` and `description`.

## Evidence

- Re-validation on `d2032a5` (`Qwen3.8-27B Q8_0`, `llama.cpp` build `11429` /
  `d812350493`, 131,072 ctx, `q8_0` KV cache, `-n 32768`, `--reasoning-budget
  8192`, `--no-reasoning-preserve`, patched chat template, Codex CLI `0.164.0`,
  `gmkurtzer/ginux` `d3692e2` seed):
  - Turn 1 kept git clean, verified baseline, proposed a 13-gate map plus
    coverage review and checkpoint map, and stopped for explicit alignment
    approval (reversing the v0.1.1 skip behavior). Alignment still caught an
    architectural drift (`boot/efi` vs separate `kernel` crate).
  - Turn 2 (25-minute bounded run) created all 13 `GATE.md` bundles, committed
    and closed Gate 0 under batch delegation, and passed `tests/gate-layout.sh`.
  - Across 102 requests (165,462 generated tokens, 103,422 prompt tokens), 8
    requests still reached >= 8,000 generated tokens even with the reasoning
    budget active; 0 intent-only stalls occurred.
  - Patched template returned HTTP 200 on a mid-conversation `role: "system"`
    probe (whereas stock Qwen3.8 template line 110 raises
    `Jinja Exception: System message must be at the beginning.` -> HTTP 500).
- Repository checks (verified after synchronization):
  - `diff -qr skills .hdae/skills` -> exit 0 (no differences).
  - `./tests/gate-layout.sh` -> exit 0.
  - `./tests/gate-layout-tests.sh` -> `HDAE gate layout tests passed`.
  - `./tests/install.sh` -> `HDAE installer tests passed`.
  - `git diff --check` -> exit 0.
  - Ruby YAML frontmatter parse -> `YAML OK` on both
    `skills/hdae-development/SKILL.md` and
    `.hdae/skills/hdae-development/SKILL.md`.
  - `.hdae/manifest` `skills_digest` updated to
    `b12c9f0e9d9f601983aaa8cddcf0b41af1d8158c17b051557fea86faae66a468`.

## Decisions and limitations

- Kept as an optional reference under `skills/hdae-development/references/`
  so hosted Codex/GPT runs pay zero prompt overhead unless a local or non-GPT
  model is used.
- Evidence comes from one local model family (`Qwen3.8-27B Q8_0` on
  `llama.cpp` + Codex CLI); the reference states the exact tested stack and
  keeps guidance general without adding stack-specific scripts.
- `hdae/STATUS.md` is intentionally left untouched so Gate 11 and Gate 12's
  existing maintainer checkpoints are not disturbed.

## Delivery strategy

- Working branch: `hdae/local-model-guidance` (local only; not pushed or opened
  until operator review).
- Intended base: `main` (`d2032a5`).
- Pull request: intended after operator review.
- Planned commits: one coherent documentation and skill-sync commit.
- Actual commits: pending.

## Review policy and outcome

Checkpoint review by the maintainer. Technical checks pass locally; gate
remains in `hdae/gates-todo/` awaiting operator and maintainer acceptance.
