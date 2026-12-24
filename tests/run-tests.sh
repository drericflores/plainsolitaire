#!/bin/bash
# Rules tests: deal, draw, undo, every kind of move, win.  Needs the plainasm folder next to this one.
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
PLAINASM="${PLAINASM:-$PWD/../plainasm}"
mkdir -p build
python3 "$PLAINASM/compiler/pasmc.py" tests/core_test.pasm -o build/core_test.s || exit 1
nasm -f elf64 build/core_test.s -o build/core_test.o && gcc build/core_test.o -o build/core_test && build/core_test
