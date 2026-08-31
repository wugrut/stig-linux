#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/runner.sh
# Finding execution lifecycle runner — v2.0
# Enhanced with: severity filtering, parallel check mode, exception registry
# integration, per-finding history recording, and improved status parsing.
# ==============================================================================

RUN_FINDING_IDS=()
RUN_FINDING_TITLES=()
RUN_FINDING_SEVERITIES=()
RUN_FINDING_STATUSES=()
RUN_FINDING_DETAILS=()
RUN_FINDING_MANUAL_FLAGS=()
RUN_FINDING_ROLLBACK_FLAGS=()

_parse_meta_field() {
    local field="$1"
    local raw_meta="$2"
    echo "${raw_meta}" | grep -E "^${field}=" | head -n1 | sed "s/^${field}=//"
}

# Checks if a severity matches the active filter (STIG_SEVERITY_FILTER)
# Returns 0 (pass/include) or 1 (filtered out)
_severity_matches_filter() {
    local sev="$1"
    local filter="${STIG_SEVERITY_FILTER:-}"

    # No filter set — always include
    [[ -z "${filter}" ]] && return 0

    # Normalize to uppercase for comparison
    local sev_upper
    sev_upper="$(echo "${sev}" | tr '[:lower:]' '[:upper:]')"

    # Filter is comma-separated: HIGH,MEDIUM etc.
    local part
    local IFS_SAVE="${IFS}"
    IFS=','
    for part in ${filter}; do
        local p_upper
        p_upper="$(echo "${part}" | tr -d ' ' | tr '[:lower:]' '[:upper:]')"
        if [[ "${sev_upper}" == "${p_upper}" ]]; then
            IFS="${IFS_SAVE}"
            return 0
        fi
    done
    IFS="${IFS_SAVE}"
    return 1
}

# Resolve a finding ID to its module script path
# Searches: findings/<os_target>/, findings/<os_family>/, findings/common/
# Usage: resolve_finding_script <finding_id>
# Outputs script path on stdout, empty if not found
resolve_finding_script() {
    local finding_id="$1"
    local sanitized="${finding_id//-/_}"
    local fname="${sanitized}.sh"

    local search_dirs=(
        "${STIG_FRAMEWORK_DIR}/findings/${DETECTED_OS_TARGET}"
        "${STIG_FRAMEWORK_DIR}/findings/${DETECTED_OS_FAMILY}"
        "${STIG_FRAMEWORK_DIR}/findings/common"
    )

    local dir
    for dir in "${search_dirs[@]}"; do
        if [[ -f "${dir}/${fname}" ]]; then
            echo "${dir}/${fname}"
            return 0
        fi
    done
    echo ""
}

# Core finding execution function
# Usage: run_finding_module <finding_id> <mode> <run_id> <is_dry_run> <show_diff>
run_finding_module() {
    local finding_id="$1"
    local mode="$2"
    local run_id="${3:-}"
    local is_dry_run="${4:-false}"
    local show_diff="${5:-false}"

    local script_path
    script_path="$(resolve_finding_script "${finding_id}")"

    if [[ -z "${script_path}" || ! -f "${script_path}" ]]; then
        log_error "runner" "Could not locate module for finding ID '${finding_id}'"
        RUN_FINDING_IDS+=("${finding_id}")
        RUN_FINDING_TITLES+=("Unknown Finding")
        RUN_FINDING_SEVERITIES+=("UNKNOWN")
        RUN_FINDING_STATUSES+=("${STATUS_UNSUPPORTED}")
        RUN_FINDING_DETAILS+=("Module script not found")
        RUN_FINDING_MANUAL_FLAGS+=("no")
        RUN_FINDING_ROLLBACK_FLAGS+=("no")
        return 0
    fi

    local func_prefix="${finding_id//-/_}"
    source "${script_path}"

    local meta_func="${func_prefix}_meta"
    local appl_func="${func_prefix}_applicable"
    local check_func="${func_prefix}_check"
    local apply_func="${func_prefix}_apply"
    local verify_func="${func_prefix}_verify"
    local manual_func="${func_prefix}_manual_note"

    if ! declare -F "${meta_func}" > /dev/null; then
        log_error "runner" "Malformed module: missing ${meta_func}() in ${script_path}"
        return 1
    fi

    local raw_meta
    raw_meta="$("${meta_func}")"
    local title severity manual_review rollback_sup affected_files
    title="$(_parse_meta_field "TITLE" "${raw_meta}")"
    severity="$(_parse_meta_field "SEVERITY" "${raw_meta}")"
    manual_review="$(_parse_meta_field "MANUAL_REVIEW" "${raw_meta}")"
    rollback_sup="$(_parse_meta_field "ROLLBACK_SUPPORT" "${raw_meta}")"
    affected_files="$(_parse_meta_field "AFFECTED_FILES" "${raw_meta}")"

    title="${title:-${finding_id}}"
    severity="${severity:-MEDIUM}"
    manual_review="${manual_review:-no}"
    rollback_sup="${rollback_sup:-no}"

    # ── LIST MODE ─────────────────────────────────────────────────────────────
    if [[ "${mode}" == "list" ]]; then
        # Apply severity filter in list mode too
        if ! _severity_matches_filter "${severity}"; then
            return 0
        fi
        printf "%-18s | %-8s | %-6s | %-8s | %s\n" \
            "${finding_id}" "${severity}" "${manual_review}" "${rollback_sup}" "${title}"
        return 0
    fi

    # ── SEVERITY FILTER ───────────────────────────────────────────────────────
    if ! _severity_matches_filter "${severity}"; then
        log_debug "runner" "[${finding_id}] Skipped — severity '${severity}' excluded by filter '${STIG_SEVERITY_FILTER}'"
        RUN_FINDING_IDS+=("${finding_id}")
        RUN_FINDING_TITLES+=("${title}")
        RUN_FINDING_SEVERITIES+=("${severity}")
        RUN_FINDING_STATUSES+=("filtered")
        RUN_FINDING_DETAILS+=("Excluded by severity filter: ${STIG_SEVERITY_FILTER}")
        RUN_FINDING_MANUAL_FLAGS+=("${manual_review}")
        RUN_FINDING_ROLLBACK_FLAGS+=("${rollback_sup}")
        return 0
    fi

    # ── EXCEPTION CHECK ───────────────────────────────────────────────────────
    if declare -f is_excepted > /dev/null 2>&1 && is_excepted "${finding_id}"; then
        log_notice "runner" "[${finding_id}] EXCEPTED — ${EXCEPTION_TYPE}: ${EXCEPTION_REASON}"
        local exc_detail="Accepted Risk: ${EXCEPTION_REASON} (Auth: ${EXCEPTION_AUTH})"
        RUN_FINDING_IDS+=("${finding_id}")
        RUN_FINDING_TITLES+=("${title}")
        RUN_FINDING_SEVERITIES+=("${severity}")
        RUN_FINDING_STATUSES+=("accepted_risk")
        RUN_FINDING_DETAILS+=("${exc_detail}")
        RUN_FINDING_MANUAL_FLAGS+=("${manual_review}")
        RUN_FINDING_ROLLBACK_FLAGS+=("${rollback_sup}")
        # Record history for excepted findings too
        if declare -f record_finding_history > /dev/null 2>&1; then
            record_finding_history "${finding_id}" "${run_id:-no_run}" "${mode}" "accepted_risk" "${exc_detail}"
        fi
        return 0
    fi

    log_info "runner" "--------------------------------------------------------"
    log_info "runner" "[${finding_id}] ${title} (Severity: ${severity})"

    # ── APPLICABILITY CHECK ───────────────────────────────────────────────────
    if declare -F "${appl_func}" > /dev/null; then
        if ! "${appl_func}"; then
            log_notice "runner" "Status: ${STATUS_NOT_APPLICABLE} (Prerequisites not met on host)"
            RUN_FINDING_IDS+=("${finding_id}")
            RUN_FINDING_TITLES+=("${title}")
            RUN_FINDING_SEVERITIES+=("${severity}")
            RUN_FINDING_STATUSES+=("${STATUS_NOT_APPLICABLE}")
            RUN_FINDING_DETAILS+=("Not applicable to this system configuration")
            RUN_FINDING_MANUAL_FLAGS+=("${manual_review}")
            RUN_FINDING_ROLLBACK_FLAGS+=("${rollback_sup}")
            declare -f record_finding_history > /dev/null 2>&1 && \
                record_finding_history "${finding_id}" "${run_id:-no_run}" "${mode}" \
                    "${STATUS_NOT_APPLICABLE}" "Not applicable to this host"
            return 0
        fi
    fi

    local status_output=""
    local final_status=""
    local final_details=""

    case "${mode}" in
        check)
            if declare -F "${check_func}" > /dev/null; then
                set +e
                status_output="$("${check_func}" 2>/dev/null)"
                set -e
                final_status="$(echo "${status_output}" | head -n1 | cut -d':' -f1 | tr -d ' ')"
                final_details="$(echo "${status_output}" | head -n1 | cut -d':' -f2- | sed 's|^ *||')"
            else
                final_status="${STATUS_UNSUPPORTED}"
                final_details="Check function not implemented"
            fi
            ;;

        apply)
            local pre_status=""
            if declare -F "${check_func}" > /dev/null; then
                set +e
                status_output="$("${check_func}" 2>/dev/null)"
                set -e
                pre_status="$(echo "${status_output}" | head -n1 | cut -d':' -f1 | tr -d ' ')"
            fi

            if [[ "${pre_status}" == "${STATUS_COMPLIANT}" ]]; then
                final_status="${STATUS_COMPLIANT}"
                final_details="Already compliant. No changes applied."
            elif [[ "${manual_review}" == "yes" && "${is_dry_run}" != "true" ]]; then
                final_status="${STATUS_MANUAL}"
                final_details="Manual review finding. Automated apply bypassed."
                if declare -F "${manual_func}" > /dev/null; then
                    "${manual_func}"
                fi
            else
                if declare -F "${apply_func}" > /dev/null; then
                    set +e
                    status_output="$("${apply_func}" "${run_id}" "${is_dry_run}" 2>/dev/null)"
                    local apply_rc=$?
                    set -e
                    if [[ ${apply_rc} -ne 0 ]]; then
                        final_status="${STATUS_FAILED}"
                        final_details="Apply function exited with code ${apply_rc}"
                    else
                        final_status="$(echo "${status_output}" | head -n1 | cut -d':' -f1 | tr -d ' ')"
                        final_details="$(echo "${status_output}" | head -n1 | cut -d':' -f2- | sed 's|^ *||')"
                    fi

                    # Show unified diff preview if requested
                    if [[ "${show_diff}" == "true" && -n "${affected_files}" && \
                          "${affected_files}" != "none" && "${affected_files}" != "manual_review" ]]; then
                        local primary_file="${affected_files%%,*}"
                        if [[ -f "${primary_file}" ]]; then
                            local latest_bak
                            latest_bak="$(ls -1t "${STIG_FRAMEWORK_DIR}/state/backups/${run_id}"/*.bak 2>/dev/null | head -n1 || true)"
                            if [[ -n "${latest_bak}" && -f "${latest_bak}" ]]; then
                                echo -e "${CLR_BOLD}--- Proposed Diff for ${primary_file} ---${CLR_RESET}"
                                diff -u --color=always "${latest_bak}" "${primary_file}" 2>/dev/null || true
                                echo "--------------------------------------------------------"
                            fi
                        fi
                    fi
                else
                    final_status="${STATUS_UNSUPPORTED}"
                    final_details="Apply function not implemented"
                fi
            fi
            ;;

        verify)
            local vfunc="${verify_func}"
            declare -F "${vfunc}" > /dev/null || vfunc="${check_func}"
            if declare -F "${vfunc}" > /dev/null; then
                set +e
                status_output="$("${vfunc}" 2>/dev/null)"
                set -e
                final_status="$(echo "${status_output}" | head -n1 | cut -d':' -f1 | tr -d ' ')"
                final_details="$(echo "${status_output}" | head -n1 | cut -d':' -f2- | sed 's|^ *||')"
            else
                final_status="${STATUS_UNSUPPORTED}"
                final_details="Verify function not implemented"
            fi
            ;;
    esac

    # ── COLOR OUTPUT ─────────────────────────────────────────────────────────
    local clr_status="${final_status}"
    case "${final_status}" in
        "${STATUS_COMPLIANT}"|"compliant")   clr_status="${CLR_GREEN}${CLR_BOLD}${final_status}${CLR_RESET}" ;;
        "${STATUS_REMEDIATED}"|"remediated") clr_status="${CLR_GREEN}${CLR_BOLD}${final_status}${CLR_RESET}" ;;
        "${STATUS_PLANNED}"|"planned")       clr_status="${CLR_CYAN}${CLR_BOLD}${final_status}${CLR_RESET}" ;;
        "${STATUS_OPEN}"|"open")             clr_status="${CLR_RED}${CLR_BOLD}${final_status}${CLR_RESET}" ;;
        "${STATUS_FAILED}"|"failed")         clr_status="${CLR_RED}${CLR_BOLD}${final_status}${CLR_RESET}" ;;
        "${STATUS_MANUAL}"|"manual")         clr_status="${CLR_YELLOW}${CLR_BOLD}${final_status}${CLR_RESET}" ;;
        "accepted_risk")                     clr_status="${CLR_MAGENTA}${CLR_BOLD}${final_status}${CLR_RESET}" ;;
        *)                                   clr_status="${CLR_GRAY}${final_status}${CLR_RESET}" ;;
    esac

    printf "  -> Result: %b - %s\n" "${clr_status}" "${final_details}"

    # ── RECORD FINDING ────────────────────────────────────────────────────────
    RUN_FINDING_IDS+=("${finding_id}")
    RUN_FINDING_TITLES+=("${title}")
    RUN_FINDING_SEVERITIES+=("${severity}")
    RUN_FINDING_STATUSES+=("${final_status}")
    RUN_FINDING_DETAILS+=("${final_details}")
    RUN_FINDING_MANUAL_FLAGS+=("${manual_review}")
    RUN_FINDING_ROLLBACK_FLAGS+=("${rollback_sup}")

    # ── HISTORY RECORDING ─────────────────────────────────────────────────────
    if declare -f record_finding_history > /dev/null 2>&1; then
        record_finding_history "${finding_id}" "${run_id:-no_run}" "${mode}" \
            "${final_status}" "${final_details}"
    fi
}

# Runs findings in parallel (check mode only) using background jobs
# with a configurable concurrency limit.
# Usage: run_findings_parallel <finding_id_1> [<finding_id_2> ...]
run_findings_parallel() {
    local -a fids=("$@")
    local max_workers="${STIG_PARALLEL_WORKERS:-4}"
    local total="${#fids[@]}"
    local results_dir
    results_dir="$(mktemp -d)"
    trap 'rm -rf "${results_dir}"' RETURN

    log_notice "runner" "Running ${total} findings in parallel (workers: ${max_workers})"

    local active=0
    local completed=0
    local -a pids=()

    for (( i=0; i<total; i++ )); do
        local fid="${fids[i]}"
        local result_file="${results_dir}/${fid}.result"

        # Launch in background subshell, write JSON-like result to file
        (
            # Subshell has its own copy of arrays — we write result to file
            run_finding_module "${fid}" "check" "" "false" "false" 2>&1
            # Write status to result file after execution
            local last_idx=$(( ${#RUN_FINDING_IDS[@]} - 1 ))
            if [[ ${last_idx} -ge 0 ]]; then
                printf '%s\t%s\t%s\t%s\t%s\t%s\n' \
                    "${RUN_FINDING_IDS[last_idx]}" \
                    "${RUN_FINDING_TITLES[last_idx]}" \
                    "${RUN_FINDING_SEVERITIES[last_idx]}" \
                    "${RUN_FINDING_STATUSES[last_idx]}" \
                    "${RUN_FINDING_MANUAL_FLAGS[last_idx]}" \
                    "${RUN_FINDING_ROLLBACK_FLAGS[last_idx]}" > "${result_file}"
            fi
        ) &
        pids+=($!)
        active=$((active + 1))

        # Throttle: wait for a slot to free up when at max_workers
        if [[ ${active} -ge ${max_workers} ]]; then
            wait "${pids[0]}" 2>/dev/null || true
            pids=("${pids[@]:1}")
            active=$((active - 1))
            completed=$((completed + 1))
        fi
    done

    # Wait for all remaining jobs
    for pid in "${pids[@]:-}"; do
        wait "${pid}" 2>/dev/null || true
    done

    # Collect results from temp files back into main arrays
    for (( i=0; i<total; i++ )); do
        local fid="${fids[i]}"
        local result_file="${results_dir}/${fid}.result"
        if [[ -f "${result_file}" ]]; then
            IFS=$'\t' read -r r_id r_title r_sev r_status r_manual r_rollback < "${result_file}" || true
            RUN_FINDING_IDS+=("${r_id:-${fid}}")
            RUN_FINDING_TITLES+=("${r_title:-unknown}")
            RUN_FINDING_SEVERITIES+=("${r_sev:-MEDIUM}")
            RUN_FINDING_STATUSES+=("${r_status:-unsupported}")
            RUN_FINDING_DETAILS+=("")
            RUN_FINDING_MANUAL_FLAGS+=("${r_manual:-no}")
            RUN_FINDING_ROLLBACK_FLAGS+=("${r_rollback:-no}")
        fi
    done

    log_notice "runner" "Parallel check complete: ${total} findings processed"
}
