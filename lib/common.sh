#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/common.sh
# Core common utilities, constants, safety checks, and string manipulation.
# ==============================================================================

# Enforce strict Bash execution mode
set -euo pipefail

# Framework version detection
readonly STIG_FRAMEWORK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -f "${STIG_FRAMEWORK_DIR}/VERSION" ]]; then
    readonly STIG_FRAMEWORK_VERSION="$(<"${STIG_FRAMEWORK_DIR}/VERSION" tr -d '[:space:]')"
else
    readonly STIG_FRAMEWORK_VERSION="unknown"
fi

# Standard Status Constants
readonly STATUS_COMPLIANT="compliant"
readonly STATUS_OPEN="open"
readonly STATUS_REMEDIATED="remediated"
readonly STATUS_PLANNED="planned"
readonly STATUS_FAILED="failed"
readonly STATUS_MANUAL="manual"
readonly STATUS_NOT_APPLICABLE="not_applicable"
readonly STATUS_UNSUPPORTED="unsupported"

# Color support detection
if [[ -t 1 ]] && [[ -z "${NO_COLOR:-}" ]] && [[ "${TERM:-}" != "dumb" ]]; then
    readonly CLR_RESET="\033[0m"
    readonly CLR_BOLD="\033[1m"
    readonly CLR_RED="\033[31m"
    readonly CLR_GREEN="\033[32m"
    readonly CLR_YELLOW="\033[33m"
    readonly CLR_BLUE="\033[34m"
    readonly CLR_MAGENTA="\033[35m"
    readonly CLR_CYAN="\033[36m"
    readonly CLR_GRAY="\033[90m"
else
    readonly CLR_RESET=""
    readonly CLR_BOLD=""
    readonly CLR_RED=""
    readonly CLR_GREEN=""
    readonly CLR_YELLOW=""
    readonly CLR_BLUE=""
    readonly CLR_MAGENTA=""
    readonly CLR_CYAN=""
    readonly CLR_GRAY=""
fi

# ------------------------------------------------------------------------------
# Time & ID Helpers
# ------------------------------------------------------------------------------

# Returns current UTC ISO8601 timestamp (e.g. 2026-08-31T18:30:00Z)
get_iso_timestamp() {
    date -u +"%Y-%m-%dT%H:%M:%SZ"
}

# Generates unique run identifier: YYYYMMDD_HHMMSS_<PID>
generate_run_id() {
    local ts
    ts="$(date -u +"%Y%m%d_%H%M%S")"
    echo "${ts}_$$"
}

# ------------------------------------------------------------------------------
# Filesystem & Permission Helpers
# ------------------------------------------------------------------------------

# Ensures directory exists with safe permissions
ensure_dir() {
    local dir_path="$1"
    local mode="${2:-0750}"
    if [[ ! -d "${dir_path}" ]]; then
        mkdir -p "${dir_path}"
        chmod "${mode}" "${dir_path}" 2>/dev/null || true
    fi
}

# Calculates SHA256 checksum of a file without external hashing dependencies
calc_sha256() {
    local file_path="$1"
    if [[ ! -f "${file_path}" ]]; then
        echo "none"
        return 0
    fi
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "${file_path}" | awk '{print $1}'
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "${file_path}" | awk '{print $1}'
    elif command -v openssl >/dev/null 2>&1; then
        openssl dgst -sha256 "${file_path}" | awk '{print $NF}'
    else
        echo "unavailable"
    fi
}

# Safely and atomically replaces target file with a new source file,
# preserving permissions and ownership if destination already exists.
safe_replace_file() {
    local src_file="$1"
    local dest_file="$2"
    local dest_dir
    dest_dir="$(dirname "${dest_file}")"

    ensure_dir "${dest_dir}"

    local tmp_file
    tmp_file="$(mktemp "${dest_dir}/.stig_tmp.XXXXXX")"

    # Copy content to temp file
    cp -p "${src_file}" "${tmp_file}"

    # If destination exists, inherit its permissions and ownership
    if [[ -e "${dest_file}" ]]; then
        chmod --reference="${dest_file}" "${tmp_file}" 2>/dev/null || true
        chown --reference="${dest_file}" "${tmp_file}" 2>/dev/null || true
    fi

    # Atomic move
    mv -f "${tmp_file}" "${dest_file}"
}

# Checks if current user is root (UID 0)
is_root() {
    [[ "$(id -u)" -eq 0 ]]
}

# Executes a command with elevated privileges using sudo password if provided.
# Password is delivered via stdin pipe — it never appears in `ps aux` output.
elevate_exec() {
    if is_root; then
        "$@"
    elif [[ -n "${STIG_SUDO_PASS:-}" ]]; then
        # Use --stdin to read password from pipe; -p '' suppresses the prompt
        # The password is piped via heredoc to keep it off the process argument list
        printf '%s\n' "${STIG_SUDO_PASS}" | sudo --stdin -p '' -- "$@"
    elif sudo -n true > /dev/null 2>&1; then
        sudo -- "$@"
    else
        echo -e "${CLR_RED}ERROR: Privilege escalation required but no sudo password or passwordless sudo was provided.${CLR_RESET}" >&2
        return 1
    fi
}

# Require root execution or auto-escalate if credentials are provided
require_root() {
    local action="${1:-this action}"
    if ! is_root; then
        if [[ -n "${STIG_SUDO_PASS:-}" ]] || sudo -n true >/dev/null 2>&1; then
            return 0
        fi
        echo -e "${CLR_RED}ERROR: Root privileges are required to perform ${action}.${CLR_RESET}" >&2
        echo "Please provide credentials via --sudo-password, STIG_SUDO_PASS, or run using sudo / root." >&2
        exit 1
    fi
}

# ------------------------------------------------------------------------------
# String & Data Sanitization
# ------------------------------------------------------------------------------

# Escapes CSV cell value according to RFC 4180
escape_csv_cell() {
    local val="$1"
    # If contains comma, double-quote, or newline, quote it and escape internal quotes
    if [[ "${val}" =~ [,\"\r\n] ]]; then
        val="${val//\"/\"\"}"
        echo "\"${val}\""
    else
        echo "${val}"
    fi
}

# Converts a string to uppercase (compatible with Bash 4+)
to_upper() {
    echo "$1" | tr '[:lower:]' '[:upper:]'
}

# Converts a string to lowercase
to_lower() {
    echo "$1" | tr '[:upper:]' '[:lower:]'
}

# Trims leading and trailing whitespace
trim() {
    local var="$*"
    # Remove leading whitespace characters
    var="${var#"${var%%[![:space:]]*}"}"
    # Remove trailing whitespace characters
    var="${var%"${var##*[![:space:]]}"}"
    echo -n "${var}"
}

# Encodes string to safe single-line representation (replaces \n with \n escape)
sanitize_kv_val() {
    local val="$1"
    val="${val//$'\n'/\\n}"
    val="${val//$'\t'/\\t}"
    echo "${val}"
}

# Decodes safe single-line representation back to multiline
desanitize_kv_val() {
    local val="$1"
    echo -e "${val}"
}

# Escapes a string for safe embedding in a JSON value (double-quoted string).
# Handles backslashes, double-quotes, and control characters without jq.
json_escape() {
    local s="$1"
    s="${s//\\/\\\\}"    # backslash must be first
    s="${s//\"/\\\"}"
    s="${s//$'\n'/\\n}"
    s="${s//$'\r'/\\r}"
    s="${s//$'\t'/\\t}"
    printf '%s' "${s}"
}

# Returns file mode, owner, and group in a single stat call.
# Output: "<mode> <owner> <group>" or "unknown unknown unknown" on failure.
get_file_attrs() {
    local file_path="$1"
    if command -v stat > /dev/null 2>&1; then
        stat -c "%a %U %G" "${file_path}" 2>/dev/null || echo "unknown unknown unknown"
    else
        echo "unknown unknown unknown"
    fi
}
