#!/usr/bin/env python3
import os
import sys

def manhattan(p, q):
    return abs(p[0]-q[0]) + abs(p[1]-q[1])

def euclid_sq(p, q):
    dx = p[0]-q[0]
    dy = p[1]-q[1]
    return dx*dx + dy*dy

def parse_center(line: str):
    line = line.strip()
    if not line:
        return None
    try:
        _, rest = line.split("\t", 1)
        a, b = rest.split(",", 1)
        return float(a), float(b)
    except Exception:
        return None

def canopy_reduce():
    T2 = float(os.getenv("T2", "5.0"))
    metric = os.getenv("CANOPY_METRIC", "manhattan").lower()
    dist = manhattan if metric == "manhattan" else euclid_sq
    max_centers = int(os.getenv("MAX_CENTERS", "2000"))

    merged = []
    for line in sys.stdin:
        c = parse_center(line)
        if c is None:
            continue
        keep = True
        for m in merged:
            if dist(c, m) < T2:
                keep = False
                break
        if keep:
            merged.append(c)
            if len(merged) >= max_centers:
                break

    for (x, y) in merged:
        sys.stdout.write(f"{x},{y}\n")

def kmeans_reduce():
    current_id = None
    sx = sy = cnt = 0.0

    def flush(cid, sx, sy, cnt):
        if cid is None or cnt == 0:
            return
        cx = sx / cnt
        cy = sy / cnt
        sys.stdout.write(f"{cid}\t{cx},{cy}\n")

    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue
        try:
            cid, rest = line.split("\t", 1)
            x_str, y_str, _ = rest.split(",", 2)
            x = float(x_str); y = float(y_str)
        except Exception:
            continue

        if current_id is None:
            current_id = cid

        if cid != current_id:
            flush(current_id, sx, sy, cnt)
            current_id = cid
            sx = sy = cnt = 0.0

        sx += x
        sy += y
        cnt += 1.0

    flush(current_id, sx, sy, cnt)

def main():
    stage = os.getenv("STAGE", "kmeans").strip().lower()
    if stage == "canopy":
        canopy_reduce()
    else:
        kmeans_reduce()

if __name__ == "__main__":
    main()
