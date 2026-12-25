// beam_gate.h: turns "beam blocked / beam clear" changes into marbles.
//
// No Arduino code in here, so it can be tested on a laptop: make test.
#pragma once
#include <stdint.h>

class BeamGate {
 public:
  // Anything shorter than minBlockedUs is treated as electrical noise.
  explicit BeamGate(uint32_t minBlockedUs) : minBlockedUs_(minBlockedUs) {}

  // Call on every change of the beam, with the time in microseconds.
  // Returns true when a marble has just finished passing.
  bool change(bool blocked, uint32_t nowUs) {
    if (blocked == blocked_) return false;   // nothing new
    blocked_ = blocked;
    if (blocked) {                           // front edge of the marble
      blockedAtUs_ = nowUs;
      return false;
    }
    // Subtracting still works when micros() wraps round after about 71 minutes.
    uint32_t width = nowUs - blockedAtUs_;
    if (width < minBlockedUs_) return false;
    lastBlockedUs_ = width;
    count_++;
    return true;
  }

  uint32_t count() const { return count_; }
  uint32_t lastBlockedUs() const { return lastBlockedUs_; }

 private:
  uint32_t minBlockedUs_;
  uint32_t blockedAtUs_ = 0;
  uint32_t lastBlockedUs_ = 0;
  uint32_t count_ = 0;
  bool blocked_ = false;
};
