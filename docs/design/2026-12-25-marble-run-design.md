# Marble run design

**Status:** first draft, for adam to review. The layout is read from two product photos, and the 8 mm marble size is an assumption until the kit has been measured.

## Goals

- Sense marbles passing, count the hopper and track positions.
- Lights that react to the marbles.
- An LCD dashboard, with a remote view and 3D model later.
- The run still works by hand with the electronics off, and the sensors come off without damage.

## How it fits together

```mermaid
flowchart LR
  B[Light beams] --> N[Nano ESP32<br/>times, counts and tracks]
  C[Crank sensor] --> N
  H[All-home button] --> N
  N -->|one data wire| L[Coloured lights]
  N -->|ESP-NOW| D[Round LCD dashboard<br/>Waveshare board]
  N -.->|Wi-Fi, later| P[Raspberry Pi<br/>remote view and 3D]
```

## What the kit photos show

It measures 20.5 x 22.5 cm and stands 20 cm tall. That's printed on the photo; the rest is a best guess.

- **Marbles** look like polished steel, so they block infrared completely.
- **Track floors are clear acrylic** with dark wooden edges. A beam can probably shine up through the floor, with nothing sticking out into the track.
- **Sections:** a lift tower on the left, a big clear gear wheel at the top, a stack of zigzag ledges on the right, a looping ramp in the middle and a lower deck with posts.
- **There may be two ways down:** the zigzag ledges and the looping ramp.
- **Lights show in three places:** white on the lower deck, red in the zigzag stack and blue-green by the gears. The kit probably comes with them.

## Fitting the sensors and wires

Both boards stay outside the kit. Only small sensors, lights and thin wires go on the run, joined to an external box by plug-in cables.

| Fitting | How | Best where |
|---|---|---|
| Up through the clear floor | Emitter under the floor, receiver on a small bridge above | There's open space above the track |
| Across, through the wooden edges | 3 mm holes, with the emitter one side and the receiver the other | Between the stacked ledges, if the edges are tall enough |

- **Sensors:** the ready-made beam pair has [20 x 10 x 8 mm](https://core-electronics.com.au/ir-break-beam-sensor-3mm-leds.html.plain.md) housings, bulky for a 20 cm model, so it's for the breadboard. On the run, use bare 3 mm parts: a [TEFT4300 receiver](https://uk.farnell.com/vishay/teft4300/phototransistor-t1/dp/1045526), which filters out daylight, and a [TSAL4400 emitter](https://uk.rs-online.com/web/p/ir-leds/6997629).
- **Floor:** clear 3 mm acrylic passes [about 90% of this infrared](https://www.acrylite.co/resources/knowledge-base/article/can-you-explain-infrared-radiation-and-show-a-transmission-curve).
- **Signal:** bare receivers read high when blocked, the opposite of the ready-made ones.

### Wires

- **Count:** six beam signals, one crank signal, 3.3V and ground: nine wires, so one 10-way ribbon cable.
- **On the run:** 30 AWG wire. The sensors share 3.3V and ground, with a resistor of about 150 ohms at each emitter.
- **Route:** along the outside of the wooden edges, down an upright to the base, then out at the side away from the crank. Keep clear of the gears, lift and swinging parts.
- **Unplugging:** the wires end at a connector fixed to the base.
- **Lights:** their own cable, kept apart from the sensor cable.
- **In the box:** a 10k resistor from each beam signal to 3.3V, and the level shifter if the lights need one.

### When to fit them

While building. Before assembling each track section, tape a beam to it and roll a marble through by hand. Fix it with removable tape or a small clip once it counts reliably, and leave some slack.

## Sensing

Infrared light beams across the track are the main sensor. They never touch the marble, so they can't slow it or jam it.

| Option | Verdict |
|---|---|
| Infrared beam across the track | **Use.** Needs a clear line, either across the track or up through the clear floor |
| Reflective sensor ([TCRT5000](https://uk.rs-online.com/web/p/reflective-optical-sensors/9190001)) | Fallback where there's room on one side only. Best about 2.5 mm from the marble, so the floor's thickness may put it out of range |
| Two metal strips bridged by the marble | Possible for a "marble presses a button" effect. Steel marbles only, and the signal chatters |
| Lever switch | Unlikely to work. An 8 mm steel marble weighs about 2 g |
| Magnet and Hall sensor | **Use for the crank.** Keep the magnet away from steel marbles |

- **Speed:** even after dropping the full 20 cm height, a marble rolls at 1.7 m/s at most. If it's 8 mm across, it blocks the beam for about 5 ms. The [beam pair](https://www.adafruit.com/products/2167) responds in under 2 ms.
- **Touching marbles** can look like one long marble, so counting beams go where marbles travel singly.
- **Sunlight** [contains infrared](https://learn.adafruit.com/ir-breakbeam-sensors.md?view=all), so the receivers need shading.

## Counting and tracking

Six beams: hopper exit, top of the lift, the start and end of the zigzag ledges, the looping ramp and the hopper return. If there's only one way down, four will do.

- **Hopper count** = marbles at the start + returned - left. A missed marble makes it wrong from then on, so the all-home button resets it to the full number.
- **Position** is known at each beam and estimated in between from typical section times. Marbles can't overtake on a single lane, so first in is first out.
- **Stuck marble:** one that takes far longer than usual raises an alert.
- **Lower deck:** marbles could bounce between the posts and swap order, so it's one zone with a count, not exact positions.

## Lights and power

**Wait for the kit before buying any lights.** Its own lights may be enough, and these are already here from [pihut-advent](https://github.com/abuxton/pihut-advent):

| Lights | Where they could go |
|---|---|
| [15-LED strand](https://github.com/abuxton/pihut-advent/blob/main/let-it-glow/day10/README.md) on soft wire | Threaded along the track. Best fit for lights that follow the marbles |
| [12-LED ring](https://github.com/abuxton/pihut-advent/blob/main/let-it-glow/day08/README.md) | Behind the big clear gear wheel, or as a hopper gauge |
| [Two 10 mm addressable LEDs](https://github.com/abuxton/pihut-advent/blob/main/let-it-glow/day06/README.md) | Single spots, such as a stuck-marble warning |

- **Colour order differs:** the strand wants blue, green, red and the ring wants green, red, blue. Give each its own data pin.
- **Power:** allow [20 mA per LED typically, 60 mA at worst](https://learn.adafruit.com/adafruit-neopixel-uberguide/powering-neopixels). The strand and ring together need 0.5 A to 1.6 A, so use a separate 5V supply with the grounds joined, and keep them dim.
- **Data signal:** the ESP32 sends 3.3V and the LEDs run at 5V. They already worked straight from the Pico, which is also 3.3V, so try that first. A [74AHCT125](https://learn.adafruit.com/neopixel-levelshifter.md?view=all) is the fix if they flicker on the longer cable.
- Beam sensors run from 3.3V, so nothing at 5V reaches an ESP32 pin.

## Dashboard and remote

- The [round LCD](https://waveshare.com/wiki/ESP32-S3-Touch-LCD-1.28) (240 x 240, touch) shows the hopper count in the middle, marbles as dots round the rim and crank speed on a second page.
- The Nano sends one small message per event. The dashboard, the Pi and the 3D model all use the same messages.
- ESP-NOW and Wi-Fi share one radio channel, so stage 7 has to keep both boards on the router's channel.

## How each stage is built

Every building, wiring or programming stage is a do-nothing script lesson, in the style of [pihut-advent](https://github.com/abuxton/pihut-advent). The steps are in the [stage guide](../../stages/README.md).

## To check on the real kit

- [ ] Marble size and how many, and whether a magnet picks them up
- [ ] How marbles are lifted, and whether they arrive one at a time
- [ ] Whether there are two ways down, and where they split and rejoin
- [ ] Where the marbles collect (the hopper), the height of the wooden edges, and the gap between the stacked ledges
- [ ] How the built-in lights are powered, and whether they come off easily
