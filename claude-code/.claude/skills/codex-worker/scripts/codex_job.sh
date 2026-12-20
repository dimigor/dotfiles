#!/usr/bin/env bash
# Run OpenAI Codex tasks as tracked background jobs through the codex plugin companion.
# Usage:
#   codex_job.sh preflight
#   codex_job.sh start <brief_file> [--read-only] [--effort <level>] [--model <name>] [--cwd <dir>]
#   codex_job.sh watch <job_id> [max_seconds]
#   codex_job.sh status <job_id>
#   codex_job.sh result <job_id>
#   codex_job.sh cancel <job_id>
set -euo pipefail

STATE_DIR="${TMPDIR:-/tmp}/codex_worker"
mkdir -p "$STATE_DIR"

companion() {
  local root
  root=$(ls -d "$HOME"/.claude/plugins/cache/openai-codex/codex/*/ 2>/dev/null | sort -V | tail -1)
  if [ -z "$root" ]; then
    echo "ERROR: the codex plugin is not installed (run /plugin and install openai-codex)" >&2
    exit 2
  fi
  node "${root}scripts/codex-companion.mjs" "$@"
}

# The companion keeps jobs per workspace (the folder it runs in), so every call about a job
# runs in the folder the job started in (recorded by start when --cwd is given).
job_companion() {
  local job_id="$1"
  shift
  local dir
  dir=$(cat "$STATE_DIR/${job_id}.cwd" 2>/dev/null || pwd)
  (cd "$dir" && companion "$@")
}

job_field() {
  local job_id="$1" field="$2"
  job_companion "$job_id" status "$job_id" --json 2>/dev/null | node -e '
    let raw = "";
    process.stdin.on("data", (c) => (raw += c));
    process.stdin.on("end", () => {
      try { process.stdout.write(String(JSON.parse(raw).job?.[process.argv[1]] ?? "")); }
      catch { process.stdout.write(""); }
    });
  ' "$field"
}

cmd_preflight() {
  local report
  report=$(companion setup --json)
  echo "$report" | node -e '
    let raw = "";
    process.stdin.on("data", (c) => (raw += c));
    process.stdin.on("end", () => {
      const r = JSON.parse(raw);
      console.log(`ready=${r.ready} codex=${r.codex?.detail ?? "?"} auth=${r.auth?.loggedIn ? "logged-in" : "NOT logged in"}`);
      process.exit(r.ready && r.auth?.loggedIn ? 0 : 1);
    });
  '
}

cmd_start() {
  local brief="${1:?brief file required}"
  shift
  [ -s "$brief" ] || { echo "ERROR: brief file $brief is missing or empty" >&2; exit 2; }
  local write_flag="--write" extra=() cwd
  cwd=$(pwd)
  while [ $# -gt 0 ]; do
    case "$1" in
      --read-only) write_flag="" ;;
      --cwd) extra+=("$1" "$2"); cwd="$2"; shift ;;
      --effort|--model) extra+=("$1" "$2"); shift ;;
      *) echo "ERROR: unknown option $1" >&2; exit 2 ;;
    esac
    shift
  done
  local out job_id
  out=$(companion task --background --fresh ${write_flag:+"$write_flag"} ${extra[@]+"${extra[@]}"} --prompt-file "$brief" 2>&1) || {
    echo "ERROR: codex task did not start: $out" >&2
    exit 1
  }
  job_id=$(echo "$out" | grep -oE 'task-[a-z0-9]+-[a-z0-9]+' | head -1)
  [ -n "$job_id" ] || { echo "ERROR: no job id in output: $out" >&2; exit 1; }
  echo "$job_id" > "${brief}.job"
  echo "$cwd" > "$STATE_DIR/${job_id}.cwd"
  echo "JOB_ID=$job_id"
  echo "LOG=$(job_field "$job_id" logFile)"
}

print_new_log_lines() {
  local job_id="$1" log="$2" offset_file="$STATE_DIR/${job_id}.offset"
  [ -f "$log" ] || return 0
  local offset size
  offset=$(cat "$offset_file" 2>/dev/null || echo 0)
  size=$(wc -c < "$log" | tr -d ' ')
  [ "$size" -gt "$offset" ] || return 0
  tail -c +"$((offset + 1))" "$log" | head -c "$((size - offset))" \
    | grep -E '^\[[0-9T:.-]+Z\]' \
    | sed -E 's/^\[[0-9-]+T([0-9:]+)\.[0-9]+Z\]/[\1]/' \
    | cut -c1-220 || true
  echo "$size" > "$offset_file"
}

cmd_watch() {
  local job_id="${1:?job id required}" max="${2:-540}" start status log
  start=$(date +%s)
  while :; do
    status=$(job_field "$job_id" status)
    log=$(job_field "$job_id" logFile)
    print_new_log_lines "$job_id" "$log"
    if [ -n "$log" ] && grep -q "usage limit" "$log" 2>/dev/null; then
      echo "USAGE_LIMIT: $(grep -m1 -o 'try again at[^.]*' "$log" || echo 'see log')"
    fi
    case "$status" in
      completed|failed|cancelled)
        echo "JOB_STATUS=$status"
        return 0
        ;;
      "")
        echo "JOB_STATUS=unknown (no job $job_id)"
        return 1
        ;;
    esac
    if [ $(( $(date +%s) - start )) -ge "$max" ]; then
      echo "JOB_STATUS=$status (still working, watch again)"
      return 0
    fi
    sleep 5
  done
}

case "${1:-}" in
  preflight) shift; cmd_preflight "$@" ;;
  start) shift; cmd_start "$@" ;;
  watch) shift; cmd_watch "$@" ;;
  status) shift; job_companion "${1:?job id required}" status "$1" ;;
  result) shift; job_companion "${1:?job id required}" result "$1" ;;
  cancel) shift; job_companion "${1:?job id required}" cancel "$1" ;;
  *) sed -n '2,9p' "$0"; exit 2 ;;
esac
