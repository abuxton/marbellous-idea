# marbellous-idea: a marble run that knows where its marbles are

A hand-cranked wooden and acrylic marble run, with an ESP32 added so it can sense the marbles, count them, light up as they pass and show what's going on on a little round screen.

The kit is a [nicknack marble run](https://amzn.eu/d/0htDADpN). It works perfectly well without any electronics, and it should still work with them switched off.

## What it should do

- **Sense** each marble as it rolls past a point on the track
- **Count** the marbles in the hopper
- **Track** roughly where every marble is
- **Light up** in response to the marbles
- **Show** the count and positions on an LCD dashboard
- **Later:** a remote view, and a 3D model that follows the real thing

## The hardware

| Part | Job | Got it? |
|---|---|---|
| Arduino Nano ESP32 | Reads the sensors, runs the lights | Yes |
| Waveshare ESP32-S3 1.28" round touch LCD | Dashboard | Yes |
| Breadboard, resistors, LEDs, buttons | From the ELEGOO kit | Yes |
| Marble run kit | The thing itself | To confirm |
| Sensors and light strip | Chosen in the design | Not yet |

Both ESP32 boards use 3.3V logic, so nothing at 5V goes near their pins. They're shared with [mc-loom-sim](https://github.com/abuxton/mc-loom-sim), which wants them for its optional extensions.

## The stages

Each stage works on its own and gets its own branch.

| Stage | Topic |
|---|---|
| 1 | One beam, one light |
| 2 | Two beams: speed and direction |
| 3 | Fit the sensors to the kit |
| 4 | Count the hopper, track positions |
| 5 | Lights that follow the marbles |
| 6 | Round LCD dashboard |
| 7 | Remote view and 3D model |

## What goes where

| Folder | Contents |
|---|---|
| [`docs/design/`](docs/design/README.md) | What we're building and why |
| [`docs/wiring/`](docs/wiring/README.md) | Pin map and wiring |
| [`stages/`](stages/README.md) | One folder per stage: guide, sketch and lesson |

`main` holds finished work only. Everything else happens on a branch.

> 🤖 **AI co-author:** [Claude Code](https://claude.com/claude-code)
