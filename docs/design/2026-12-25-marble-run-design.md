# Marble run design

**Status:** first draft, for adam to review. The marble size and track layout are assumptions until the kit has been measured.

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

## Sensing

Infrared light beams across the track are the main sensor. They never touch the marble, so they can't slow it or jam it.

| Option | Verdict |
|---|---|
| Infrared beam across the track | **Use.** Needs a clear line across; clear marbles may let some light through |
| Reflective sensor ([TCRT5000](https://uk.rs-online.com/web/p/reflective-optical-sensors/9190001)) | Fallback where there's room on one side only. Best about 2.5 mm from the marble |
| Two metal strips bridged by the marble | Possible for a "marble presses a button" effect. Steel marbles only, and the signal chatters |
| Lever switch | Unlikely to work. An 8 mm steel marble weighs about 2 g |
| Magnet and Hall sensor | **Use for the crank.** Keep the magnet away from steel marbles |

- **Speed:** a marble that has dropped 10 cm rolls at 1.2 m/s at most. If it's 8 mm across, it blocks the beam for about 7 ms. The [beam pair](https://www.adafruit.com/products/2167) responds in under 2 ms.
- **Touching marbles** can look like one long marble, so counting beams go where marbles travel singly.
- **Sunlight** [contains infrared](https://learn.adafruit.com/ir-breakbeam-sensors.md?view=all), so the receivers need shading.

## Counting and tracking

Four beams: hopper exit, top of the lift, mid-track and hopper return.

- **Hopper count** = marbles at the start + returned - left. A missed marble makes it wrong from then on, so the all-home button resets it to the full number.
- **Position** is known at each beam and estimated in between from typical section times. Marbles can't overtake on a single lane, so first in is first out.
- **Stuck marble:** one that takes far longer than usual raises an alert.
- If the track splits, each branch needs its own beam.

## Lights and power

- WS2812 addressable LEDs, about 20, behind the acrylic.
- Allow [20 mA each typically, 60 mA at worst](https://learn.adafruit.com/adafruit-neopixel-uberguide/powering-neopixels): 0.4 A to 1.2 A for 20. They get their own 5V supply, with the grounds joined.
- A [74AHCT125](https://learn.adafruit.com/neopixel-levelshifter.md?view=all) lifts the 3.3V data signal to 5V.
- Beam sensors run from 3.3V, so nothing at 5V reaches an ESP32 pin.

## Dashboard and remote

- The [round LCD](https://waveshare.com/wiki/ESP32-S3-Touch-LCD-1.28) (240 x 240, touch) shows the hopper count in the middle, marbles as dots round the rim and crank speed on a second page.
- The Nano sends one small message per event. The dashboard, the Pi and the 3D model all use the same messages.
- ESP-NOW and Wi-Fi share one radio channel, so stage 7 has to keep both boards on the router's channel.

## To check on the real kit

- [ ] Marble size, material and how many
- [ ] How marbles are lifted, and whether they arrive one at a time
- [ ] Whether the track splits
- [ ] Space beside the track for a 3 mm sensor on each side
- [ ] Whether there's a built-in LED light, and how it's powered
