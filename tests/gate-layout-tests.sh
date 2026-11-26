#!/bin/sh
set -eu

repository_root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd -P)
validator=$repository_root/tests/gate-layout.sh
test_root=$(mktemp -d "${TMPDIR:-/tmp}/hdae-gate-layout-test.XXXXXX") || exit 2
cleanup_gate_layout_test() {
    [ -z "$test_root" ] || rm -rf "$test_root"
}
trap cleanup_gate_layout_test 0 HUP INT TERM

new_ledger() {
    ledger=$1
    mkdir -p "$ledger/gates-todo" "$ledger/gates-done" "$ledger/gates-deferred"
}

expect_failure() {
    if "$validator" "$1" >/dev/null 2>&1; then
        printf '%s\n' "expected gate layout validation to fail: $1" >&2
        exit 1
    fi
}

valid=$test_root/valid
new_ledger "$valid"
mkdir -p "$valid/gates-todo/1-project-foundation/tools"
printf '%s\n' '# Project foundation' >"$valid/gates-todo/1-project-foundation/GATE.md"
printf '%s\n' '#!/bin/sh' >"$valid/gates-todo/1-project-foundation/tools/check.sh"
"$validator" "$valid"

flat=$test_root/flat
new_ledger "$flat"
printf '%s\n' '# Invalid' >"$flat/gates-todo/1-invalid.md"
expect_failure "$flat"

empty_optional=$test_root/empty-optional
new_ledger "$empty_optional"
mkdir -p "$empty_optional/gates-todo/1-invalid/tests"
printf '%s\n' '# Invalid' >"$empty_optional/gates-todo/1-invalid/GATE.md"
expect_failure "$empty_optional"

unknown_entry=$test_root/unknown-entry
new_ledger "$unknown_entry"
mkdir -p "$unknown_entry/gates-todo/1-invalid/notes"
printf '%s\n' '# Invalid' >"$unknown_entry/gates-todo/1-invalid/GATE.md"
printf '%s\n' 'unexpected' >"$unknown_entry/gates-todo/1-invalid/notes/note.txt"
expect_failure "$unknown_entry"

duplicate=$test_root/duplicate
new_ledger "$duplicate"
mkdir -p "$duplicate/gates-todo/1-first" "$duplicate/gates-done/1-second"
printf '%s\n' '# First' >"$duplicate/gates-todo/1-first/GATE.md"
printf '%s\n' '# Second' >"$duplicate/gates-done/1-second/GATE.md"
expect_failure "$duplicate"

"$validator" "$repository_root/hdae"
printf '%s\n' 'HDAE gate layout tests passed'
