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

## Where the electronics go

- **Nano ESP32: inside the base.** It's an open frame that sits flat on the desk, with wide gaps between the rails. The board is only [18 x 45 mm](https://store-usa.arduino.cc/nano-esp32), so it can sit on a small added tray, ideally under the raised lower deck, clear of the gears and crank.
- **Not underneath:** there's no visible space below the frame. Short feet would make some if it's needed.
- **Round LCD:** separate, on the desk.
- **Wiring:** the full-size breadboard is for stages 1 and 2. From stage 3, use a mini breadboard or a small soldered board.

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

- WS2812 addressable LEDs, about 20, behind the acrylic. The kit's own lights could stay as a background glow, or be swapped for these.
- Allow [20 mA each typically, 60 mA at worst](https://learn.adafruit.com/adafruit-neopixel-uberguide/powering-neopixels): 0.4 A to 1.2 A for 20. They get their own 5V supply, with the grounds joined.
- A [74AHCT125](https://learn.adafruit.com/neopixel-levelshifter.md?view=all) lifts the 3.3V data signal to 5V.
- Beam sensors run from 3.3V, so nothing at 5V reaches an ESP32 pin.

## Dashboard and remote

- The [round LCD](https://waveshare.com/wiki/ESP32-S3-Touch-LCD-1.28) (240 x 240, touch) shows the hopper count in the middle, marbles as dots round the rim and crank speed on a second page.
- The Nano sends one small message per event. The dashboard, the Pi and the 3D model all use the same messages.
- ESP-NOW and Wi-Fi share one radio channel, so stage 7 has to keep both boards on the router's channel.

## To check on the real kit

- [ ] Marble size and how many, and whether a magnet picks them up
- [ ] How marbles are lifted, and whether they arrive one at a time
- [ ] Whether there are two ways down, and where they split and rejoin
- [ ] Where the marbles collect (the hopper), and room above and below the clear floor for a beam pair
- [ ] How the built-in lights are powered, and whether they come off easily
