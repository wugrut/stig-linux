#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/logging.sh
# Leveled logging subsystem supporting dual console & audit file output.
# ==============================================================================

# Default logging configuration
LOG_LEVEL="${LOG_LEVEL:-INFO}"      # Options: DEBUG, INFO, NOTICE, WARN, ERROR, AUDIT
LOG_FILE="${LOG_FILE:-}"
LOG_QUIET="${LOG_QUIET:-false}"
LOG_VERBOSE="${LOG_VERBOSE:-false}"

# Map level strings to numeric weights for filtering
_log_level_weight() {
    case "$(to_upper "$1")" in
        DEBUG)  echo 10 ;;
        INFO)   echo 20 ;;
        NOTICE) echo 30 ;;
        AUDIT)  echo 35 ;;
        WARN)   echo 40 ;;
        ERROR)  echo 50 ;;
        *)      echo 20 ;;
    esac
}

# Initialize or reconfigure log file path
log_init_file() {
    local target_file="$1"
    LOG_FILE="${target_file}"
    local log_dir
    log_dir="$(dirname "${LOG_FILE}")"
    ensure_dir "${log_dir}"
    touch "${LOG_FILE}" 2>/dev/null || true
    chmod 0600 "${LOG_FILE}" 2>/dev/null || true
}

# Core internal logging dispatcher
_log_emit() {
    local level="$1"
    local context="$2"
    local message="$3"

    local current_weight
    local threshold_weight
    current_weight="$(_log_level_weight "${level}")"

    if [[ "${LOG_VERBOSE}" == "true" ]]; then
        threshold_weight="$(_log_level_weight "DEBUG")"
    else
        threshold_weight="$(_log_level_weight "${LOG_LEVEL}")"
    fi

    local timestamp
    timestamp="$(get_iso_timestamp)"

    # Format file log line (plain text, structured TSV format)
    if [[ -n "${LOG_FILE}" && -f "${LOG_FILE}" ]]; then
        printf "%s\t%s\t[%s]\t%s\n" "${timestamp}" "${level}" "${context}" "${message}" >> "${LOG_FILE}" 2>/dev/null || true
    fi

    # Filter console output based on threshold and quiet mode
    if [[ "${LOG_QUIET}" == "true" && "${level}" != "ERROR" && "${level}" != "AUDIT" ]]; then
        return 0
    fi

    if [[ "${current_weight}" -lt "${threshold_weight}" ]]; then
        return 0
    fi

    # Console rendering with colors
    local clr=""
    case "${level}" in
        DEBUG)  clr="${CLR_GRAY}" ;;
        INFO)   clr="${CLR_CYAN}" ;;
        NOTICE) clr="${CLR_BLUE}${CLR_BOLD}" ;;
        AUDIT)  clr="${CLR_MAGENTA}${CLR_BOLD}" ;;
        WARN)   clr="${CLR_YELLOW}${CLR_BOLD}" ;;
        ERROR)  clr="${CLR_RED}${CLR_BOLD}" ;;
    esac

    local formatted_prefix="${clr}[${level}]${CLR_RESET}"
    if [[ -n "${context}" && "${context}" != "core" ]]; then
        formatted_prefix="${formatted_prefix} ${CLR_BOLD}(${context})${CLR_RESET}"
    fi

    if [[ "${level}" == "ERROR" ]]; then
        printf "%b %s\n" "${formatted_prefix}" "${message}" >&2
    else
        printf "%b %s\n" "${formatted_prefix}" "${message}"
    fi
}

log_debug()  { _log_emit "DEBUG"  "${1:-core}" "${2}"; }
log_info()   { _log_emit "INFO"   "${1:-core}" "${2}"; }
log_notice() { _log_emit "NOTICE" "${1:-core}" "${2}"; }
log_audit()  { _log_emit "AUDIT"  "${1:-core}" "${2}"; }
log_warn()   { _log_emit "WARN"   "${1:-core}" "${2}"; }
log_error()  { _log_emit "ERROR"  "${1:-core}" "${2}"; }
