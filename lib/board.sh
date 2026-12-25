#!/usr/bin/env bash
# board.sh: arduino-cli helpers for the Nano ESP32.
#
#   board_port           print the board's serial port, or explain why not
#   board_compile DIR    compile a sketch folder
#   board_upload DIR     compile, then upload
#   board_monitor_cmd    print the serial monitor command, for a second terminal
#
# With more than one board plugged in, choose one: export BOARD_PORT=/dev/cu.usbmodem1101

BOARD_FQBN="${BOARD_FQBN:-arduino:esp32:nano_nora}"
BOARD_DEV_DIR="${BOARD_DEV_DIR:-/dev}"

board_port() {
  if [ -n "${BOARD_PORT:-}" ]; then echo "$BOARD_PORT"; return 0; fi
  local found="" count=0 f
  for f in "$BOARD_DEV_DIR"/cu.usbmodem*; do
    [ -e "$f" ] || continue
    found="$f"; count=$((count + 1))
  done
  case "$count" in
    0) echo "No board found. Is the Nano ESP32 plugged in, with a cable that carries data?" >&2; return 1 ;;
    1) echo "$found" ;;
    *) echo "More than one board found. Unplug the others, or set BOARD_PORT." >&2; return 1 ;;
  esac
}

board_compile() { arduino-cli compile --fqbn "$BOARD_FQBN" "$1"; }

board_upload() {
  local port
  port="$(board_port)" || return 1
  board_compile "$1" || return 1
  arduino-cli upload -p "$port" --fqbn "$BOARD_FQBN" "$1"
}

board_monitor_cmd() {
  local port
  port="$(board_port)" || return 1
  echo "arduino-cli monitor -p $port --config baudrate=115200"
}
