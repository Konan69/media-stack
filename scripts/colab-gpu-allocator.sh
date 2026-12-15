#!/usr/bin/env bash
# Wait for and allocate a Google Colab GPU runtime via colab-cli without
# creating duplicate or overlapping sessions.
set -euo pipefail

VERSION="1.0.0"

SESSION="${COLAB_SESSION:-colab-gpu}"
HIGH_MEM=0
ALLOW_OTHER_SESSIONS=0
PROBE=0
QUIET=0
CAPACITY_RETRY_SECONDS="${COLAB_RETRY_WAIT:-30}"
REFUSAL_RETRY_SECONDS="${COLAB_REFUSAL_WAIT:-120}"
REQUEST_TIMEOUT="${COLAB_CLI_REQUEST_TIMEOUT:-45}"
ASSIGNMENT_RETRIES="${COLAB_CLI_ASSIGN_RETRIES:-0}"
MAX_ATTEMPTS=0
LOCK_FILE=""
ACCELERATORS=()

usage() {
    cat <<'EOF'
Usage: colab-gpu-allocator.sh [OPTIONS] [GPU ...]

Wait for and allocate a Google Colab GPU runtime using colab-cli without
creating overlapping runtimes.

Arguments:
  GPU ...                    Priority-ordered list of GPUs to request.
                             Supported: H100, G4, A100, L4, T4
                             Default: H100 G4 A100

Options:
  -s, --session NAME         Colab session name (default: colab-gpu or $COLAB_SESSION)
      --high-mem             Request a high-RAM machine shape
      --allow-other-sessions Allow allocating even if another session is active
      --probe                Run nvidia-smi readiness probe after allocation
      --retry-wait SEC       Seconds between capacity retry cycles (default: 30)
      --refusal-wait SEC     Initial backoff seconds on 429/refusal (default: 120)
      --request-timeout SEC  Per-request CLI timeout in seconds (default: 45)
      --max-attempts N       Max retry cycles before giving up, 0 = unlimited (default: 0)
      --lock-file PATH       Lock file path to prevent concurrent allocators
  -q, --quiet                Suppress informational logs
  -v, --version              Print version and exit
  -h, --help                 Show this help message and exit

Exit codes:
  0  Session allocated or already active
  1  Allocation failed, denied for all GPUs, max attempts reached, or session conflict
  2  Invalid arguments or missing dependencies

Examples:
  ./colab-gpu-allocator.sh -s train-run A100 G4 L4
  ./colab-gpu-allocator.sh --session my-job --high-mem --probe A100
  ./colab-gpu-allocator.sh -s quick-test --max-attempts 5 L4 T4
EOF
}

log() {
    ((QUIET)) && return 0
    printf '[%s] %s\n' "$(date -Is)" "$*"
}

err() {
    printf '[%s] ERROR: %s\n' "$(date -Is)" "$*" >&2
}

is_uint() {
    [[ "$1" =~ ^[0-9]+$ ]]
}

while (($# > 0)); do
    case "$1" in
        -s|--session)
            (($# >= 2)) || { err "Missing value for $1"; exit 2; }
            SESSION="$2"
            shift 2
            ;;
        --high-mem)
            HIGH_MEM=1
            shift
            ;;
        --allow-other-sessions)
            ALLOW_OTHER_SESSIONS=1
            shift
            ;;
        --probe)
            PROBE=1
            shift
            ;;
        --retry-wait)
            (($# >= 2)) && is_uint "$2" || { err "$1 requires a non-negative integer"; exit 2; }
            CAPACITY_RETRY_SECONDS="$2"
            shift 2
            ;;
        --refusal-wait)
            (($# >= 2)) && is_uint "$2" || { err "$1 requires a non-negative integer"; exit 2; }
            REFUSAL_RETRY_SECONDS="$2"
            shift 2
            ;;
        --request-timeout)
            (($# >= 2)) && is_uint "$2" && (($2 > 0)) || { err "$1 requires a positive integer"; exit 2; }
            REQUEST_TIMEOUT="$2"
            shift 2
            ;;
        --max-attempts)
            (($# >= 2)) && is_uint "$2" || { err "$1 requires a non-negative integer"; exit 2; }
            MAX_ATTEMPTS="$2"
            shift 2
            ;;
        --lock-file)
            (($# >= 2)) || { err "Missing value for $1"; exit 2; }
            LOCK_FILE="$2"
            shift 2
            ;;
        -q|--quiet)
            QUIET=1
            shift
            ;;
        -v|--version)
            printf 'colab-gpu-allocator %s\n' "$VERSION"
            exit 0
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --)
            shift
            ACCELERATORS+=("$@")
            break
            ;;
        -*)
            err "Unknown option: $1"
            usage >&2
            exit 2
            ;;
        *)
            ACCELERATORS+=("$1")
            shift
            ;;
    esac
done

if (("${#ACCELERATORS[@]}" == 0)); then
    ACCELERATORS=(H100 G4 A100)
fi

if ! command -v colab >/dev/null 2>&1; then
    err "'colab' CLI not found in PATH. Install colab-cli first."
    exit 2
fi

run_with_timeout() {
    local secs="$1"
    shift
    if command -v timeout >/dev/null 2>&1; then
        timeout -k 3 "$secs" "$@"
    else
        "$@"
    fi
}

# Prevent duplicate concurrent allocators for the same session.
if [[ -z "$LOCK_FILE" ]]; then
    safe_session="${SESSION//[^A-Za-z0-9._-]/_}"
    LOCK_FILE="${XDG_RUNTIME_DIR:-/tmp}/colab-gpu-allocator-${safe_session}.lock"
fi

if command -v flock >/dev/null 2>&1; then
    exec 9>"$LOCK_FILE"
    flock -n 9 || { err "An allocator is already running for session '$SESSION' ($LOCK_FILE)."; exit 1; }
else
    if ! mkdir "${LOCK_FILE}.d" 2>/dev/null; then
        err "An allocator is already running for session '$SESSION' (${LOCK_FILE}.d)."
        exit 1
    fi
    trap 'rmdir "${LOCK_FILE}.d" 2>/dev/null || true' EXIT
fi

list_sessions() {
    run_with_timeout 90 colab sessions 2>&1
}

has_other_session() {
    local sessions_out="$1"
    if grep -Fq 'No active sessions found on server.' <<< "$sessions_out"; then
        return 1
    fi
    # Check if there is at least one active session line (excluding update banners)
    grep -Eq '^\[[^]]+\][[:space:]]' <<< "$sessions_out"
}

probe_runtime() {
    ((PROBE)) || return 0
    log "Running GPU readiness probe on session '$SESSION'..."
    local attempt
    for attempt in 1 2 3 4 5; do
        if gpu_info="$(run_with_timeout 35 colab exec --session "$SESSION" --timeout 15 <<'PY'
import subprocess
subprocess.run(["nvidia-smi", "--query-gpu=name,memory.total", "--format=csv,noheader"], check=True)
PY
        )"; then
            log "GPU ready: $(tr '\n' ' ' <<< "$gpu_info" | sed 's/[[:space:]]*$//')"
            return 0
        fi
        sleep 5
    done
    err "Allocated runtime '$SESSION' failed the readiness probe."
    return 1
}

sessions="$(list_sessions)"
if grep -Fq "[$SESSION]" <<< "$sessions" || grep -Fqw "$SESSION" <<< "$sessions"; then
    log "Using existing Colab session '$SESSION'."
    probe_runtime
    exit 0
fi
if ((!ALLOW_OTHER_SESSIONS)) && has_other_session "$sessions"; then
    err "Another Colab session is already active. Pass --allow-other-sessions to override."
    exit 1
fi

assignment_timeout=$(((REQUEST_TIMEOUT + 20) * (ASSIGNMENT_RETRIES + 1)))
cycle=0

while (("${#ACCELERATORS[@]}" > 0)); do
    cycle=$((cycle + 1))
    if ((MAX_ATTEMPTS > 0 && cycle > MAX_ATTEMPTS)); then
        err "Reached max attempts ($MAX_ATTEMPTS) without allocating a GPU."
        exit 1
    fi

    retry=()
    for gpu in "${ACCELERATORS[@]}"; do
        log "Requesting $gpu for session '$SESSION' (cycle $cycle)..."
        cmd=(colab new --session "$SESSION" --gpu "$gpu")
        ((HIGH_MEM)) && cmd+=(--high-mem)

        if output="$(COLUMNS=240 COLAB_CLI_ASSIGN_RETRIES="$ASSIGNMENT_RETRIES" COLAB_CLI_REQUEST_TIMEOUT="$REQUEST_TIMEOUT" run_with_timeout "$assignment_timeout" "${cmd[@]}" 2>&1)"; then
            log "Allocated $gpu as session '$SESSION'."
            probe_runtime
            exit 0
        else
            allocation_status=$?
        fi

        # Re-check server state in case the allocation succeeded despite a CLI timeout/error.
        sessions="$(list_sessions)"
        if grep -Fq "[$SESSION]" <<< "$sessions" || grep -Fqw "$SESSION" <<< "$sessions"; then
            log "Colab confirmed session '$SESSION' after the request returned an error."
            probe_runtime
            exit 0
        fi
        if ((!ALLOW_OTHER_SESSIONS)) && has_other_session "$sessions"; then
            err "A separate Colab allocation appeared. Stopping retries to avoid duplicate runtimes."
            exit 1
        fi

        if ((allocation_status == 124)); then
            log "$gpu assignment request timed out."
            retry+=("$gpu")
            sleep 10
            continue
        fi

        case "$output" in
            *'Backend rejected accelerator'*|*'not entitled'*|*'Invalid accelerator'*)
                log "$gpu rejected for this account (quota, tier, or entitlement). Removing from retry list."
                ;;
            *'Allocation refused'*|*'429'*|*'Too Many Requests'*)
                log "$gpu temporarily refused (rate-limited). Backing off ${REFUSAL_RETRY_SECONDS}s."
                retry+=("$gpu")
                sleep "$REFUSAL_RETRY_SECONDS"
                REFUSAL_RETRY_SECONDS=$((REFUSAL_RETRY_SECONDS < 300 ? REFUSAL_RETRY_SECONDS * 2 : 600))
                ;;
            *'503'*|*'502'*|*'504'*|*'Unavailable'*|*'Bad Gateway'*|*'not available'*|*'timed out'*|*'Timeout'*|'')
                log "$gpu temporarily unavailable or timed out."
                retry+=("$gpu")
                sleep 10
                ;;
            *)
                err "Unexpected colab-cli failure (exit $allocation_status): $output"
                exit 1
                ;;
        esac
    done

    ACCELERATORS=("${retry[@]}")
    if (("${#ACCELERATORS[@]}" > 0)); then
        if ((MAX_ATTEMPTS > 0 && cycle >= MAX_ATTEMPTS)); then
            err "Reached max attempts ($MAX_ATTEMPTS) without allocating a GPU."
            exit 1
        fi
        log "Waiting ${CAPACITY_RETRY_SECONDS}s before retrying: ${ACCELERATORS[*]}"
        sleep "$CAPACITY_RETRY_SECONDS"
    fi
done

err "Colab rejected all requested GPUs for this account."
exit 1
