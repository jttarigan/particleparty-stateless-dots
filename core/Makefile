# Host build of the simulation core + tests (macOS/Linux, clang or gcc).
# No -ffast-math and no FMA contraction: bitwise reproducibility across builds and platforms.
CXX      ?= clang++
CXXFLAGS ?= -std=c++17 -O2 -ffp-contract=off -Wall -Wextra -Wno-unused-parameter -Iinclude
SRCS     := $(wildcard src/*.cpp)
BUILD    := build

all: $(BUILD)/pp_tests $(BUILD)/pp_headless

$(BUILD)/pp_tests: $(SRCS) tests/determinism_test.cpp src/*.h include/pp/*.h
	@mkdir -p $(BUILD)
	$(CXX) $(CXXFLAGS) $(SRCS) tests/determinism_test.cpp -o $@

$(BUILD)/pp_headless: $(SRCS) tests/headless_run.cpp src/*.h include/pp/*.h
	@mkdir -p $(BUILD)
	$(CXX) $(CXXFLAGS) $(SRCS) tests/headless_run.cpp -o $@

test: $(BUILD)/pp_tests
	./$(BUILD)/pp_tests

clean:
	rm -rf $(BUILD)

.PHONY: all test clean
