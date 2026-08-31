#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/history.sh
# Per-finding execution history tracking.
# Records every time a finding is evaluated and enables trend analysis.
# ==============================================================================

HISTORY_DIR="${HISTORY_DIR:-${STIG_FRAMEWORK_DIR}/state/history}"

# Records a finding evaluation result to its per-finding history file
# Usage: record_finding_history <finding_id> <run_id> <mode> <status> <details>
record_finding_history() {
    local finding_id="$1"
    local run_id="$2"
    local mode="$3"
    local status="$4"
    local details="${5:-}"

    ensure_dir "${HISTORY_DIR}" 0750

    local hist_file="${HISTORY_DIR}/${finding_id}.jsonl"
    local ts
    ts="$(get_iso_timestamp)"

    local safe_details
    safe_details="$(json_escape "${details}")"
    local safe_fid
    safe_fid="$(json_escape "${finding_id}")"

    printf '{"timestamp":"%s","run_id":"%s","mode":"%s","status":"%s","host":"%s","details":"%s"}\n' \
        "${ts}" "${run_id}" "${mode}" "${status}" \
        "${DETECTED_HOSTNAME:-localhost}" "${safe_details}" \
        >> "${hist_file}"
}

# Reads last N history entries for a finding
# Usage: get_finding_history <finding_id> [N]
# Outputs JSON lines on stdout
get_finding_history() {
    local finding_id="$1"
    local last_n="${2:-10}"
    local hist_file="${HISTORY_DIR}/${finding_id}.jsonl"

    if [[ ! -f "${hist_file}" ]]; then
        echo "[]"
        return 0
    fi

    # Read last N lines and wrap in JSON array
    local entries
    entries="$(tail -n "${last_n}" "${hist_file}")"

    if [[ -z "${entries}" ]]; then
        echo "[]"
        return 0
    fi

    echo "["
    local lines total_lines line_num=0
    total_lines="$(echo "${entries}" | wc -l | tr -d ' ')"
    while IFS= read -r line; do
        line_num=$((line_num + 1))
        if [[ ${line_num} -lt ${total_lines} ]]; then
            echo "  ${line},"
        else
            echo "  ${line}"
        fi
    done <<< "${entries}"
    echo "]"
}

# Returns a trend assessment for a finding based on its last N evaluations
# Usage: get_finding_trend <finding_id> [N]
# Outputs: IMPROVING | DEGRADING | STABLE | INSUFFICIENT_DATA
get_finding_trend() {
    local finding_id="$1"
    local look_back="${2:-5}"
    local hist_file="${HISTORY_DIR}/${finding_id}.jsonl"

    if [[ ! -f "${hist_file}" ]]; then
        echo "INSUFFICIENT_DATA"
        return 0
    fi

    local total_entries
    total_entries="$(wc -l < "${hist_file}" 2>/dev/null || echo 0)"

    if [[ ${total_entries} -lt 2 ]]; then
        echo "INSUFFICIENT_DATA"
        return 0
    fi

    # Read last N statuses
    local statuses
    statuses="$(tail -n "${look_back}" "${hist_file}" | grep -oE '"status":"[^"]*"' | sed 's/"status":"//;s/"//')"

    local positive=0 negative=0
    while IFS= read -r st; do
        case "${st}" in
            compliant|remediated|not_applicable) positive=$((positive + 1)) ;;
            open|failed)                         negative=$((negative + 1)) ;;
        esac
    done <<< "${statuses}"

    if [[ ${positive} -gt ${negative} ]]; then
        echo "IMPROVING"
    elif [[ ${negative} -gt ${positive} ]]; then
        echo "DEGRADING"
    else
        echo "STABLE"
    fi
}

# Returns a compact summary of all findings with history data
# Usage: get_history_summary
# Outputs JSON array with trend per finding
get_history_summary() {
    if [[ ! -d "${HISTORY_DIR}" ]]; then
        echo "[]"
        return 0
    fi

    local first=true
    echo "["
    while IFS= read -r -d '' hist_file; do
        local fid
        fid="$(basename "${hist_file}" .jsonl)"
        local trend
        trend="$(get_finding_trend "${fid}")"
        local last_status last_ts
        last_status="$(tail -n1 "${hist_file}" | grep -oE '"status":"[^"]*"' | sed 's/"status":"//;s/"//' || echo "unknown")"
        last_ts="$(tail -n1 "${hist_file}" | grep -oE '"timestamp":"[^"]*"' | sed 's/"timestamp":"//;s/"//' || echo "")"
        local count
        count="$(wc -l < "${hist_file}" 2>/dev/null || echo 0)"

        [[ "${first}" != "true" ]] && echo "  ,"
        printf '  {"id":"%s","trend":"%s","last_status":"%s","last_seen":"%s","evaluations":%d}\n' \
            "${fid}" "${trend}" "${last_status}" "${last_ts}" "${count}"
        first=false
    done < <(find "${HISTORY_DIR}" -name "*.jsonl" -print0 2>/dev/null)
    echo "]"
}
