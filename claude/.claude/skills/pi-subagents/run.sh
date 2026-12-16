#!/usr/bin/env bash
# Run one task (or one follow-up) through a pi subagent on the local llama.cpp router.
#
# Usage:
#   run.sh [options] "message"
#   run.sh [options] --spec-file FILE
#
# Options:
#   --cwd DIR          directory the subagent works in (default: current directory)
#   --session ID       resume an existing pi session (answer a QUESTION or give a follow-up)
#   --model M          pi model (default: llama.cpp/qwen4-q8)
#   --thinking LEVEL   off|minimal|low|medium|high (default: low)
#   --tools LIST       comma-separated pi tool allowlist (default: pi's defaults)
#   --timeout SECS     kill the run after this long (default: 1500)
#   --name NAME        session display name for a new session
#   --rw PATH          extra path the subagent may write to (repeatable; sandbox only)
#   --no-sandbox       run pi without bubblewrap (not recommended)
#
# Sandbox (bubblewrap, on by default): the whole filesystem is read-only except
# --cwd, pi's session folder, a private /tmp and any --rw paths. Secret folders
# (~/.ssh, ~/.gnupg, pi and Claude credentials, gh config) are hidden. The
# network is shared, since pi must reach the llama.cpp router on localhost.
#
# Exit codes: 0 done, 10 question, 11 blocked, 12 finished without a report,
#             20 router not reachable, 21 bad arguments, 124 timed out, other = pi error.
set -uo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PI="${PI_BIN:-$HOME/.pi/agent/bin/pi}"
BASE_URL="${LLAMA_BASE_URL:-http://127.0.0.1:9931}"
LOG_DIR="${PI_SUBAGENT_LOG_DIR:-$HOME/.local/state/pi-subagents}"

cwd="$PWD"; session=""; model="llama.cpp/qwen4-q8"; thinking="low"; tools=""
timeout_s=1500; name=""; spec_file=""; message=""; sandbox=1; rw_paths=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --cwd) cwd="$2"; shift 2 ;;
    --session) session="$2"; shift 2 ;;
    --model) model="$2"; shift 2 ;;
    --thinking) thinking="$2"; shift 2 ;;
    --tools) tools="$2"; shift 2 ;;
    --timeout) timeout_s="$2"; shift 2 ;;
    --name) name="$2"; shift 2 ;;
    --spec-file) spec_file="$2"; shift 2 ;;
    --rw) rw_paths+=("$2"); shift 2 ;;
    --no-sandbox) sandbox=0; shift ;;
    -h|--help) sed -n '2,28p' "$0"; exit 0 ;;
    --) shift; message="$*"; break ;;
    -*) echo "run.sh: unknown option $1" >&2; exit 21 ;;
    *) message="$*"; break ;;
  esac
done

if [[ -n "$spec_file" ]]; then
  [[ -r "$spec_file" ]] || { echo "run.sh: cannot read $spec_file" >&2; exit 21; }
  message="$(cat "$spec_file")${message:+$'\n\n'$message}"
fi
[[ -n "$message" ]] || { echo "run.sh: no message or --spec-file given" >&2; exit 21; }
[[ -d "$cwd" ]] || { echo "run.sh: --cwd $cwd is not a directory" >&2; exit 21; }
cwd="$(cd "$cwd" && pwd -P)"

# Refuse to sandbox a folder that would make the sandbox pointless.
if [[ $sandbox -eq 1 ]]; then
  case "$cwd" in
    /|"$HOME"|"$HOME/.pi"*|"$HOME/.claude"*|"$HOME/.ssh"*|"$HOME/.gnupg"*)
      echo "run.sh: refusing to give the subagent write access to $cwd; use a project folder" >&2; exit 21 ;;
  esac
  command -v bwrap >/dev/null || { echo "run.sh: bwrap not installed (or use --no-sandbox)" >&2; exit 21; }
fi

# The router must be up for llama.cpp models (it loads the model on demand).
if [[ "$model" == llama.cpp/* ]] && ! curl -s -m 3 "$BASE_URL/health" | grep -q ok; then
  echo "run.sh: llama.cpp router not reachable at $BASE_URL (start it: llama service start --models-preset ~/.config/llama/models.ini)" >&2
  exit 20
fi

mkdir -p "$LOG_DIR"
log="$LOG_DIR/$(date +%Y%m%d-%H%M%S)-$$.jsonl"

args=(-p --mode json --model "$model" --thinking "$thinking"
      --append-system-prompt "$(cat "$SKILL_DIR/protocol.md")")
[[ -n "$session" ]] && args+=(--session "$session")
[[ -n "$name" && -z "$session" ]] && args+=(--name "$name")
[[ -n "$tools" ]] && args+=(--tools "$tools")

runner=()
if [[ $sandbox -eq 1 ]]; then
  agent_dir="$HOME/.pi/agent"
  sessions_dir="$agent_dir/sessions"
  mkdir -p "$sessions_dir"
  # pi writes lock and state files in its agent dir. Give it a throwaway overlay
  # (writes vanish when the run ends) so a subagent can never change pi's real
  # settings or extensions; only the sessions folder persists.
  runner=(bwrap --ro-bind / / --dev /dev --proc /proc --tmpfs /tmp
          --unshare-pid --unshare-ipc --die-with-parent --new-session
          --overlay-src "$agent_dir" --tmp-overlay "$agent_dir"
          --bind "$cwd" "$cwd" --bind "$sessions_dir" "$sessions_dir")
  for p in "${rw_paths[@]}"; do
    [[ -e "$p" ]] || { echo "run.sh: --rw $p does not exist" >&2; exit 21; }
    p="$(realpath "$p")"; runner+=(--bind "$p" "$p")
  done
  # Hide secrets from the subagent (read access would otherwise be allowed).
  for d in "$HOME/.ssh" "$HOME/.gnupg" "$HOME/.config/gh"; do
    [[ -d "$d" ]] && runner+=(--tmpfs "$d")
  done
  for f in "$HOME/.claude/.credentials.json" "$HOME/.git-credentials" "$HOME/.netrc"; do
    [[ -f "$f" ]] && runner+=(--ro-bind /dev/null "$f")
  done
  # pi's auth.json also holds cloud tokens: give pi a throwaway copy with only
  # the llama.cpp entry (the router address, no secret).
  sandbox_auth="$(mktemp "${XDG_RUNTIME_DIR:-/tmp}/pi-subagent-auth.XXXXXX")"
  trap 'rm -f "$sandbox_auth"' EXIT
  python3 -I -c '
import json, os, sys
src = os.path.expanduser("~/.pi/agent/auth.json")
try:
    data = json.load(open(src))
except Exception:
    data = {}
keep = {k: v for k, v in data.items() if k == "llama.cpp"}
json.dump(keep, open(sys.argv[1], "w"))
' "$sandbox_auth"
  chmod 600 "$sandbox_auth"
  runner+=(--bind "$sandbox_auth" "$agent_dir/auth.json")
  runner+=(--chdir "$cwd" --)
fi

start=$(date +%s)
# stdin must be closed: pi -p otherwise waits for piped input forever.
(cd "$cwd" && timeout "$timeout_s" "${runner[@]}" "$PI" "${args[@]}" "$message" < /dev/null > "$log" 2> "$log.err")
rc=$?
elapsed=$(( $(date +%s) - start ))

echo "LOG: $log"
echo "SANDBOX: $([[ $sandbox -eq 1 ]] && echo "bwrap (writable: $cwd${rw_paths[*]:+ ${rw_paths[*]}})" || echo off)"
echo "ELAPSED: ${elapsed}s"
if [[ $rc -ne 0 ]]; then
  echo "PI EXIT: $rc$([[ $rc -eq 124 ]] && echo ' (timed out)')"
  [[ -s "$log.err" ]] && { echo "STDERR:"; tail -20 "$log.err"; }
fi
python3 -I "$SKILL_DIR/summarize.py" "$log"
summary_rc=$?
[[ $rc -ne 0 ]] && exit "$rc"
exit "$summary_rc"
