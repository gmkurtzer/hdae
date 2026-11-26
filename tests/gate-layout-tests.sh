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
mkdir -p "$valid/gates-todo/1-project-foundation/tools" \
    "$valid/gates-todo/1-project-foundation/mockups"
printf '%s\n' '# Project foundation' >"$valid/gates-todo/1-project-foundation/GATE.md"
printf '%s\n' '#!/bin/sh' >"$valid/gates-todo/1-project-foundation/tools/check.sh"
printf '\211PNG\r\n\032\n' >"$valid/gates-todo/1-project-foundation/mockups/screen.png"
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

non_png_mockup=$test_root/non-png-mockup
new_ledger "$non_png_mockup"
mkdir -p "$non_png_mockup/gates-todo/1-invalid/mockups"
printf '%s\n' '# Invalid' >"$non_png_mockup/gates-todo/1-invalid/GATE.md"
printf '%s\n' 'not a PNG' >"$non_png_mockup/gates-todo/1-invalid/mockups/screen.jpg"
expect_failure "$non_png_mockup"

invalid_png_mockup=$test_root/invalid-png-mockup
new_ledger "$invalid_png_mockup"
mkdir -p "$invalid_png_mockup/gates-todo/1-invalid/mockups"
printf '%s\n' '# Invalid' >"$invalid_png_mockup/gates-todo/1-invalid/GATE.md"
printf '%s\n' 'not a PNG' >"$invalid_png_mockup/gates-todo/1-invalid/mockups/screen.png"
expect_failure "$invalid_png_mockup"

large_mockup=$test_root/large-mockup
new_ledger "$large_mockup"
mkdir -p "$large_mockup/gates-todo/1-invalid/mockups"
printf '%s\n' '# Invalid' >"$large_mockup/gates-todo/1-invalid/GATE.md"
printf '\211PNG\r\n\032\n' >"$large_mockup/gates-todo/1-invalid/mockups/screen.png"
dd if=/dev/zero bs=262145 count=1 >>\
    "$large_mockup/gates-todo/1-invalid/mockups/screen.png" 2>/dev/null
expect_failure "$large_mockup"

duplicate=$test_root/duplicate
new_ledger "$duplicate"
mkdir -p "$duplicate/gates-todo/1-first" "$duplicate/gates-done/1-second"
printf '%s\n' '# First' >"$duplicate/gates-todo/1-first/GATE.md"
printf '%s\n' '# Second' >"$duplicate/gates-done/1-second/GATE.md"
expect_failure "$duplicate"

"$validator" "$repository_root/hdae"
printf '%s\n' 'HDAE gate layout tests passed'
