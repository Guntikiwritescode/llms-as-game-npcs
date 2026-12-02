#!/bin/bash
# Builds research/probe/twprobe.dylib (the probe) and testhost (its test program).
set -e
cd "$(dirname "$0")"
clang -arch arm64 -O2 -Wall -Wno-unused-function -dynamiclib -o twprobe.dylib twprobe.c
clang++ -arch arm64 -O0 -std=c++17 -o testhost testhost.cpp
