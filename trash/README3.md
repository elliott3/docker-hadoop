# Assignment 1 – Hadoop Streaming (Part 3) — Canopy + KMeans

## 1) Enter container
docker compose exec namenode bash

## 2) Go to Part 3 folder
cd /jobs/part3

## 3) Upload dataset to HDFS
hadoop fs -mkdir -p /user/root/input
hadoop fs -put -f data_points.txt /user/root/input/

## 4) Remove previous output
hadoop fs -rm -r -f /user/root/part3_out >/dev/null 2>&1 || true

## 5) Run canopy + kmeans
chmod +x run_part3_canopy.sh
./run_part3_canopy.sh 9 80 0.01 10 5

Parameters:
k          = number of clusters
max_iters  = maximum k-means iterations
epsilon    = convergence threshold
T1 / T2    = canopy radius (T1 > T2)

Notes:
- Fully independent from Part 1 and Part 2
- Safe to run multiple times
- Demonstrates canopy optimization before k-means