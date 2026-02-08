## Project Reproducibility

- All runtime screenshots and execution outputs are stored in:  
  `docker-hadoop/screenshots`

- All commands used to run the MapReduce jobs are documented in:  
  `docker-hadoop/README.md`

- All source code files for this project are located in:  
  `docker-hadoop/jobs`

## Assignment 1 — Hadoop Streaming (Parts 1–3)

This README merges **Part 1**, **Part 2**, and **Part 3** instructions.
Each part is **independent**, can be run in **any order**, and is **safe to rerun** (scripts remove previous HDFS outputs).

---

### Common Setup

#### Start Hadoop cluster (host machine)

```bash
docker compose up -d
```

#### Enter the NameNode container

```bash
docker compose exec namenode bash
```

From this point on, commands run **inside the container**.

---

# Hadoop Streaming (Part 1) — Line Counting

### 1) Start Hadoop cluster (host machine)
```bash
docker compose up -d
```

### 2) Enter NameNode container
```bash
docker compose exec namenode bash
```

### 3) Go to Part 1 folder
```bash
cd /jobs/part1
```

### 4) Upload input to HDFS
```bash
hadoop fs -mkdir -p /user/root/input
```
```bash
hadoop fs -put -f shakespeare.txt /user/root/input/
```

### 5) Remove old output
```bash
hadoop fs -rm -r -f /user/root/lines_out
```

### 6) Run job (script version)
```bash
chmod +x run_part1_line_counting.sh
```
```bash
./run_part1_line_counting.sh
```

### 7) Check result
```bash
hadoop fs -cat /user/root/outputs/part1/part-00000
```

Notes:
- Safe to rerun
- Output folder auto cleaned
- Independent from other parts

---

# Hadoop Streaming (Part 2) — KMeans

### 1) Enter container
```bash
docker compose exec namenode bash
```

### 2) Go to Part 2 folder
```bash
cd /jobs/part2
```

### 3) Upload dataset to HDFS
```bash
hadoop fs -mkdir -p /user/root/input
```
```bash
hadoop fs -put -f data_points.txt /user/root/input/
```

### 4) Remove previous output
```bash
hadoop fs -rm -r -f /user/root/kmeans_out
```

### 5) Run k-means
```bash
chmod +x run_kmeans.sh
```
```bash
./run_kmeans.sh 5 80 0.01
```
or
```bash
./run_kmeans.sh 9 80 0.01
```

### 6) Output
Shows iterations, runtime and final centroids

Notes:
- Can run anytime
- Safe to rerun
- Independent from Part1 & Part3

---

# Hadoop Streaming (Part 3) — Canopy + KMeans

### 1) Enter container
```bash
docker compose exec namenode bash
```

### 2) Go to Part 3 folder
```bash
cd /jobs/part3
```

### 3) Upload dataset to HDFS
```bash
hadoop fs -mkdir -p /user/root/input
```
```bash
hadoop fs -put -f data_points.txt /user/root/input/
```

### 4) Remove previous output
```bash
hadoop fs -rm -r -f /user/root/part3_out >/dev/null 2>&1 || true
```

### 5) Run canopy + kmeans
```bash
chmod +x run_part3_canopy.sh
```
```bash
./run_part3_canopy.sh 9 80 0.01 10 5
```

Parameters:
k          = number of clusters
max_iters  = maximum k-means iterations
epsilon    = convergence threshold
T1 / T2    = canopy radius (T1 > T2)

Notes:
- Fully independent from Part 1 and Part 2
- Safe to run multiple times
- Demonstrates canopy optimization before k-means