#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/drift.sh
# Drift detection engine — compares two run state TSV files and identifies
# findings that have improved, regressed, or remained unchanged.
# ==============================================================================

RUNS_STATE_DIR="${RUNS_STATE_DIR:-${STIG_FRAMEWORK_DIR}/state/runs}"

# Returns the most recent run ID in state/runs/
get_latest_run_id() {
    ls -1t "${RUNS_STATE_DIR}"/*.meta 2>/dev/null | head -n1 | xargs -I{} basename {} .meta 2>/dev/null || true
}

# Returns the second-most-recent run ID (for default "from" comparison)
get_previous_run_id() {
    ls -1t "${RUNS_STATE_DIR}"/*.meta 2>/dev/null | sed -n '2p' | xargs -I{} basename {} .meta 2>/dev/null || true
}

# Reads a TSV run file into associative-style temp output
# Usage: _drift_load_tsv <run_id>
# Outputs: "FINDING_ID=STATUS" lines on stdout
_drift_load_tsv() {
    local run_id="$1"
    local tsv_file="${RUNS_STATE_DIR}/${run_id}.tsv"

    if [[ ! -f "${tsv_file}" ]]; then
        log_error "drift" "Run state TSV not found for run '${run_id}': ${tsv_file}"
        return 1
    fi

    # Skip header line; output FINDING_ID=STATUS pairs
    tail -n +2 "${tsv_file}" | while IFS=$'\t' read -r fid title sev status manual rollback details; do
        echo "${fid}=${status}"
    done
}

# Returns a numeric severity weight for sort ordering
_severity_weight() {
    case "$(echo "$1" | tr '[:lower:]' '[:upper:]')" in
        HIGH)   echo 1 ;;
        MEDIUM) echo 2 ;;
        LOW)    echo 3 ;;
        *)      echo 4 ;;
    esac
}

# Core drift comparison engine
# Usage: compare_runs <run_id_from> <run_id_to> [--format table|json|markdown]
compare_runs() {
    local run_from="$1"
    local run_to="$2"
    local format="${3:---format}"
    local fmt_val="${4:-table}"

    # Allow --format to be passed as combined arg
    if [[ "${run_from}" == --* ]]; then
        log_error "drift" "Usage: compare_runs <from_run_id> <to_run_id> [--format table|json|markdown]"
        return 1
    fi

    log_info "drift" "Comparing runs: ${run_from} → ${run_to}"

    # Load both runs into temp files
    local tmp_from tmp_to
    tmp_from="$(mktemp)"
    tmp_to="$(mktemp)"
    trap 'rm -f "${tmp_from}" "${tmp_to}"' RETURN

    _drift_load_tsv "${run_from}" > "${tmp_from}" || return 1
    _drift_load_tsv "${run_to}"   > "${tmp_to}"   || return 1

    # Read TSV details from the "to" run for title/severity context
    local tsv_to="${RUNS_STATE_DIR}/${run_to}.tsv"

    local -a improved=()
    local -a regressed=()
    local -a unchanged=()
    local -a new_findings=()

    # Severity-positive statuses (finding is "good")
    _is_positive_status() {
        case "$1" in
            compliant|remediated|not_applicable) return 0 ;;
            *) return 1 ;;
        esac
    }

    # Read all finding IDs from the "to" run
    while IFS=$'\t' read -r fid title sev status manual rollback details; do
        [[ "${fid}" == "FINDING_ID" ]] && continue  # skip header
        [[ -z "${fid}" ]] && continue

        # Look up status in "from" run
        local from_status=""
        from_status="$(grep -E "^${fid}=" "${tmp_from}" 2>/dev/null | cut -d= -f2 || true)"

        if [[ -z "${from_status}" ]]; then
            new_findings+=("${fid}|${title}|${sev}|${status}")
        elif _is_positive_status "${status}" && ! _is_positive_status "${from_status}"; then
            improved+=("${fid}|${title}|${sev}|${from_status}|${status}")
        elif ! _is_positive_status "${status}" && _is_positive_status "${from_status}"; then
            regressed+=("${fid}|${title}|${sev}|${from_status}|${status}")
        else
            unchanged+=("${fid}|${title}|${sev}|${status}")
        fi
    done < "${tsv_to}"

    # Output in requested format
    case "${fmt_val}" in
        json)
            _drift_output_json "${run_from}" "${run_to}" improved regressed unchanged new_findings
            ;;
        markdown)
            _drift_output_markdown "${run_from}" "${run_to}" improved regressed unchanged new_findings
            ;;
        *)
            _drift_output_table "${run_from}" "${run_to}" improved regressed unchanged new_findings
            ;;
    esac
}

_drift_output_table() {
    local from="$1" to="$2"
    shift 4
    local -n _imp="$1" _reg="$2" _unc="$3" _new="$4"

    echo ""
    echo -e "${CLR_BOLD}Drift Analysis: ${from} → ${to}${CLR_RESET}"
    echo "════════════════════════════════════════════════════════════"

    if [[ ${#_reg[@]} -gt 0 ]]; then
        echo -e "${CLR_RED}${CLR_BOLD}⬇  REGRESSIONS (${#_reg[@]})${CLR_RESET}"
        for entry in "${_reg[@]}"; do
            IFS='|' read -r fid title sev from_st to_st <<< "${entry}"
            printf "  %-20s  %-8s  %s → %s\n" "${fid}" "${sev}" "${from_st}" "${to_st}"
        done
        echo ""
    fi

    if [[ ${#_imp[@]} -gt 0 ]]; then
        echo -e "${CLR_GREEN}${CLR_BOLD}⬆  IMPROVEMENTS (${#_imp[@]})${CLR_RESET}"
        for entry in "${_imp[@]}"; do
            IFS='|' read -r fid title sev from_st to_st <<< "${entry}"
            printf "  %-20s  %-8s  %s → %s\n" "${fid}" "${sev}" "${from_st}" "${to_st}"
        done
        echo ""
    fi

    if [[ ${#_new[@]} -gt 0 ]]; then
        echo -e "${CLR_YELLOW}${CLR_BOLD}★  NEW FINDINGS (${#_new[@]})${CLR_RESET}"
        for entry in "${_new[@]}"; do
            IFS='|' read -r fid title sev status <<< "${entry}"
            printf "  %-20s  %-8s  %s\n" "${fid}" "${sev}" "${status}"
        done
        echo ""
    fi

    echo -e "${CLR_GRAY}➡  UNCHANGED: ${#_unc[@]} findings${CLR_RESET}"
    echo "════════════════════════════════════════════════════════════"
    echo ""
}

_drift_output_markdown() {
    local from="$1" to="$2"
    local -n _imp="$1" _reg="$2" _unc="$3" _new="$4"
    # Re-read from positional after nameref
    local run_from="$1" run_to="$2"
    shift 2
    local -n __imp="$1" __reg="$2" __unc="$3" __new="$4"

    cat <<EOF
# STIG Drift Report: ${run_from} → ${run_to}

## Regressions (${#__reg[@]})
| Finding ID | Severity | Previous | Current |
|---|---|---|---|
EOF
    for entry in "${__reg[@]}"; do
        IFS='|' read -r fid title sev from_st to_st <<< "${entry}"
        echo "| **${fid}** | ${sev} | \`${from_st}\` | ⚠️ \`${to_st}\` |"
    done

    cat <<EOF

## Improvements (${#__imp[@]})
| Finding ID | Severity | Previous | Current |
|---|---|---|---|
EOF
    for entry in "${__imp[@]}"; do
        IFS='|' read -r fid title sev from_st to_st <<< "${entry}"
        echo "| **${fid}** | ${sev} | \`${from_st}\` | ✅ \`${to_st}\` |"
    done

    echo ""
    echo "**Unchanged**: ${#__unc[@]} findings"
}

_drift_output_json() {
    local run_from="$1" run_to="$2"
    shift 2
    local -n __imp="$1" __reg="$2" __unc="$3" __new="$4"

    local ts
    ts="$(get_iso_timestamp)"

    printf '{\n'
    printf '  "generated": "%s",\n' "${ts}"
    printf '  "run_from": "%s",\n' "${run_from}"
    printf '  "run_to": "%s",\n' "${run_to}"
    printf '  "summary": { "improved": %d, "regressed": %d, "unchanged": %d, "new": %d },\n' \
        "${#__imp[@]}" "${#__reg[@]}" "${#__unc[@]}" "${#__new[@]}"

    # Regressions
    printf '  "regressions": [\n'
    local i=0
    for entry in "${__reg[@]}"; do
        IFS='|' read -r fid title sev from_st to_st <<< "${entry}"
        local comma=","; [[ $((i+1)) -eq ${#__reg[@]} ]] && comma=""
        printf '    {"id":"%s","severity":"%s","from":"%s","to":"%s"}%s\n' \
            "${fid}" "${sev}" "${from_st}" "${to_st}" "${comma}"
        i=$((i+1))
    done
    printf '  ],\n'

    # Improvements
    printf '  "improvements": [\n'
    i=0
    for entry in "${__imp[@]}"; do
        IFS='|' read -r fid title sev from_st to_st <<< "${entry}"
        local comma=","; [[ $((i+1)) -eq ${#__imp[@]} ]] && comma=""
        printf '    {"id":"%s","severity":"%s","from":"%s","to":"%s"}%s\n' \
            "${fid}" "${sev}" "${from_st}" "${to_st}" "${comma}"
        i=$((i+1))
    done
    printf '  ]\n'
    printf '}\n'
}
