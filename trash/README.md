# Assignment 1 – Hadoop Streaming (Part 1) — Line Counting

## 1) Start Hadoop cluster (host machine)
docker compose up -d

## 2) Enter NameNode container
docker compose exec namenode bash

## 3) Go to Part 1 folder
cd /jobs/part1

## 4) Upload input to HDFS
hadoop fs -mkdir -p /user/root/input
hadoop fs -put -f shakespeare.txt /user/root/input/

## 5) Remove old output
hadoop fs -rm -r -f /user/root/lines_out

## 6) Run job (script version)
chmod +x run_part1_line_counting.sh
./run_part1_line_counting.sh

## 7) Check result
hadoop fs -cat /user/root/outputs/part1/part-00000

Notes:
- Safe to rerun
- Output folder auto cleaned
- Independent from other parts
