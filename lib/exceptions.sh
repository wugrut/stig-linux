#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/exceptions.sh
# Exception / Waiver Registry — tracks formally accepted risks and waivers
# so excepted findings are not reported as "open" on every assessment.
#
# exceptions.conf format (tab-separated):
#   <FINDING_ID>  <TYPE>  <REASON>  expires=<YYYY-MM-DD>  authorized_by=<name>
#
# TYPE values: accepted_risk | mitigating_control | operational_requirement
# ==============================================================================

EXCEPTIONS_FILE="${EXCEPTIONS_FILE:-${STIG_FRAMEWORK_DIR}/exceptions.conf}"

# STATUS constant for excepted findings
readonly STATUS_ACCEPTED_RISK="accepted_risk"

# Loads the exceptions registry into memory
# Populates EXCEPTION_IDS, EXCEPTION_TYPES, EXCEPTION_REASONS, EXCEPTION_EXPIRIES
declare -a EXCEPTION_IDS=()
declare -a EXCEPTION_TYPES=()
declare -a EXCEPTION_REASONS=()
declare -a EXCEPTION_EXPIRIES=()
declare -a EXCEPTION_AUTHS=()
_EXCEPTIONS_LOADED=false

load_exceptions() {
    EXCEPTION_IDS=()
    EXCEPTION_TYPES=()
    EXCEPTION_REASONS=()
    EXCEPTION_EXPIRIES=()
    EXCEPTION_AUTHS=()

    if [[ ! -f "${EXCEPTIONS_FILE}" ]]; then
        _EXCEPTIONS_LOADED=true
        return 0
    fi

    while IFS= read -r raw_line || [[ -n "${raw_line}" ]]; do
        # Strip comments and blank lines
        local line="${raw_line%%#*}"
        line="${line#"${line%%[! ]*}"}"
        line="${line%"${line##*[! ]}"}"
        [[ -z "${line}" ]] && continue

        # Parse tab-separated fields
        local fid type reason expires_field auth_field
        fid="$(echo "${line}" | cut -f1)"
        type="$(echo "${line}" | cut -f2)"
        reason="$(echo "${line}" | cut -f3 | tr -d '"')"
        expires_field="$(echo "${line}" | cut -f4 | grep -oE 'expires=[0-9-]+' | cut -d= -f2 || true)"
        auth_field="$(echo "${line}" | cut -f5 | sed 's/authorized_by=//' || true)"

        [[ -z "${fid}" ]] && continue

        EXCEPTION_IDS+=("${fid}")
        EXCEPTION_TYPES+=("${type:-accepted_risk}")
        EXCEPTION_REASONS+=("${reason}")
        EXCEPTION_EXPIRIES+=("${expires_field:-never}")
        EXCEPTION_AUTHS+=("${auth_field:-ISSO}")
    done < "${EXCEPTIONS_FILE}"

    _EXCEPTIONS_LOADED=true
    log_debug "exceptions" "Loaded ${#EXCEPTION_IDS[@]} exception(s) from ${EXCEPTIONS_FILE}"
}

# Checks if a finding ID is in the exception registry and not expired
# Returns 0 (true) if excepted, 1 (false) if not
# Sets EXCEPTION_REASON and EXCEPTION_TYPE globals on match
EXCEPTION_REASON=""
EXCEPTION_TYPE=""
EXCEPTION_AUTH=""

is_excepted() {
    local finding_id="$1"

    [[ "${_EXCEPTIONS_LOADED}" != "true" ]] && load_exceptions

    EXCEPTION_REASON=""
    EXCEPTION_TYPE=""
    EXCEPTION_AUTH=""

    local i
    for (( i=0; i<${#EXCEPTION_IDS[@]}; i++ )); do
        if [[ "${EXCEPTION_IDS[i]}" == "${finding_id}" ]]; then
            local expiry="${EXCEPTION_EXPIRIES[i]:-never}"

            # Check expiry
            if [[ "${expiry}" != "never" ]]; then
                local today
                today="$(date -u +%Y-%m-%d 2>/dev/null || echo "9999-99-99")"
                if [[ "${today}" > "${expiry}" ]]; then
                    log_warn "exceptions" "Exception for '${finding_id}' EXPIRED on ${expiry}. Treating as open."
                    return 1
                fi
            fi

            EXCEPTION_REASON="${EXCEPTION_REASONS[i]}"
            EXCEPTION_TYPE="${EXCEPTION_TYPES[i]}"
            EXCEPTION_AUTH="${EXCEPTION_AUTHS[i]}"
            return 0
        fi
    done
    return 1
}

# Adds a new exception entry to exceptions.conf
# Usage: add_exception <finding_id> <type> <reason> <expiry_date> [<authorized_by>]
add_exception() {
    local finding_id="$1"
    local type="${2:-accepted_risk}"
    local reason="${3}"
    local expiry="${4:-never}"
    local authorized_by="${5:-ISSO}"

    # Build the exceptions.conf if it doesn't exist
    if [[ ! -f "${EXCEPTIONS_FILE}" ]]; then
        cat > "${EXCEPTIONS_FILE}" <<'CONF'
# stig-linux Exception / Waiver Registry
# Format (tab-separated):
#   FINDING_ID  TYPE  "REASON"  expires=YYYY-MM-DD  authorized_by=NAME
#
# TYPE: accepted_risk | mitigating_control | operational_requirement
# expires=never means no expiration
#
CONF
    fi

    local ts
    ts="$(get_iso_timestamp)"
    local expiry_field="expires=${expiry}"

    printf '%s\t%s\t"%s"\t%s\tauthorized_by=%s\t# Added: %s\n' \
        "${finding_id}" "${type}" "${reason}" "${expiry_field}" "${authorized_by}" "${ts}" \
        >> "${EXCEPTIONS_FILE}"

    log_notice "exceptions" "Exception added for '${finding_id}' (type: ${type}, expires: ${expiry})"

    # Reload registry
    _EXCEPTIONS_LOADED=false
    load_exceptions
}

# Lists all current exceptions with expiry status
list_exceptions() {
    [[ "${_EXCEPTIONS_LOADED}" != "true" ]] && load_exceptions

    if [[ ${#EXCEPTION_IDS[@]} -eq 0 ]]; then
        echo "  No exceptions registered in ${EXCEPTIONS_FILE}"
        return 0
    fi

    local today
    today="$(date -u +%Y-%m-%d 2>/dev/null || echo "0000-00-00")"

    printf "\n%-20s %-22s %-10s %-12s %s\n" "FINDING ID" "TYPE" "EXPIRES" "AUTH" "REASON"
    echo "─────────────────────────────────────────────────────────────────────────────"
    local i
    for (( i=0; i<${#EXCEPTION_IDS[@]}; i++ )); do
        local expiry="${EXCEPTION_EXPIRIES[i]:-never}"
        local status_indicator=""
        if [[ "${expiry}" != "never" && "${today}" > "${expiry}" ]]; then
            status_indicator=" ${CLR_RED}[EXPIRED]${CLR_RESET}"
        fi
        printf "%-20s %-22s %-10s %-12s %s%b\n" \
            "${EXCEPTION_IDS[i]}" \
            "${EXCEPTION_TYPES[i]}" \
            "${expiry}" \
            "${EXCEPTION_AUTHS[i]}" \
            "${EXCEPTION_REASONS[i]:0:40}" \
            "${status_indicator}"
    done
    echo ""
}
