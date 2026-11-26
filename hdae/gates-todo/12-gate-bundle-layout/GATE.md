# Gate bundle layout

## Goal

Make every HDAE gate a self-contained lifecycle directory with one required
`GATE.md` manifest and optional gate-local supporting material.

## Approved scope

- Replace gate Markdown files with `<decimal-position>-<slug>/GATE.md` bundles.
- Allow optional nonempty `tests/`, `fixtures/`, `tools/`, `assets/`,
  `mockups/`, and `evidence/` directories inside a gate.
- Require mockups to use the `.png` extension, have a PNG signature, and be no
  larger than 256 KiB each, with dimensions at or below 1600x1200 preferred.
- Update HDAE and PR/issue-review instructions, examples, and shell commands.
- Add deterministic repository validation for the gate bundle contract.
- Migrate every current gate while preserving completed manifest contents.
- Update project architecture, plan, and checkpoint paths.

## Non-goals

- Require empty optional directories.
- Store reusable project-wide tools or permanent regression tests in a gate.
- Add generated gate indexes or duplicate lifecycle/order metadata.
- Change the meaning, status, scope, or evidence of existing gates.
- Accept or otherwise close Gate 11.
- Push changes.

## Completed work

- [x] Confirmed the bundle model and optional directory names with the human.
- [x] Confirmed work remains on the current `main` branch.
- [x] Define and document the gate bundle contract.
- [x] Migrate the existing ledger without changing completed manifest contents.
- [x] Add deterministic bundle validation.
- [x] Update all affected skills and project-control documents.
- [x] Synchronize the installed skill copy and run final verification.

## Remaining work

- Human checkpoint review and acceptance.

## Acceptance criteria

- Every gate under `hdae/gates-todo/`, `hdae/gates-done/`, and
  `hdae/gates-deferred/` is a `<decimal-position>-<slug>/` directory containing
  exactly one required regular file named `GATE.md`.
- Gate bundles may contain only the optional `tests/`, `fixtures/`, `tools/`,
  `assets/`, `mockups/`, and `evidence/` directories, and none may be empty.
- Every file under `mockups/` has a `.png` extension, a PNG signature, and a
  size no greater than 256 KiB.
- Lifecycle moves move the whole gate directory without changing its basename.
- Numeric listing, earliest-todo selection, insertion, and next-integer shell
  procedures operate on gate directories, including an empty todo lifecycle.
- Existing completed gate manifest contents are unchanged by migration.
- Permanent project regression tests remain in the project's normal test tree;
  gate-local tests and tools are used only for gate-specific support.
- Deterministic gate-layout validation, installer tests, skill validation,
  canonical/installed comparison, and `git diff --check` pass.

## Verification plan

- Run the permanent gate-layout validator against the repository ledger and
  temporary valid and invalid bundle fixtures; expect success only for valid
  layouts.
- Exercise a valid lightweight PNG plus wrong-extension, invalid-signature, and
  oversized mockup fixtures; expect only the lightweight PNG to pass.
- Compare every migrated `GATE.md` with its pre-migration blob from `HEAD`;
  expect byte-for-byte equality for Gates 1 through 11.
- Exercise the documented list, earliest-todo, and next-integer commands;
  expect numeric order, Gate 11 as earliest todo, and `13` as the next integer.
- Parse both skill frontmatters, compare canonical and installed skill trees,
  run `make check`, and run `git diff --check`; expect all to pass.

## Evidence

- Permanent gate-layout tests passed the valid bundle and rejected a flat gate
  file, an empty optional directory, an unsupported directory, and duplicate
  numeric positions; the repository ledger also passed.
- Mockup fixtures accepted a lightweight `.png` with a PNG signature and
  rejected a wrong extension, invalid signature, and file larger than 256 KiB.
- Gates 1 through 11 matched their pre-migration Git blobs byte-for-byte after
  relocation to `GATE.md`; Git recorded every historical relocation as a 100%
  rename.
- Documented discovery returned Gates 1 through 12 in numeric order, selected
  Gate 11 as the earliest todo gate, and derived `13` as the next integer.
- A temporary directory ledger sorted `1`, `1.5`, and `2` correctly; an empty
  ledger derived `1` as its first position.
- Ruby YAML parsed both canonical skill frontmatters. The standard skill
  validator could not start because PyYAML is unavailable and made no changes.
- `make check` passed shell syntax, ShellCheck, gate-layout fixtures, repository
  gate validation, and installer integration tests.
- `git diff --check` passed.
- After confirming every differing installed file matched an older committed
  canonical version, the human explicitly authorized forced synchronization;
  `./install.sh --target /Users/gmk/git/hdae --all --copy --force` completed.
- `diff -qr skills .hdae/skills` passed. Both `.agents/skills/` and
  `.claude/skills/` contain the expected links to `.hdae/skills/`;
  `.hdae/install.sh` is absent and `.hdae/manifest` has no `installer_copy`
  field.
- Ruby YAML parsed both canonical and installed skill frontmatters. The final
  gate-layout validator, `make check`, and `git diff --check` all passed.
- After adding the mockup policy, `make check`, installed/canonical comparison,
  repository gate validation, and `git diff --check` passed again.

## Decisions and limitations

- `GATE.md` is the single authoritative gate manifest.
- Optional directories are created only when they contain committed material.
- This human-directed repository-wide schema migration may relocate locked
  completed manifests, but it must not alter their contents or meaning.

## Delivery strategy

- Working branch: current `main` branch.
- Intended base: not applicable.
- Pull request: not intended.
- Planned commits: gate bundle schema, migration, and validation; final
  documentation, synchronized skills, and evidence.
- Actual commits: `e6d73d3` (gate bundle schema, ledger migration, permanent
  validation, and documentation); `e203f86` (migration evidence); `f3f457b`
  (installed-copy synchronization and final evidence); this commit (lightweight
  PNG mockup policy and enforcement).

## Review policy and outcome

Checkpoint review because this changes the durable gate format and relocates
locked historical records. Technical passage does not close this gate without
human acceptance. All technical criteria passed; human acceptance is pending.
