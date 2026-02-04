# Assignment 1 – Hadoop Streaming (Part 1) — Minimal

---

## 1) Start Hadoop cluster (on host machine)

From the project root directory:

```bash
docker compose up -d
```

Wait until all containers are **Up**
(namenode, resourcemanager, nodemanager, datanode).

---

## 2) Enter the NameNode container

```bash
docker compose exec namenode bash
```

After this step, **all following commands are executed inside the container**
(prompt looks like `root@<container_id>:~#`).

---

## 3) Go to Part 1 directory (inside container)

The project directory `./jobs/part1` is mounted into the container as `/part1`.

```bash
cd /part1
ls -la
```

You should see:

```
shakespeare.txt
mapper.py
reducer.py
```

---

## 4) Put input file into HDFS

```bash
hadoop fs -mkdir -p /user/root/input
hadoop fs -put -f shakespeare.txt /user/root/input/
hadoop fs -ls /user/root/input
```

---

## 5) Remove existing output (if any)

```bash
hadoop fs -rm -r -f /user/root/lines_out
```

---

## 6) Run Hadoop Streaming job

```bash
/opt/hadoop-3.3.1/bin/hadoop jar \
  /opt/hadoop-3.3.1/share/hadoop/tools/lib/hadoop-streaming-3.3.1.jar \
  -files mapper.py,reducer.py \
  -mapper "python3 mapper.py" \
  -reducer "python3 reducer.py" \
  -input /user/root/input/shakespeare.txt \
  -output /user/root/lines_out
```

---

## 7) Check result

```bash
hadoop fs -ls /user/root/lines_out
hadoop fs -cat /user/root/lines_out/part-00000
```

### Expected output

```
lines	58483
```

`_SUCCESS` is a zero-byte marker file indicating the job completed successfully.

---

## Runtime Environment Notes

- Python is installed on **NodeManager**
- Hadoop version: **3.3.1**
- Streaming JAR is included in the Docker image
- No additional setup is required
