#!/usr/bin/env python3
import sys

cur_k = None
sx = sy = cnt = 0.0

def emit(k, sx, sy, cnt):
    if cnt == 0:
        return
    cx = sx / cnt
    cy = sy / cnt
    # output: cluster_id \t cx \t cy \t count
    print(f"{k}\t{cx}\t{cy}\t{int(cnt)}")

for line in sys.stdin:
    line = line.strip()
    if not line:
        continue
    k, x, y, c = line.split("\t")
    k = int(k)
    x = float(x)
    y = float(y)
    c = float(c)

    if cur_k is None:
        cur_k = k

    if k != cur_k:
        emit(cur_k, sx, sy, cnt)
        cur_k = k
        sx = sy = cnt = 0.0

    sx += x
    sy += y
    cnt += c

if cur_k is not None:
    emit(cur_k, sx, sy, cnt)