// Stage 1, second sketch: is the beam lined up?
//
// The LED is on while the beam is blocked, and the serial monitor says when
// that changes. Test it with a finger, not a marble: a fast marble could slip
// past between looks, which is the problem the next sketch solves.

const int BEAM_PIN = D2;    // receiver's signal wire; LOW while the beam is blocked
const int LIGHT_PIN = D3;   // LED, through a 220 ohm resistor

int lastReading = -1;   // neither HIGH nor LOW, so the first look is always printed

void setup() {
  Serial.begin(115200);
  pinMode(LIGHT_PIN, OUTPUT);
  pinMode(BEAM_PIN, INPUT_PULLUP);        // the receiver can only pull the wire LOW
  while (!Serial && millis() < 3000) {}   // give the serial monitor a moment
}

void loop() {
  int reading = digitalRead(BEAM_PIN);
  if (reading != lastReading) {
    lastReading = reading;
    digitalWrite(LIGHT_PIN, reading == LOW ? HIGH : LOW);
    Serial.println(reading == LOW ? "blocked" : "clear");
  }
  delay(10);
}
