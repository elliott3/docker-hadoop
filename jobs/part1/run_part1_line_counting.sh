#!/usr/bin/env bash
set -euo pipefail

HADOOP=/opt/hadoop-3.3.1/bin/hadoop
STREAMING=/opt/hadoop-3.3.1/share/hadoop/tools/lib/hadoop-streaming-3.3.1.jar

IN_DIR=/user/root/input
IN_FILE=$IN_DIR/shakespeare.txt
OUT_DIR=/user/root/outputs/part1

# (re)create input folder
$HADOOP fs -mkdir -p "$IN_DIR"
$HADOOP fs -put -f shakespeare.txt "$IN_DIR"/

# clean previous output
$HADOOP fs -rm -r -f "$OUT_DIR" >/dev/null 2>&1 || true

# run streaming job
$HADOOP jar "$STREAMING" \
  -files mapper.py,reducer.py \
  -mapper "python3 mapper.py" \
  -reducer "python3 reducer.py" \
  -input "$IN_FILE" \
  -output "$OUT_DIR"

echo "[done] output:"
$HADOOP fs -cat "$OUT_DIR/part-00000"