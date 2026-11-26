# HDAE Plan

## Planning model

The numerically sorted gate directories are the execution plan. New gates
receive the next integer position or a decimal midpoint when inserted between
existing gates. Existing gates are never renumbered merely to make space.

Each gate's `GATE.md` contains its scope, tasks, criteria, evidence, decisions,
and remaining work. Optional nonempty subdirectories hold gate-specific tests,
fixtures, tools, assets, mockups, and evidence. This file records only
project-wide planning rules and strategy; it does not duplicate the gate list
or lifecycle state.

## Current strategy

1. Keep installation portable, reversible, and safe for existing projects.
2. Keep HDAE instructions concise while preserving detailed method guidance in
   references.
3. Persist enough project and gate state for reliable recovery after context
   compaction, reset, resume, or handoff.
4. Require fresh technical evidence for every gate and human-confirmed review
   boundaries for each execution batch.
5. Continue automatically through passed gates only when the batch's confirmed
   checkpoint map delegates that authority.
6. Record a human-confirmed current-branch or dedicated-PR-branch decision in
   every gate before implementation, and split large gates into coherent,
   independently reviewable commits.

## Current delivery direction

Use the current `main` branch for new gates until the human changes this
direction. Continue recording that choice in each gate; do not infer permission
to push.

## Scope changes

Material changes belong in the affected gate and require human approval before
implementation. Project-wide changes also update the appropriate authoritative
file in `hdae/`.
