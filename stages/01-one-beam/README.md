# Stage 1: one beam, one light

Roll a marble through an infrared beam. A light blinks and the marble gets counted. No marble run needed yet, just a breadboard.

## What's on the bench

- Arduino Nano ESP32 and a USB-C data cable
- One [3 mm infrared beam pair](https://www.adafruit.com/products/2167) (the only thing to buy)
- An LED, a 220 Ω resistor and a breadboard
- Any marble

## Lesson

```bash
./stages/01-one-beam/teach.sh --help      # what's covered, modes, keys
./stages/01-one-beam/teach.sh --dry-run   # read it all, run nothing
./stages/01-one-beam/teach.sh             # step by step
```

It's a do-nothing script: every step explains itself, and nothing runs unless you choose it.

## Wiring

Wire it with the USB cable unplugged.

| From | To |
|---|---|
| Emitter (two wires) red | 3V3 |
| Emitter black | GND |
| Receiver (three wires) red | 3V3 |
| Receiver black | GND |
| Receiver white or yellow | D2 |
| D3 | 220 Ω resistor, then the LED's long leg |
| LED's short leg | GND |

**3V3, not 5V.** The ESP32's pins are 3.3V only.

**Leave the circuit as it is for stage 2.**

## Sketches

| Sketch | What it does | New idea |
|---|---|---|
| [`light_test`](light_test/light_test.ino) | Blinks the LED | The LED is wired up |
| [`beam_test`](beam_test/beam_test.ino) | LED on while the beam is blocked | Reading the beam, HIGH and LOW |
| [`one_beam`](one_beam/one_beam.ino) | Counts marbles and times them | An interrupt, so fast marbles aren't missed |

The counting rule is in [`beam_gate.h`](one_beam/beam_gate.h). It has no Arduino code in it, so `make test` can check it on a laptop.

The last sketch prints something like this:

```
Stage 1: roll a marble through the beam
marble 1: blocked the beam for 12.4 ms
marble 2: blocked the beam for 8.1 ms
```

## If it doesn't work

| What you see | Likely cause |
|---|---|
| "The beam looks blocked" at the start | The halves aren't lined up, or the receiver has no power |
| Nothing when a marble passes | The signal wire isn't in D2, or the marble is letting light through |
| Counts with no marble | Sunlight on the receiver |

## What I found

_To fill in: how long do slow and fast marbles block the beam, and do two touching marbles count as one?_

> 🤖 **AI co-author:** [Claude Code](https://claude.com/claude-code)
