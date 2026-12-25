#!/usr/bin/env bash
# Stage 1: one beam, one light
#   ./stages/01-one-beam/teach.sh --dry-run   read it all, run nothing
#   ./stages/01-one-beam/teach.sh             do it, step by step
# shellcheck disable=SC2016  # cmd strings run later via bash -c
cd "$(dirname "$0")/../.." || exit 1
# shellcheck source=lib/do-nothing.sh
. lib/do-nothing.sh

DN_TITLE="Stage 1: one beam, one light"
DN_DESC="Wire one infrared beam and one LED to the Nano ESP32, then roll a marble through and watch it get counted. No marble run needed yet."

dn_steps() {
  explain "What we're building" \
"One infrared beam and one LED on the breadboard. When a marble breaks the beam, the light blinks and the serial monitor counts it. Everything later, from the hopper count to the 3D model, is built on this one signal."

  explain "How the beam works" \
"One half shines infrared light at the other half. The receiver's signal wire can only pull down to ground, so the ESP32 holds it up at 3.3V with a built-in resistor. Beam clear: HIGH. Marble in the way: LOW."

  manual "Wire it up, unplugged" \
"Unplug the USB cable first. Follow the wiring table in stages/01-one-beam/README.md. Both halves of the beam go to 3.3V, never 5V. The LED's long leg faces D3, with a 220 ohm resistor in line."

  manual "Line up the beam" \
"Point the two halves at each other a few centimetres apart, close to the breadboard and out of direct sunlight, which has infrared in it."

  cmd "Is arduino-cli there?" \
"You'll have it from mc-loom. If not: brew install arduino-cli" \
"arduino-cli version"

  cmd "Install the Nano ESP32 core" \
"The compiler and libraries for this board. It's a big download the first time. If it's already installed this just says so." \
'arduino-cli core list | grep -q "^arduino:esp32" && echo "Already installed" || { arduino-cli core update-index && arduino-cli core install arduino:esp32; }'

  manual "Plug in the Nano ESP32" \
"Use a USB-C cable that carries data, not a charge-only one."

  cmd "Find the board" \
"Prints the board's serial port, or explains what's missing." \
". lib/board.sh; board_port"

  cmd "Compile and upload" \
"Builds the sketch and sends it to the board. If the upload can't connect, press the board's reset button twice quickly and try again." \
". lib/board.sh; board_upload stages/01-one-beam/one_beam"

  explain "Try these" \
"In the next step, roll a marble slowly, then fast, and watch the time change. Roll two marbles touching: do they count as one or two? Jot the answers down in the README, because they decide where the hopper beams go."

  cmd "Watch the marbles" \
"Opens the serial monitor. Roll a marble through the beam and it should be counted. Press Ctrl+C to leave, which ends the lesson too." \
". lib/board.sh; board_monitor"
}

dn_main "$@"
