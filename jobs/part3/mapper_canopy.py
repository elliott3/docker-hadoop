#!/usr/bin/env python3
import os
import sys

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
    try:
        return float(parts[0]), float(parts[1])
    except ValueError:
        return None

def manhattan(p, q):
    return abs(p[0]-q[0]) + abs(p[1]-q[1])

def euclid_sq(p, q):
    dx = p[0]-q[0]
    dy = p[1]-q[1]
    return dx*dx + dy*dy

def canopy_local(points, T2, metric):
    dist = manhattan if metric == "manhattan" else euclid_sq
    candidates = points[:]
    centers = []
    while candidates:
        c = candidates.pop(0)
        centers.append(c)

        remaining = []
        for p in candidates:
            if dist(p, c) < T2:
                continue
            remaining.append(p)
        candidates = remaining

        if len(centers) >= int(os.getenv("MAX_LOCAL_CENTERS", "500")):
            break
    return centers

def load_centroids(path="centroids.txt"):
    cents = []
    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            if "\t" in line:
                _, rest = line.split("\t", 1)
            else:
                rest = line
            if "," in rest:
                a, b = rest.split(",", 1)
            else:
                parts = rest.split()
                if len(parts) < 2:
                    continue
                a, b = parts[0], parts[1]
            cents.append((float(a), float(b)))
    return cents

def main():
    stage = os.getenv("STAGE", "kmeans").strip().lower()

    pts = []
    for line in sys.stdin:
        p = parse_point(line)
        if p is not None:
            pts.append(p)

    if stage == "canopy":
        T2 = float(os.getenv("T2", "5.0"))
        metric = os.getenv("CANOPY_METRIC", "manhattan").lower()
        centers = canopy_local(pts, T2, metric)
        for (x, y) in centers:
            sys.stdout.write(f"C\t{x},{y}\n")
        return

    metric = os.getenv("KMEANS_METRIC", "euclid_sq").lower()
    dist = euclid_sq if metric in ("euclid", "euclid_sq", "euclidean", "euclidean_sq") else manhattan

    centroids = load_centroids("centroids.txt")
    if not centroids:
        return

    for (x, y) in pts:
        best_i = 0
        best_d = dist((x, y), centroids[0])
        for i in range(1, len(centroids)):
            d = dist((x, y), centroids[i])
            if d < best_d:
                best_d = d
                best_i = i
        sys.stdout.write(f"{best_i}\t{x},{y},1\n")

if __name__ == "__main__":
    main()
