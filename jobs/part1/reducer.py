#!/usr/bin/env python3
import sys

total = 0
for line in sys.stdin:
    line = line.strip()
    if not line:
        continue
    _, v = line.split("\t", 1)
    total += int(v)

print(f"lines\t{total}")