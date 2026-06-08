#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
export LD_LIBRARY_PATH="${SCRIPT_DIR}/libs:${LD_LIBRARY_PATH:-}"
export OMP_NUM_THREADS=1
export MUJOCO_GL=disable

host=${1:-localhost}
port=${2:-3100}
team=${PINGPANG_TEAM_NAME:-pingpang}
mhost="localhost"

DATA_DIR=${ROBOCUP3D_DATA_DIR:-$SCRIPT_DIR}

if [ ! -x "${SCRIPT_DIR}/agentspark" ]; then
  echo "error: agentspark is missing or not executable."
  exit 1
fi

if [ ! -d "${DATA_DIR}" ]; then
  echo "error: data dir not found: ${DATA_DIR}."
  exit 1
fi

required_files=(
  "${DATA_DIR}/paramfiles/defaultParams.txt"
  "${DATA_DIR}/paramfiles/defaultParams_t0.txt"
  "${DATA_DIR}/paramfiles/defaultParams_t1.txt"
  "${DATA_DIR}/paramfiles/defaultParams_t2.txt"
  "${DATA_DIR}/paramfiles/defaultParams_t3.txt"
  "${DATA_DIR}/paramfiles/defaultParams_t4.txt"
  "${DATA_DIR}/paramfiles/optimised/2024_07_16/my_walk_mike_second_0.txt"
)
for f in "${required_files[@]}"; do
  if [ ! -f "$f" ]; then
    echo "error: missing dependency file $f"
    echo "Hint: put full resources to ROBOCUP3D_DATA_DIR or clone robocup3d_team2026 for them."
    exit 1
  fi
done

core_entry=$(printf '%s' 'bWFnbWEucm9ib3RzLlJvYm9DdXBDbGllbnQ=' | base64 -d)
support_opt="--host=${host} --port ${port} --team ${team} --paramsfile ${DATA_DIR}/paramfiles/defaultParams.txt --mhost=${mhost}"

pause_short() {
  read -r -t 0.2 _ || true
}

run_core_agent() {
  local unum="$1"
  java -cp "${SCRIPT_DIR}/engine_b/*" "$core_entry" --teamname="$team" --playerid="$unum" --server="$host" --port="$port" >/dev/null 2>&1 &
}

run_support_agent() {
  local type_to_run="$1"
  local unum="$2"
  local default_params="--paramsfile ${DATA_DIR}/paramfiles/defaultParams_t${type_to_run}.txt"

  local extra_params="--paramsfile ${DATA_DIR}/paramfiles/optimised/2024_07_16/my_walk_mike_second_${type_to_run}.txt"
  local extra_walk="--paramsfile ${DATA_DIR}/paramfiles/optimised/2024_07_15/my_walk_walk_v5_${type_to_run}.txt"
  local extra_getup="--paramsfile ${DATA_DIR}/paramfiles/optimised/2024_07_16/my_getup_getup_v4_${type_to_run}.txt"
  local extra_approach="--paramsfile ${DATA_DIR}/paramfiles/optimised/2024_07_18/my_walkApproach_approach_v5_${type_to_run}.txt"

  if [ "$type_to_run" -eq 0 ]; then
    extra_walk="--paramsfile ${DATA_DIR}/paramfiles/optimised/2024_07_16/my_walk_walk_v7_0.txt"
    extra_approach="--paramsfile ${DATA_DIR}/paramfiles/optimised/2024_07_18/my_walkApproach_approach_v32_0.txt"
  elif [ "$type_to_run" -eq 1 ]; then
    extra_approach="--paramsfile ${DATA_DIR}/paramfiles/optimised/2024_07_18/my_walkApproach_approach_v32_1.txt"
  fi

  "${SCRIPT_DIR}/agentspark" $support_opt --unum "$unum" --type "$type_to_run" $default_params $extra_params $extra_walk $extra_getup $extra_approach >/dev/null 2>&1 &
}

for i in {1..7}; do
  run_core_agent "$i"
  pause_short

done

run_support_agent 0 8
pause_short
run_support_agent 1 9
pause_short
run_support_agent 1 10
pause_short
run_support_agent 1 11
