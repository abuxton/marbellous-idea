// Stage 1, first sketch: is the LED wired up?
//
// Blinks the LED on D3 once a second. Nothing to do with the beam yet.

const int LIGHT_PIN = D3;   // LED, through a 220 ohm resistor

void setup() {
  pinMode(LIGHT_PIN, OUTPUT);
}

void loop() {
  digitalWrite(LIGHT_PIN, HIGH);
  delay(500);
  digitalWrite(LIGHT_PIN, LOW);
  delay(500);
}
