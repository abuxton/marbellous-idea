#include "../stages/01-one-beam/one_beam/beam_gate.h"
#include <cstdio>

static int failed = 0;
static void check(bool ok, const char* what) {
  if (!ok) { failed++; printf("FAIL: %s\n", what); }
}

int main() {
  BeamGate g(500);
  check(!g.change(false, 10), "a clear beam at the start is not a marble");
  check(!g.change(true, 1000), "nothing is counted until the marble is through");
  check(g.change(false, 8000), "a marble is counted when the beam clears");
  check(g.count() == 1 && g.lastBlockedUs() == 7000, "count and time are right");

  check(!g.change(true, 9000) && !g.change(false, 9499), "a blip under 500 us is ignored");
  check(g.count() == 1 && g.lastBlockedUs() == 7000, "a blip changes nothing");
  check(!g.change(true, 9600) && g.change(false, 10100), "exactly 500 us counts");

  g.change(true, 20000);
  check(!g.change(true, 21000), "a repeated blocked reading is ignored");
  check(g.change(false, 25000) && g.lastBlockedUs() == 5000, "and doesn't restart the clock");

  g.change(true, 0xFFFFF000u);
  check(g.change(false, 0x00001000u) && g.lastBlockedUs() == 0x2000, "works when the clock wraps");

  printf("beam_gate: %s\n", failed ? "failed" : "all passed");
  return failed ? 1 : 0;
}
