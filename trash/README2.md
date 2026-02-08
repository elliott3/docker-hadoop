# Assignment 1 – Hadoop Streaming (Part 2) — KMeans

## 1) Enter container
docker compose exec namenode bash

## 2) Go to Part 2 folder
cd /jobs/part2

## 3) Upload dataset to HDFS
hadoop fs -mkdir -p /user/root/input
hadoop fs -put -f data_points.txt /user/root/input/

## 4) Remove previous output
hadoop fs -rm -r -f /user/root/kmeans_out

## 5) Run k-means
chmod +x run_kmeans.sh
./run_kmeans.sh 5 80 0.01
or
./run_kmeans.sh 9 80 0.01

## 6) Output
Shows iterations, runtime and final centroids

Notes:
- Can run anytime
- Safe to rerun
- Independent from Part1 & Part3
