// Stage 1, third sketch: count the marbles.
//
// A marble rolls through an infrared beam. The light blinks, and the serial
// monitor says how many marbles have passed and how long each blocked the beam.

#include "beam_gate.h"

const int BEAM_PIN = D2;    // receiver's signal wire; LOW while the beam is blocked
const int LIGHT_PIN = D3;   // LED, through a 220 ohm resistor

const uint32_t MIN_BLOCKED_US = 500;   // shorter than this is noise, not a marble
const uint32_t LIGHT_ON_MS = 150;      // long enough to see

// A marble is through in a few thousandths of a second, so loop() could miss it.
// The interrupt notes each change and its time; loop() works through the notes.
struct Change {
  uint32_t atUs;
  bool blocked;
};
const uint8_t QUEUE_SIZE = 32;
volatile Change queue[QUEUE_SIZE];
volatile uint8_t head = 0;   // only the interrupt writes this
volatile uint8_t tail = 0;   // only loop() writes this
volatile bool overflowed = false;

BeamGate gate(MIN_BLOCKED_US);
uint32_t lightOnAtMs = 0;
bool lightOn = false;

void IRAM_ATTR onBeamChange() {
  uint8_t next = (head + 1) % QUEUE_SIZE;
  if (next == tail) {   // full: say so rather than miscount quietly
    overflowed = true;
    return;
  }
  queue[head].atUs = micros();
  queue[head].blocked = digitalRead(BEAM_PIN) == LOW;
  head = next;
}

void setup() {
  Serial.begin(115200);
  pinMode(LIGHT_PIN, OUTPUT);
  pinMode(BEAM_PIN, INPUT_PULLUP);   // the receiver can only pull the wire LOW
  attachInterrupt(digitalPinToInterrupt(BEAM_PIN), onBeamChange, CHANGE);

  while (!Serial && millis() < 3000) {}   // give the serial monitor a moment
  Serial.println("Stage 1: roll a marble through the beam");
  if (digitalRead(BEAM_PIN) == LOW) {
    Serial.println("The beam looks blocked: check the wiring and line up the two halves");
  }
}

void loop() {
  while (tail != head) {
    uint32_t atUs = queue[tail].atUs;
    bool blocked = queue[tail].blocked;
    tail = (tail + 1) % QUEUE_SIZE;

    if (gate.change(blocked, atUs)) {
      digitalWrite(LIGHT_PIN, HIGH);
      lightOn = true;
      lightOnAtMs = millis();
      Serial.print("marble ");
      Serial.print(gate.count());
      Serial.print(": blocked the beam for ");
      Serial.print(gate.lastBlockedUs() / 1000.0, 1);
      Serial.println(" ms");
    }
  }

  if (overflowed) {
    overflowed = false;
    Serial.println("Too many changes at once: the count may be wrong");
  }

  if (lightOn && millis() - lightOnAtMs >= LIGHT_ON_MS) {
    digitalWrite(LIGHT_PIN, LOW);
    lightOn = false;
  }
}
