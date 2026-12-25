#!/usr/bin/env bash
# Every lesson can be read from start to finish without running anything.
cd "$(dirname "$0")/.." || exit 1
. test/assert.sh
. lib/board.sh

for lesson in stages/*/teach.sh; do
  out="$(/bin/bash "$lesson" --dry-run 2>&1)"; rc=$?
  assert_eq "$rc" "0" "$lesson --dry-run exits 0"
  assert_contains "$out" "All steps finished" "$lesson --dry-run reaches the end"
  assert_not_contains "$out" "── output ──" "$lesson --dry-run runs nothing"
  assert_contains "$out" "Check before you power up" "$lesson checks the wiring before power goes on"
  assert_contains "$out" "If it doesn't work" "$lesson has troubleshooting"
  assert_contains "$out" "recap" "$lesson ends with a recap"
done

dir="$(mktemp -d)"
BOARD_DEV_DIR="$dir"
assert_contains "$(board_port 2>&1)" "No board found" "explains a missing board"
touch "$dir/cu.usbmodem1"
assert_eq "$(board_port)" "$dir/cu.usbmodem1" "finds one board"
touch "$dir/cu.usbmodem2"
assert_contains "$(board_port 2>&1)" "More than one" "won't guess between two boards"
rm -r "$dir"
t_summary
