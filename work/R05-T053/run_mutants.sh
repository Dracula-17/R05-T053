#!/usr/bin/env bash
# run_mutants.sh — test each mutant of .meta/example.sh against ocr_numbers.bats
# Never modifies the real exercise files; works in a temp directory.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
EXERCISE_DIR="$REPO_ROOT/exercises/practice/ocr-numbers"
MUTANTS_DIR="$SCRIPT_DIR/mutants"
BATS_FILE="$EXERCISE_DIR/ocr_numbers.bats"
BATS_EXTRA="$EXERCISE_DIR/bats-extra.bash"
STUB="$EXERCISE_DIR/ocr_numbers.sh"
CONFIG="$EXERCISE_DIR/.meta/config.json"

# Resolve bats
BATS_CMD="$(command -v bats || true)"
if [[ -z "$BATS_CMD" ]]; then
    BATS_CMD="$(command -v bats-core || true)"
fi
if [[ -z "$BATS_CMD" ]]; then
    # Try homebrew bats
    for p in /opt/homebrew/bin/bats /usr/local/bin/bats; do
        [[ -x "$p" ]] && BATS_CMD="$p" && break
    done
fi
if [[ -z "$BATS_CMD" ]]; then
    echo "ERROR: bats not found in PATH" >&2
    exit 1
fi

echo "Using bats: $BATS_CMD"
echo "Exercise:   $EXERCISE_DIR"
echo ""

results=()

for mutant in "$MUTANTS_DIR"/m*.sh; do
    name="$(basename "$mutant")"
    # Read the description from the first comment line
    desc="$(grep '^# MUTANT' "$mutant" | head -n1 | sed 's/^# MUTANT //')"

    # Create temp directory
    tmpdir="$(mktemp -d)"
    # Copy exercise files
    cp "$BATS_FILE"       "$tmpdir/ocr_numbers.bats"
    cp "$BATS_EXTRA"      "$tmpdir/bats-extra.bash"
    cp "$STUB"            "$tmpdir/ocr_numbers.sh"
    cp "$CONFIG"          "$tmpdir/config.json"
    mkdir -p "$tmpdir/.meta"
    cp "$CONFIG"          "$tmpdir/.meta/config.json"
    # Place the mutant as the solution (both as .meta/example.sh and as the runnable script)
    cp "$mutant"          "$tmpdir/.meta/example.sh"
    cp "$mutant"          "$tmpdir/ocr_numbers.sh"
    chmod +x             "$tmpdir/.meta/example.sh"
    chmod +x             "$tmpdir/ocr_numbers.sh"

    # Run bats with BATS_RUN_SKIPPED so all tests run
    # Must cd into tmpdir so that 'run bash ocr_numbers.sh' finds the script
    if ( cd "$tmpdir" && BATS_RUN_SKIPPED=true "$BATS_CMD" ocr_numbers.bats > "$tmpdir/output.txt" 2>&1 ); then
        status="SURVIVED"
    else
        status="KILLED"
    fi

    echo "[$name] $status — $desc"
    if [[ "$status" == "SURVIVED" ]]; then
        echo "  (all existing tests passed despite the mutation)"
    fi

    results+=("[$name] $status — $desc")
    rm -rf "$tmpdir"
done

echo ""
echo "=== Summary ==="
for r in "${results[@]}"; do
    echo "  $r"
done
