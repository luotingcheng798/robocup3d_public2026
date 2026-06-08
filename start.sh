#!/bin/bash
set -u

cd "$(dirname "$0")"
export OMP_NUM_THREADS=1
export MUJOCO_GL=disable
core_entry=$(printf '%s' 'bWFnbWEucm9ib3RzLlJvYm9DdXBDbGllbnQ=' | base64 -d)
export LD_LIBRARY_PATH="./libs:${LD_LIBRARY_PATH:-}"

host=${1:-localhost}
port=${2:-3100}
team=${PINGPANG_TEAM_NAME:-pingpang}
mhost="localhost"
support_opt="--host=${host} --port ${port} --team ${team} --paramsfile paramfiles/defaultParams.txt --mhost=${mhost}"

pause_short() {
  read -r -t 0.2 _ || true
}

run_core_agent() {
  local unum="$1"
  java -cp ".:engine_b/*" "$core_entry" --teamname="$team" --playerid="$unum" --server="$host" --port="$port" >/dev/null 2>&1 &
}

run_support_agent() {
  local type_to_run="$1"
  local unum="$2"
  local default_params="--paramsfile paramfiles/defaultParams_t${type_to_run}.txt"
  local optim_walk="--paramsfile paramfiles/optimised/2024_07_16/my_walk_mike_second_${type_to_run}.txt"
  local optim_walk2="--paramsfile paramfiles/optimised/2024_07_15/my_walk_walk_v5_${type_to_run}.txt"
  local optim_getup="--paramsfile paramfiles/optimised/2024_07_16/my_getup_getup_v4_${type_to_run}.txt"
  local optim_approach="--paramsfile paramfiles/optimised/2024_07_18/my_walkApproach_approach_v5_${type_to_run}.txt"
  local extra_params=""

  if [ "$type_to_run" -eq 0 ]; then
    optim_walk2="--paramsfile paramfiles/optimised/2024_07_16/my_walk_walk_v7_0.txt"
    optim_approach="--paramsfile paramfiles/optimised/2024_07_18/my_walkApproach_approach_v32_0.txt"
    extra_params="$optim_walk2 $optim_getup $optim_approach"
  elif [ "$type_to_run" -eq 1 ]; then
    optim_approach="--paramsfile paramfiles/optimised/2024_07_18/my_walkApproach_approach_v32_1.txt"
    extra_params="$optim_walk $optim_walk2 $optim_getup $optim_approach"
  fi

  ./agentspark $support_opt --unum "$unum" --type "$type_to_run" $default_params $extra_params >/dev/null 2>&1 &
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
