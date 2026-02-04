#!/usr/bin/env python3
import sys

count = 0
for _ in sys.stdin:
    count += 1

# one output per mapper
print(f"lines\t{count}")