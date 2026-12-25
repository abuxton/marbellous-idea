#!/usr/bin/env bash
# Stage 1: one beam, one light
#   ./stages/01-one-beam/teach.sh --help      what's covered, modes, keys
#   ./stages/01-one-beam/teach.sh --dry-run   read the whole lesson, run nothing
#   ./stages/01-one-beam/teach.sh             do it, step by step
# shellcheck disable=SC2016  # cmd strings run later via bash -c
cd "$(dirname "$0")/../.." || exit 1
# shellcheck source=lib/do-nothing.sh
. lib/do-nothing.sh

DN_TITLE="Stage 1: one beam, one light"
DN_DESC="Wire one infrared beam pair and one LED to the Nano ESP32. Test the LED, then the beam, then count marbles rolling through. Three small sketches, one new idea each. No marble run needed yet."
STAGE="stages/01-one-beam"

show_and_upload() { # sketch: print the code, then compile and upload it
  echo "cat $STAGE/$1/$1.ino; echo '--- compiling and uploading ---'; . lib/board.sh; board_upload $STAGE/$1"
}

dn_steps() {
  # Link to the branch you're on, so the guide opens before and after merging.
  guide "https://github.com/abuxton/marbellous-idea/blob/$(git branch --show-current 2>/dev/null || echo main)/$STAGE/README.md"

  # ── Part 1: the theory, with a brew ────────────────────────────────
  explain "What we're building" \
"One infrared beam and one LED on the breadboard. When a marble breaks the beam, the light blinks and the marble gets counted. Everything later, from the hopper count to the 3D model, is built on this one signal."

  explain "How the beam works" \
"One half shines infrared light at the other half. The receiver's signal wire can only pull down to ground, so the ESP32 holds it up at 3.3V with a built-in resistor. Beam clear: HIGH. Something in the way: LOW."

  # ── Part 2: build the circuit ──────────────────────────────────────
  manual "Unplug the Nano ESP32" \
"Disconnect USB before changing any wiring."

  manual "Wire the LED" \
"D3 -> a 220 ohm resistor -> the LED's long leg.
The LED's short leg -> GND."

  manual "Wire the emitter" \
"This is the half with two wires.
Red -> 3V3.
Black -> GND."

  manual "Wire the receiver" \
"This is the half with three wires.
Red -> 3V3.
Black -> GND.
White or yellow -> D2."

  manual "Line up the beam" \
"Point the two halves at each other a few centimetres apart, close to the breadboard. Keep them out of direct sunlight, which has infrared in it."

  manual "Check before you power up" \
"Both red wires go to 3V3, never to 5V or VBUS. The resistor is in line with the LED. Nothing else is on the board. Happy? Plug the USB cable in. It has to be one that carries data, not a charge-only one."

  # ── Part 3: the tools ──────────────────────────────────────────────
  cmd "Is arduino-cli there?" \
"You'll have it from mc-loom. If this fails, install it with: brew install arduino-cli" \
"arduino-cli version"

  cmd "Install the Nano ESP32 core" \
"The compiler and libraries for this board. It's a big download the first time. If it's already installed this just says so." \
'arduino-cli core list | grep -q "^arduino:esp32" && echo "Already installed" || { arduino-cli core update-index && arduino-cli core install arduino:esp32; }'

  cmd "Find the board" \
"Prints the board's serial port, or explains what's missing." \
". lib/board.sh; board_port"

  # ── Part 4: code, one idea at a time ───────────────────────────────
  cmd "Sketch 1: test the LED" \
"The LED should blink once a second. If the upload can't connect, press the board's reset button twice quickly and try again. LED dark? Turn it round: the long leg goes towards the resistor." \
"$(show_and_upload light_test)"

  cmd "Sketch 2: test the beam" \
"The LED should be off, and come on while your finger blocks the beam. On all the time? The two halves aren't lined up. Never on? Check the signal wire is in D2." \
"$(show_and_upload beam_test)"

  explain "Why the beam test isn't enough" \
"That sketch looks at the beam a hundred times a second, which is fine for a finger. A fast marble could be gone in about 5 thousandths of a second, between two looks. The next sketch uses an interrupt: the board drops what it's doing and notes the time whenever the beam changes."

  cmd "Sketch 3: count the marbles" \
"The same wiring, now counting. beam_gate.h holds the counting rule: blocked, then clear, and not so short that it's just noise." \
"$(show_and_upload one_beam)"

  cmd "Watch the marbles" \
"Press [r] to print the serial monitor command, then paste it into a second terminal. Roll some marbles through and watch them being counted. Press Ctrl+C in that terminal when you're done, because the board can't take a new upload while it's open." \
". lib/board.sh; board_monitor_cmd"

  manual "Try these" \
"Roll 10 marbles: do you get 10? Roll one slowly, then fast, and note the times. Roll two marbles touching: one or two? Write the answers in $STAGE/README.md under 'What I found'. They decide where the hopper beams go."

  explain "If it doesn't work" \
"1) No board found: try another USB cable.  2) 'The beam looks blocked' at the start: line up the two halves, then check both red wires are on 3V3.  3) Nothing when a marble passes: the signal wire goes to D2.  4) Counts with no marble: shade the receiver from the sun."

  # ── Part 5: save your work ─────────────────────────────────────────
  cmd "Commit what you found" \
"Shows what has changed, then saves your notes in git. Nothing is pushed." \
"git status --short && git add $STAGE/README.md && git commit -m 'Stage 1: what I found'"

  explain "Stage 1 recap" \
"You wired an infrared beam, saw why a fast marble needs an interrupt, and counted marbles with it. LEAVE THE CIRCUIT AS IT IS: stage 2 adds a second beam next to this one."
}

dn_main "$@"
