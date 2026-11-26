#!/bin/sh
set -eu

gate_root=${1:-hdae}
gate_check_dir=$(mktemp -d "${TMPDIR:-/tmp}/hdae-gate-check.XXXXXX") || exit 2
cleanup_gate_check() {
    [ -z "$gate_check_dir" ] || rm -rf "$gate_check_dir"
}
trap cleanup_gate_check 0 HUP INT TERM

fail() {
    printf '%s\n' "gate layout error: $*" >&2
    exit 1
}

positions=$gate_check_dir/positions
: >"$positions"

for lifecycle in gates-todo gates-done gates-deferred; do
    lifecycle_dir=$gate_root/$lifecycle
    [ -d "$lifecycle_dir" ] || fail "missing $lifecycle_dir"

    entries=$gate_check_dir/$lifecycle
    find "$lifecycle_dir" -mindepth 1 -maxdepth 1 -print >"$entries"
    while IFS= read -r gate_dir; do
        gate_name=${gate_dir##*/}
        if [ "$gate_name" = .gitkeep ]; then
            [ -f "$gate_dir" ] && [ ! -L "$gate_dir" ] || \
                fail "$gate_dir must be a regular file"
            continue
        fi

        [ -d "$gate_dir" ] && [ ! -L "$gate_dir" ] || \
            fail "$gate_dir must be a directory"
        printf '%s\n' "$gate_name" |
            grep -Eq '^[0-9]+([.][0-9]+)?-[a-z0-9]+(-[a-z0-9]+)*$' || \
            fail "invalid gate directory name: $gate_name"

        position=${gate_name%%-*}
        case "$position" in
            *.*0) fail "gate position has an unnecessary trailing zero: $position" ;;
        esac
        printf '%s\t%s\n' "$position" "$gate_dir" >>"$positions"

        [ -f "$gate_dir/GATE.md" ] && [ ! -L "$gate_dir/GATE.md" ] || \
            fail "$gate_dir must contain a regular GATE.md"

        children=$gate_check_dir/children
        find "$gate_dir" -mindepth 1 -maxdepth 1 -print >"$children"
        while IFS= read -r child; do
            child_name=${child##*/}
            if [ "$child_name" = GATE.md ]; then
                continue
            fi
            case "$child_name" in
                tests|fixtures|tools|assets|mockups|evidence) ;;
                *) fail "unsupported gate entry: $child" ;;
            esac
            [ -d "$child" ] && [ ! -L "$child" ] || \
                fail "$child must be a directory"
            find "$child" -mindepth 1 -print -quit | grep -q . || \
                fail "$child must not be empty"
            if [ "$child_name" = mockups ]; then
                mockup_files=$gate_check_dir/mockup-files
                find "$child" -mindepth 1 -type f -print >"$mockup_files"
                while IFS= read -r mockup; do
                    case "$mockup" in
                        *.png) ;;
                        *) fail "$mockup must use the .png extension" ;;
                    esac
                    signature=$(od -An -tx1 -N8 "$mockup" | tr -d ' \n')
                    [ "$signature" = 89504e470d0a1a0a ] || \
                        fail "$mockup must be a PNG file"
                    size=$(wc -c <"$mockup" | tr -d ' ')
                    [ "$size" -le 262144 ] || \
                        fail "$mockup exceeds the 256 KiB limit: $mockup"
                done <"$mockup_files"
                unsupported=$(find "$child" -mindepth 1 ! -type d ! -type f \
                    -print -quit)
                [ -z "$unsupported" ] || \
                    fail "$unsupported must be a regular PNG file"
            fi
        done <"$children"
    done <"$entries"
done

awk -F '\t' '
    seen[$1]++ {
        printf "gate layout error: duplicate gate position %s: %s\n", $1, $2 > "/dev/stderr"
        duplicate = 1
    }
    END { exit duplicate }
' "$positions"
