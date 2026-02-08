#!/usr/bin/env python3
import os, sys, math

def parse_point(line: str):
    line = line.strip()
    if not line:
        return None
    if "," in line:
        parts = line.split(",")
    else:
        parts = line.split()
    if len(parts) < 2:
        return None
    return float(parts[0]), float(parts[1])

def load_centroids(path: str):
    cs = []
    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            x, y = parse_point(line)
            cs.append((x, y))
    return cs

def dist2(a, b):
    dx = a[0] - b[0]
    dy = a[1] - b[1]
    return dx*dx + dy*dy  # Euclidean squared (faster, same argmin)

centroid_path = os.environ.get("CENTROIDS_PATH")
if not centroid_path:
    print("Missing CENTROIDS_PATH env var", file=sys.stderr)
    sys.exit(2)

centroids = load_centroids(centroid_path)

for line in sys.stdin:
    p = parse_point(line)
    if p is None:
        continue

    best_i = 0
    best_d = dist2(p, centroids[0])
    for i in range(1, len(centroids)):
        d = dist2(p, centroids[i])
        if d < best_d:
            best_d = d
            best_i = i

    # key=cluster_id, value = x \t y \t 1
    print(f"{best_i}\t{p[0]}\t{p[1]}\t1")