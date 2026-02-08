#!/usr/bin/env bash
set -euo pipefail

INPUT_HDFS="/user/root/input/data_points.txt"
OUT_BASE="/user/root/kmeans_out"
CENT_BASE="/user/root/kmeans_centroids"

K="${1:-5}"               # run: ./run_kmeans.sh 5  OR ./run_kmeans.sh 9
MAX_ITERS="${2:-20}"
EPS="${3:-0.001}"

STREAMING_JAR="/opt/hadoop-3.3.1/share/hadoop/tools/lib/hadoop-streaming-3.3.1.jar"
HADOOP_BIN="/opt/hadoop-3.3.1/bin/hadoop"

mkdir -p /tmp/kmeans

# init centroids: first K lines
echo "[init] centroids from first $K points"

set +o pipefail
hadoop fs -cat "$INPUT_HDFS" | head -n "$K" > /tmp/kmeans/centroids_0.txt || true
set -o pipefail

hadoop fs -rm -r -f "$OUT_BASE" >/dev/null 2>&1 || true
hadoop fs -rm -r -f "$CENT_BASE" >/dev/null 2>&1 || true
hadoop fs -mkdir -p "$CENT_BASE"
hadoop fs -put -f /tmp/kmeans/centroids_0.txt "$CENT_BASE/centroids_0.txt"

iter=0
start_all=$(date +%s)

while [ "$iter" -lt "$MAX_ITERS" ]; do
  echo "-------------------"
  echo "[iter $iter] k=$K"
  start_iter=$(date +%s)

  # bring current centroids local (for -files)
  hadoop fs -get -f "$CENT_BASE/centroids_${iter}.txt" /tmp/kmeans/centroids_current.txt

  # clean output dir for this iter
  hadoop fs -rm -r -f "$OUT_BASE/iter_${iter}" >/dev/null 2>&1 || true

  $HADOOP_BIN jar "$STREAMING_JAR" \
    -D mapreduce.job.reduces=1 \
    -files kmeans_mapper.py,kmeans_reducer.py,/tmp/kmeans/centroids_current.txt \
    -mapper "env CENTROIDS_PATH=centroids_current.txt python3 kmeans_mapper.py" \
    -reducer "python3 kmeans_reducer.py" \
    -input "$INPUT_HDFS" \
    -output "$OUT_BASE/iter_${iter}"

  # fetch new centroids (cluster_id cx cy count)
  hadoop fs -get -f "$OUT_BASE/iter_${iter}/part-00000" /tmp/kmeans/centroids_raw_next.txt

  # convert to "cx cy" lines in cluster order
  sort -n -k1,1 /tmp/kmeans/centroids_raw_next.txt | awk -F'\t' '{print $2" "$3}' > /tmp/kmeans/centroids_next.txt

  # compute max centroid shift
  shift=$(python3 - <<'PY'
import math
def load_xy(path):
    cs=[]
    with open(path,'r',encoding='utf-8') as f:
        for line in f:
            line=line.strip()
            if not line: continue
            line = line.replace(",", " ")
            a,b=line.split()[:2]
            cs.append((float(a),float(b)))
    return cs

old = load_xy("/tmp/kmeans/centroids_current.txt")
new = load_xy("/tmp/kmeans/centroids_next.txt")
mx=0.0
for (ox,oy),(nx,ny) in zip(old,new):
    mx=max(mx, math.sqrt((ox-nx)**2 + (oy-ny)**2))
print(mx)
PY
)

  end_iter=$(date +%s)
  echo "[iter $iter] time=$((end_iter-start_iter))s shift=$shift"

  next=$((iter+1))
  hadoop fs -put -f /tmp/kmeans/centroids_next.txt "$CENT_BASE/centroids_${next}.txt"

  # stop if converged
  if python3 - <<PY "$shift" "$EPS"
import sys
shift=float(sys.argv[1]); eps=float(sys.argv[2])
sys.exit(0 if shift < eps else 1)
PY
  then
    echo "[done] converged at iter $iter (shift < $EPS)"
    iter=$next
    break
  fi

  iter=$next
done

end_all=$(date +%s)
echo "==================="
echo "[done] iterations_run=$iter total_time=$((end_all-start_all))s"
echo "[final centroids] (cx cy):"
hadoop fs -cat "$CENT_BASE/centroids_${iter}.txt"