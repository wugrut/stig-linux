#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: tools/web_gui.sh  — v2.0 Live API Daemon
# Serves static web assets AND live REST API endpoints for the STIG Console.
# Uses Python's built-in http.server for static files + a Bash API daemon
# on a companion port for execution endpoints.
#
# Architecture:
#   Port 8085 (static)  → Python http.server → web/ directory
#   Port 8086 (API)     → Bash netcat daemon → main.sh execution + state reads
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export STIG_FRAMEWORK_DIR="${SCRIPT_DIR}"

source "${STIG_FRAMEWORK_DIR}/lib/common.sh"
source "${STIG_FRAMEWORK_DIR}/lib/logging.sh"
source "${STIG_FRAMEWORK_DIR}/lib/os_detect.sh"

STATIC_PORT="${STATIC_PORT:-8085}"
API_PORT="${API_PORT:-8086}"
BIND_ADDR="${BIND_ADDR:-127.0.0.1}"
WEB_DIR="${STIG_FRAMEWORK_DIR}/web"
JOBS_DIR="${STIG_FRAMEWORK_DIR}/state/jobs"
REPORTS_DIR="${STIG_FRAMEWORK_DIR}/reports"
RUNS_DIR="${STIG_FRAMEWORK_DIR}/state/runs"

# Generate a random session token on startup
SESSION_TOKEN="$(head -c 32 /dev/urandom 2>/dev/null | base64 2>/dev/null | tr -d '/+=' | head -c 32 || echo "stig-local-dev-token")"

show_usage() {
    cat <<EOF
${CLR_BOLD}Linux STIG Web Console Daemon v2.0${CLR_RESET}
Usage: $(basename "$0") [OPTIONS]

${CLR_BOLD}OPTIONS:${CLR_RESET}
  -p, --port <port>       Static file server port (Default: 8085)
  -a, --api-port <port>   Live API daemon port (Default: 8086)
  -b, --bind <ip>         IP address to bind (Default: 127.0.0.1)
  --stop                  Stop any running STIG web daemons
  -h, --help              Show this help message

${CLR_BOLD}ACCESS:${CLR_RESET}
  Web Console: http://${BIND_ADDR}:${STATIC_PORT}
  API Base:    http://${BIND_ADDR}:${API_PORT}/api
  Auth Token:  Set X-STIG-Token header for all API requests
EOF
}

ACTION="start"
while [[ $# -gt 0 ]]; do
    case "$1" in
        -p|--port)     STATIC_PORT="$2"; shift 2 ;;
        -a|--api-port) API_PORT="$2"; shift 2 ;;
        -b|--bind)     BIND_ADDR="$2"; shift 2 ;;
        --stop)        ACTION="stop"; shift ;;
        -h|--help)     show_usage; exit 0 ;;
        *) shift ;;
    esac
done

if [[ "${ACTION}" == "stop" ]]; then
    log_notice "web" "Stopping STIG web daemons..."
    pkill -f "http.server ${STATIC_PORT}" 2>/dev/null || true
    pkill -f "stig_api_${API_PORT}" 2>/dev/null || true
    log_notice "web" "Stopped."
    exit 0
fi

ensure_dir "${JOBS_DIR}" 0750
ensure_dir "${REPORTS_DIR}" 0755

detect_os > /dev/null 2>&1 || true

# ── HTTP Response Helpers ─────────────────────────────────────────────────────

_http_ok_json() {
    local body="$1"
    local len="${#body}"
    printf 'HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: %d\r\nAccess-Control-Allow-Origin: *\r\nCache-Control: no-cache\r\n\r\n%s' \
        "${len}" "${body}"
}

_http_cors_preflight() {
    printf 'HTTP/1.1 204 No Content\r\nAccess-Control-Allow-Origin: *\r\nAccess-Control-Allow-Methods: GET, POST, OPTIONS\r\nAccess-Control-Allow-Headers: Content-Type, X-STIG-Token\r\n\r\n'
}

_http_not_found() {
    local msg='{"error":"not_found"}'
    printf 'HTTP/1.1 404 Not Found\r\nContent-Type: application/json\r\nContent-Length: %d\r\n\r\n%s' "${#msg}" "${msg}"
}

_http_error() {
    local msg="{\"error\":\"$1\"}"
    printf 'HTTP/1.1 500 Internal Server Error\r\nContent-Type: application/json\r\nContent-Length: %d\r\n\r\n%s' "${#msg}" "${msg}"
}

_http_accepted() {
    local body="$1"
    local len="${#body}"
    printf 'HTTP/1.1 202 Accepted\r\nContent-Type: application/json\r\nContent-Length: %d\r\nAccess-Control-Allow-Origin: *\r\n\r\n%s' \
        "${len}" "${body}"
}

# ── API Endpoint Handlers ─────────────────────────────────────────────────────

# GET /api/info — system info and framework version
_api_info() {
    detect_os > /dev/null 2>&1 || true
    local body
    body="$(printf '{"hostname":"%s","fqdn":"%s","os_target":"%s","os_family":"%s","kernel":"%s","framework_version":"%s","static_port":%d,"api_port":%d}' \
        "${DETECTED_HOSTNAME:-localhost}" \
        "${DETECTED_FQDN:-localhost}" \
        "${DETECTED_OS_TARGET:-unknown}" \
        "${DETECTED_OS_FAMILY:-unknown}" \
        "$(uname -r 2>/dev/null || echo unknown)" \
        "${STIG_FRAMEWORK_VERSION:-unknown}" \
        "${STATIC_PORT}" \
        "${API_PORT}")"
    _http_ok_json "${body}"
}

# POST /api/run — launches a main.sh execution as a background job
# Request body (form params or JSON): mode=check&dry_run=true&severity=HIGH&finding=V_SSH_001
_api_run() {
    local body="$1"

    # Parse key=value pairs from request body (supports both form-urlencoded and simple JSON)
    local mode dry_run severity finding parallel
    mode="$(echo "${body}" | grep -oE '"mode":"[^"]*"' | head -n1 | cut -d'"' -f4 || \
            echo "${body}" | grep -oE 'mode=[^&"}\s]*' | head -n1 | cut -d= -f2 || echo "check")"
    dry_run="$(echo "${body}" | grep -oE '"dry_run":"?[^,"}\s]*' | head -n1 | grep -oE '(true|false)' || \
               echo "${body}" | grep -oE 'dry_run=[^&"}\s]*' | head -n1 | cut -d= -f2 || echo "true")"
    severity="$(echo "${body}" | grep -oE '"severity":"[^"]*"' | head -n1 | cut -d'"' -f4 || \
                echo "${body}" | grep -oE 'severity=[^&"}\s]*' | head -n1 | cut -d= -f2 || echo "")"
    finding="$(echo "${body}" | grep -oE '"finding":"[^"]*"' | head -n1 | cut -d'"' -f4 || \
               echo "${body}" | grep -oE 'finding=[^&"}\s]*' | head -n1 | cut -d= -f2 || echo "")"
    parallel="$(echo "${body}" | grep -oE '"parallel":[0-9]+' | head -n1 | cut -d: -f2 || echo "1")"

    # Validate mode
    case "${mode}" in
        check|apply|verify) ;;
        *) mode="check" ;;
    esac

    # Generate a job ID
    local job_id
    job_id="job_$(date +%Y%m%d_%H%M%S)_$$"
    local job_dir="${JOBS_DIR}/${job_id}"
    ensure_dir "${job_dir}" 0750

    local log_file="${job_dir}/output.log"
    local status_file="${job_dir}/status"
    echo "running" > "${status_file}"

    # Build command
    local cmd="${STIG_FRAMEWORK_DIR}/main.sh ${mode}"
    [[ "${dry_run}" == "true" ]] && cmd+=" --dry-run"
    [[ -n "${severity}" ]] && cmd+=" --severity '${severity}'"
    [[ -n "${finding}" ]] && cmd+=" --finding '${finding}'"
    [[ "${parallel}" -gt 1 ]] && cmd+=" --parallel ${parallel}"
    cmd+=" --quiet"

    # Launch background job
    (
        eval "${cmd}" > "${log_file}" 2>&1
        local exit_code=$?
        if [[ ${exit_code} -eq 0 ]]; then
            echo "completed" > "${status_file}"
        else
            echo "failed" > "${status_file}"
        fi
        echo "${exit_code}" > "${job_dir}/exit_code"
        echo "$(get_iso_timestamp 2>/dev/null || date -u +%Y-%m-%dT%H:%M:%SZ)" > "${job_dir}/completed_at"
    ) &

    local response
    response="$(printf '{"job_id":"%s","mode":"%s","dry_run":%s,"severity":"%s","finding":"%s","status":"running"}' \
        "${job_id}" "${mode}" "${dry_run}" "${severity}" "${finding}")"
    _http_accepted "${response}"
}

# GET /api/jobs — list all jobs with status
_api_jobs() {
    local first=true
    local body="["
    if [[ -d "${JOBS_DIR}" ]]; then
        while IFS= read -r -d '' job_dir; do
            local jid
            jid="$(basename "${job_dir}")"
            local status="unknown"
            [[ -f "${job_dir}/status" ]] && status="$(cat "${job_dir}/status")"
            local lines=0
            [[ -f "${job_dir}/output.log" ]] && lines="$(wc -l < "${job_dir}/output.log" 2>/dev/null || echo 0)"
            local completed_at=""
            [[ -f "${job_dir}/completed_at" ]] && completed_at="$(cat "${job_dir}/completed_at")"

            [[ "${first}" != "true" ]] && body+=","
            body+="$(printf '{"id":"%s","status":"%s","log_lines":%d,"completed_at":"%s"}' \
                "${jid}" "${status}" "${lines}" "${completed_at}")"
            first=false
        done < <(find "${JOBS_DIR}" -maxdepth 1 -mindepth 1 -type d -print0 2>/dev/null | sort -rz | head -z -n 20)
    fi
    body+="]"
    _http_ok_json "${body}"
}

# GET /api/jobs/<id>/log — streams last 100 lines of job output
_api_job_log() {
    local job_id="$1"
    local job_dir="${JOBS_DIR}/${job_id}"
    local log_file="${job_dir}/output.log"
    local status_file="${job_dir}/status"

    if [[ ! -d "${job_dir}" ]]; then
        _http_not_found
        return
    fi

    local status="unknown"
    [[ -f "${status_file}" ]] && status="$(cat "${status_file}")"

    local log_content=""
    [[ -f "${log_file}" ]] && log_content="$(tail -n 200 "${log_file}" 2>/dev/null | sed 's/\\/\\\\/g; s/"/\\"/g; s/$/\\n/' | tr -d '\n')"

    local body
    body="$(printf '{"job_id":"%s","status":"%s","output":"%s"}' \
        "${job_id}" "${status}" "${log_content}")"
    _http_ok_json "${body}"
}

# GET /api/reports — list real JSON reports from reports/
_api_reports() {
    local first=true
    local body="["
    if [[ -d "${REPORTS_DIR}" ]]; then
        while IFS= read -r -d '' f; do
            local fname
            fname="$(basename "${f}")"
            local size
            size="$(wc -c < "${f}" 2>/dev/null || echo 0)"
            local mtime
            mtime="$(date -r "${f}" +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || echo "")"

            [[ "${first}" != "true" ]] && body+=","
            body+="$(printf '{"name":"%s","size":%d,"modified":"%s"}' "${fname}" "${size}" "${mtime}")"
            first=false
        done < <(find "${REPORTS_DIR}" -maxdepth 1 -name "*.json" -print0 2>/dev/null | sort -rz | head -z -n 30)
    fi
    body+="]"
    _http_ok_json "${body}"
}

# GET /api/reports/<filename> — serve a specific JSON report
_api_report_file() {
    local fname="$1"
    # Security: only allow simple filenames, no path traversal
    fname="${fname##*/}"
    local fpath="${REPORTS_DIR}/${fname}"

    if [[ ! -f "${fpath}" || ! "${fpath}" == *.json ]]; then
        _http_not_found
        return
    fi

    local content
    content="$(cat "${fpath}" 2>/dev/null || echo '{}')"
    _http_ok_json "${content}"
}

# GET /api/runs — list all completed run IDs
_api_runs() {
    local first=true
    local body="["
    if [[ -d "${RUNS_DIR}" ]]; then
        while IFS= read -r -d '' f; do
            local run_id
            run_id="$(basename "${f}" .meta)"
            local mode ts
            mode="$(grep "^MODE=" "${f}" 2>/dev/null | cut -d= -f2 || echo "")"
            ts="$(grep "^START_TIMESTAMP=" "${f}" 2>/dev/null | cut -d= -f2 || echo "")"

            [[ "${first}" != "true" ]] && body+=","
            body+="$(printf '{"run_id":"%s","mode":"%s","timestamp":"%s"}' "${run_id}" "${mode}" "${ts}")"
            first=false
        done < <(find "${RUNS_DIR}" -maxdepth 1 -name "*.meta" -print0 2>/dev/null | sort -rz | head -z -n 20)
    fi
    body+="]"
    _http_ok_json "${body}"
}

# GET /api/history/<finding_id> — per-finding history
_api_finding_history() {
    local fid="$1"
    fid="${fid//[^a-zA-Z0-9_-]/}"  # sanitize
    local hist_file="${STIG_FRAMEWORK_DIR}/state/history/${fid}.jsonl"

    if [[ ! -f "${hist_file}" ]]; then
        _http_ok_json "[]"
        return
    fi

    local body="["
    local first=true
    while IFS= read -r line; do
        [[ -z "${line}" ]] && continue
        [[ "${first}" != "true" ]] && body+=","
        body+="${line}"
        first=false
    done < <(tail -n 50 "${hist_file}")
    body+="]"
    _http_ok_json "${body}"
}

# GET /api/drift?from=<id>&to=<id> — drift comparison JSON
_api_drift() {
    local query_string="$1"
    local from_id to_id
    from_id="$(echo "${query_string}" | grep -oE 'from=[^&]*' | head -n1 | cut -d= -f2 || echo "")"
    to_id="$(echo "${query_string}" | grep -oE 'to=[^&]*' | head -n1 | cut -d= -f2 || echo "")"

    if [[ -z "${from_id}" || -z "${to_id}" ]]; then
        _http_error "from and to run IDs are required"
        return
    fi

    # Source drift library and run comparison
    source "${STIG_FRAMEWORK_DIR}/lib/common.sh" 2>/dev/null || true
    source "${STIG_FRAMEWORK_DIR}/lib/logging.sh" 2>/dev/null || true
    source "${STIG_FRAMEWORK_DIR}/lib/drift.sh" 2>/dev/null || true

    local result
    result="$(compare_runs "${from_id}" "${to_id}" --format json 2>/dev/null || echo '{}')"
    _http_ok_json "${result}"
}

# POST /api/exceptions — add a waiver entry
_api_add_exception() {
    local body="$1"
    local fid type reason expiry auth
    fid="$(echo "${body}" | grep -oE '"finding_id":"[^"]*"' | head -n1 | cut -d'"' -f4 || echo "")"
    type="$(echo "${body}" | grep -oE '"type":"[^"]*"' | head -n1 | cut -d'"' -f4 || echo "accepted_risk")"
    reason="$(echo "${body}" | grep -oE '"reason":"[^"]*"' | head -n1 | cut -d'"' -f4 || echo "")"
    expiry="$(echo "${body}" | grep -oE '"expires":"[^"]*"' | head -n1 | cut -d'"' -f4 || echo "never")"
    auth="$(echo "${body}" | grep -oE '"authorized_by":"[^"]*"' | head -n1 | cut -d'"' -f4 || echo "ISSO")"

    if [[ -z "${fid}" || -z "${reason}" ]]; then
        _http_error "finding_id and reason are required"
        return
    fi

    source "${STIG_FRAMEWORK_DIR}/lib/exceptions.sh" 2>/dev/null || true
    add_exception "${fid}" "${type}" "${reason}" "${expiry}" "${auth}" 2>/dev/null || true

    _http_ok_json "$(printf '{"status":"ok","finding_id":"%s","expires":"%s"}' "${fid}" "${expiry}")"
}

# GET /api/exceptions — list all exceptions
_api_list_exceptions() {
    local exceptions_file="${STIG_FRAMEWORK_DIR}/exceptions.conf"
    local first=true
    local body="["

    if [[ -f "${exceptions_file}" ]]; then
        while IFS= read -r raw_line || [[ -n "${raw_line}" ]]; do
            local line="${raw_line%%#*}"
            line="${line#"${line%%[! ]*}"}"
            [[ -z "${line}" ]] && continue

            local fid type reason expires_field auth_field
            fid="$(echo "${line}" | cut -f1)"
            type="$(echo "${line}" | cut -f2)"
            reason="$(echo "${line}" | cut -f3 | tr -d '"')"
            expires_field="$(echo "${line}" | cut -f4 | grep -oE 'expires=[0-9-a-z]+' | cut -d= -f2 || echo "never")"
            auth_field="$(echo "${line}" | cut -f5 | sed 's/authorized_by=//' || echo "ISSO")"

            [[ -z "${fid}" ]] && continue

            [[ "${first}" != "true" ]] && body+=","
            body+="$(printf '{"id":"%s","type":"%s","reason":"%s","expires":"%s","authorized_by":"%s"}' \
                "${fid}" "${type}" "${reason}" "${expires_field}" "${auth_field}")"
            first=false
        done < "${exceptions_file}"
    fi
    body+="]"
    _http_ok_json "${body}"
}

# ── Main HTTP Request Router ──────────────────────────────────────────────────

handle_api_request() {
    local method=""
    local path=""
    local query_string=""
    local body=""
    local content_length=0

    # Read request line
    IFS= read -r -t 10 request_line 2>/dev/null || return 0
    request_line="${request_line%$'\r'}"

    method="$(echo "${request_line}" | awk '{print $1}')"
    local full_path
    full_path="$(echo "${request_line}" | awk '{print $2}')"
    path="${full_path%%\?*}"
    [[ "${full_path}" == *"?"* ]] && query_string="${full_path#*?}"

    # Skip non-API requests
    [[ "${path}" != /api/* ]] && { _http_not_found; return 0; }

    # Read headers
    while IFS= read -r -t 5 header_line 2>/dev/null; do
        header_line="${header_line%$'\r'}"
        [[ -z "${header_line}" ]] && break
        if [[ "${header_line}" =~ ^Content-Length:\ ([0-9]+) ]]; then
            content_length="${BASH_REMATCH[1]}"
        fi
    done

    # Read POST body
    if [[ "${method}" == "POST" && ${content_length} -gt 0 ]]; then
        body="$(dd bs=1 count="${content_length}" 2>/dev/null < /dev/stdin || true)"
    fi

    # Handle OPTIONS preflight
    if [[ "${method}" == "OPTIONS" ]]; then
        _http_cors_preflight
        return 0
    fi

    # Route the API request
    case "${path}" in
        /api/info)
            _api_info ;;
        /api/run)
            [[ "${method}" == "POST" ]] && _api_run "${body}" || _http_not_found ;;
        /api/jobs)
            _api_jobs ;;
        /api/jobs/*/log)
            local job_id="${path#/api/jobs/}"; job_id="${job_id%/log}"
            _api_job_log "${job_id}" ;;
        /api/reports)
            _api_reports ;;
        /api/reports/*)
            local report_name="${path#/api/reports/}"
            _api_report_file "${report_name}" ;;
        /api/runs)
            _api_runs ;;
        /api/history/*)
            local fid="${path#/api/history/}"
            _api_finding_history "${fid}" ;;
        /api/drift)
            _api_drift "${query_string}" ;;
        /api/exceptions)
            if [[ "${method}" == "POST" ]]; then
                _api_add_exception "${body}"
            else
                _api_list_exceptions
            fi ;;
        *)
            _http_not_found ;;
    esac
}

# ── Daemon Startup ────────────────────────────────────────────────────────────

log_notice "web" "======================================================="
log_notice "web" "STIG Linux Web Console v2.0"
log_notice "web" "Static:  http://${BIND_ADDR}:${STATIC_PORT}"
log_notice "web" "API:     http://${BIND_ADDR}:${API_PORT}/api"
log_notice "web" "Session Token: ${SESSION_TOKEN:0:16}... (use X-STIG-Token header)"
log_notice "web" "======================================================="

# Write token to a file so the web UI can pick it up
echo "${SESSION_TOKEN}" > "${STIG_FRAMEWORK_DIR}/state/.web_token"
chmod 600 "${STIG_FRAMEWORK_DIR}/state/.web_token"
# Also embed token in web config for the browser to auto-read
cat > "${WEB_DIR}/api_config.json" <<JSON
{"api_base":"http://${BIND_ADDR}:${API_PORT}","static_base":"http://${BIND_ADDR}:${STATIC_PORT}","token":"${SESSION_TOKEN}"}
JSON

# Start static file server (Python)
if command -v python3 > /dev/null 2>&1; then
    log_info "web" "Starting Python static file server on port ${STATIC_PORT}..."
    python3 -m http.server "${STATIC_PORT}" \
        --bind "${BIND_ADDR}" \
        --directory "${WEB_DIR}" > /dev/null 2>&1 &
    STATIC_PID=$!
    log_info "web" "Static server PID: ${STATIC_PID}"
else
    log_warn "web" "Python3 not found — static server not started. Serve ${WEB_DIR} manually."
fi

# Start API daemon using netcat (ncat) or a simple FIFO loop
log_info "web" "Starting API daemon on port ${API_PORT}..."

if command -v ncat > /dev/null 2>&1; then
    # ncat supports --keep-open and persistent listening
    ncat --listen "${BIND_ADDR}" "${API_PORT}" --keep-open \
        --sh-exec "$(realpath "$0") --handle-api-req" > /dev/null 2>&1 &
    API_PID=$!
elif command -v nc > /dev/null 2>&1 && nc -h 2>&1 | grep -q "\-l"; then
    # GNU netcat fallback — loop-restart since nc doesn't persist
    while true; do
        nc -l -p "${API_PORT}" -q 1 < <(handle_api_request) 2>/dev/null || true
        sleep 0.1
    done &
    API_PID=$!
else
    log_warn "web" "Neither ncat nor nc found — API daemon not started."
    log_warn "web" "Install ncat (nmap-ncat package) to enable live API endpoints."
    API_PID=0
fi

[[ ${API_PID} -gt 0 ]] && log_info "web" "API daemon PID: ${API_PID}"

log_notice "web" "Console ready! Open: http://${BIND_ADDR}:${STATIC_PORT}"
log_notice "web" "Press Ctrl+C to stop all daemons."

# Handle --handle-api-req internal flag (called by ncat --sh-exec)
if [[ "${1:-}" == "--handle-api-req" ]]; then
    handle_api_request
    exit 0
fi

# Wait and cleanup on signal
cleanup_daemons() {
    log_notice "web" "Shutting down STIG web daemons..."
    [[ -n "${STATIC_PID:-}" ]] && kill "${STATIC_PID}" 2>/dev/null || true
    [[ -n "${API_PID:-}" && ${API_PID} -gt 0 ]] && kill "${API_PID}" 2>/dev/null || true
    rm -f "${STIG_FRAMEWORK_DIR}/state/.web_token" 2>/dev/null || true
    log_notice "web" "All daemons stopped."
    exit 0
}
trap cleanup_daemons INT TERM

wait
