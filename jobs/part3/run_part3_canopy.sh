#!/usr/bin/env bash

K="${1:-5}"
MAX_ITERS="${2:-40}"
EPS="${3:-0.001}"
T1="${4:-10}"   # documented
T2="${5:-5}"

HADOOP=/opt/hadoop-3.3.1/bin/hadoop
STREAMING=/opt/hadoop-3.3.1/share/hadoop/tools/lib/hadoop-streaming-3.3.1.jar

INPUT_HDFS=/user/root/input/data_points.txt
OUT_BASE=/user/root/outputs/part3
CANOPY_OUT="$OUT_BASE/canopy"
KMEANS_OUT="$OUT_BASE/kmeans"

mkdir -p /tmp/part3
rm -f /tmp/part3/centroids_prev.txt /tmp/part3/centroids_cur.txt /tmp/part3/centroids.txt /tmp/part3/shift.py

# --- helper script to compute max centroid shift ---
cat > /tmp/part3/shift.py <<'PY'
import math, sys

def load(path):
    pts = []
    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            a, b = line.split(",", 1)
            pts.append((float(a), float(b)))
    return pts

prev_path, cur_path = sys.argv[1], sys.argv[2]
a = load(prev_path)
b = load(cur_path)

m = min(len(a), len(b))
mx = 0.0
for i in range(m):
    dx = a[i][0] - b[i][0]
    dy = a[i][1] - b[i][1]
    mx = max(mx, math.sqrt(dx*dx + dy*dy))

print(mx)
PY

# 0) Canopy pre-processing
$HADOOP fs -rm -r -f "$CANOPY_OUT" >/dev/null 2>&1 || true

echo "[part3] Canopy pre-processing: T1=$T1 T2=$T2 (metric=manhattan)"
$HADOOP jar "$STREAMING" \
  -files mapper_canopy.py,reducer_canopy.py \
  -cmdenv STAGE=canopy \
  -cmdenv T1="$T1" \
  -cmdenv T2="$T2" \
  -cmdenv CANOPY_METRIC=manhattan \
  -cmdenv MAX_CENTERS=5000 \
  -mapper "python3 mapper_canopy.py" \
  -reducer "python3 reducer_canopy.py" \
  -input "$INPUT_HDFS" \
  -output "$CANOPY_OUT"

# Avoid broken-pipe from "head" by using awk instead
$HADOOP fs -cat "$CANOPY_OUT/part-00000" | awk -v k="$K" 'NR<=k{print}' > /tmp/part3/centroids_prev.txt
echo "[init] first $K canopy centers (cx,cy):"
cat /tmp/part3/centroids_prev.txt

# 1) Iterative k-means
iters_run=0
start_ts=$(date +%s)

for ((iter=0; iter<MAX_ITERS; iter++)); do
  out_dir="$KMEANS_OUT/iter_$iter"
  $HADOOP fs -rm -r -f "$out_dir" >/dev/null 2>&1 || true

  cp /tmp/part3/centroids_prev.txt /tmp/part3/centroids.txt

  iter_start=$(date +%s)
  echo "[iter $iter] running k-means..."

  $HADOOP jar "$STREAMING" \
    -files mapper_canopy.py,reducer_canopy.py,/tmp/part3/centroids.txt \
    -cmdenv STAGE=kmeans \
    -cmdenv KMEANS_METRIC=euclid_sq \
    -mapper "python3 mapper_canopy.py" \
    -reducer "python3 reducer_canopy.py" \
    -input "$INPUT_HDFS" \
    -output "$out_dir"

  $HADOOP fs -cat "$out_dir/part-00000" | sort -n -k1,1 | cut -f2 > /tmp/part3/centroids_cur.txt

  shift=$(python3 /tmp/part3/shift.py /tmp/part3/centroids_prev.txt /tmp/part3/centroids_cur.txt)

  iter_end=$(date +%s)
  iters_run=$((iter+1))
  echo "[iter $iter] time=$((iter_end-iter_start))s shift=$shift"

  awk -v s="$shift" -v e="$EPS" 'BEGIN{exit !(s<e)}' && break

  mv /tmp/part3/centroids_cur.txt /tmp/part3/centroids_prev.txt
done

end_ts=$(date +%s)
echo "==================="
echo "[done] iterations_run=$iters_run total_time=$((end_ts-start_ts))s"
echo "[final centroids] (cx,cy):"
cat /tmp/part3/centroids_cur.txt 2>/dev/null || cat /tmp/part3/centroids_prev.txt