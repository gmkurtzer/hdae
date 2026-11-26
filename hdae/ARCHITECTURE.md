# HDAE Architecture

## Canonical and installed artifacts

- `skills/` contains the canonical skill sources.
- `.hdae/skills/` contains installer-managed copies.
- `.agents/skills/` and `.claude/skills/` expose discovery links.
- Every install or update ensures both supported discovery roots link to the
  same canonical skill copies; selector flags are compatibility aliases only.
- `install.sh` is the external canonical installer and is never copied into a
  managed project installation.
- `.hdae/` contains managed installation data only: no source checkout, no
  installer copy, and no installer-ownership metadata.

Canonical and installed copies must be reconciled before a gate passes.

## Project-control state

The root `hdae/` directory is authoritative project state. It is separate from
the installer-managed `.hdae/` directory.

- `PROJECT.md` owns intent, outcomes, scope, and non-goals.
- `ARCHITECTURE.md` owns boundaries and invariants.
- `PLAN.md` owns planning conventions and cross-gate strategy.
- `STATUS.md` owns the resumable checkpoint.
- `gates-todo/`, `gates-done/`, and `gates-deferred/` own gate lifecycle.

The gate path is metadata: its lifecycle parent is state, the gate directory's
leading decimal is execution position, and the remaining directory name is the
gate name. `GATE.md` is the authoritative manifest. Optional nonempty `tests/`,
`fixtures/`, `tools/`, `assets/`, `mockups/`, and `evidence/` directories hold
gate-specific support material. Gate manifests must not duplicate path-derived
facts in identifiers, ordering fields, or gate indexes.
Files under `mockups/` use the `.png` extension, have a PNG signature, and are
no larger than 256 KiB each; dimensions at or below 1600x1200 are preferred so
gate bundles remain Git-friendly.

## Invariants

- A gate moves into `gates-done/` only after it passes and is either accepted at
  a checkpoint or automatically closed under a user-confirmed batch policy.
- Before a batch begins, the human confirms its gate range and checkpoint map.
- Automatic completion authority applies only to the confirmed batch.
- Deferral records a reason and a condition for reconsideration.
- Decimal positions are unique and unnecessary trailing zeros are forbidden.
- Every gate directory contains `GATE.md`; optional gate directories are absent
  unless they contain material.
- Every file under a gate's `mockups/` directory uses the `.png` extension, has
  a PNG signature, and is no larger than 256 KiB.
- Moving a gate between lifecycle states moves its complete directory without
  changing the directory basename.
- Every acceptance criterion has deterministic planned verification where
  practical; exceptions record why and use the most objective repeatable
  evidence available.
- Every acceptance criterion has fresh evidence before technical passage.
- Blockers, failed dependencies, scope changes, and consequential decisions stop
  automatic advancement unless the confirmed policy explicitly covers them.
- Ambiguity about goals, gate boundaries, criteria, expected results, or the
  meaning of evidence returns to the user for guidance rather than being
  resolved by agent assumption.
- Installer changes preserve user content outside managed installation paths
  and avoid known partial-state failures.
- Copy-install updates run the current canonical installer from outside the
  target, normally through the documented GitHub `main` shell pipe.
