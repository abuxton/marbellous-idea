.PHONY: test

test:
	@mkdir -p build
	@c++ -std=c++11 -Wall -Wextra -Werror test/test_beam_gate.cpp -o build/test_beam_gate
	@./build/test_beam_gate
	@/bin/bash test/test_lessons.sh
