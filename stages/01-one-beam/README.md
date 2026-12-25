# Stage 1: one beam, one light

Roll a marble through an infrared beam. A light blinks and the marble gets counted. No marble run needed yet, just a breadboard.

## What's on the bench

- Arduino Nano ESP32 and a USB-C data cable
- One [3 mm infrared beam pair](https://www.adafruit.com/products/2167) (the only thing to buy)
- An LED, a 220 Ω resistor and a breadboard
- Any marble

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

## Building it

```bash
./stages/01-one-beam/teach.sh --dry-run   # read it all, run nothing
./stages/01-one-beam/teach.sh             # step by step
```

You should see something like this:

```
Stage 1: roll a marble through the beam
marble 1: blocked the beam for 12.4 ms
marble 2: blocked the beam for 8.1 ms
```

## The code

- **`one_beam.ino`** uses an interrupt. A fast marble is gone in a few milliseconds, so the board notes the moment the beam changes instead of hoping to be looking at the time.
- **`beam_gate.h`** turns those notes into marbles, and ignores blips under half a millisecond. It has no Arduino code in it, so `make test` can check it on a laptop.

## If it doesn't work

| What you see | Likely cause |
|---|---|
| "The beam looks blocked" at the start | The halves aren't lined up, or the receiver has no power |
| Nothing when a marble passes | The signal wire isn't in D2, or the marble is letting light through |
| Counts with no marble | Sunlight on the receiver |

## What I found

_To fill in: how long do slow and fast marbles block the beam, and do two touching marbles count as one?_

> 🤖 **AI co-author:** [Claude Code](https://claude.com/claude-code)
