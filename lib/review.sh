#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/review.sh
# Interactive review mode — steps through open findings one at a time,
# showing STIG details and prompting the operator to Apply, Skip, Waive, or Quit.
# ==============================================================================

# Requires: common.sh, logging.sh, runner.sh, exceptions.sh

# Runs interactive review for all open/non-compliant findings
# Pre-condition: run check mode first, results in RUN_FINDING_* arrays
# Usage: run_interactive_review <run_id> <dry_run>
run_interactive_review() {
    local run_id="$1"
    local is_dry_run="${2:-false}"

    # Source exceptions if not loaded
    if declare -f is_excepted > /dev/null 2>&1; then
        load_exceptions 2>/dev/null || true
    fi

    local total="${#RUN_FINDING_IDS[@]}"
    if [[ ${total} -eq 0 ]]; then
        log_warn "review" "No findings loaded. Run 'check' mode first."
        return 0
    fi

    # Collect only open / non-compliant findings for review
    local -a review_ids=()
    local -a review_titles=()
    local -a review_sevs=()
    local -a review_statuses=()
    local -a review_details=()

    for (( i=0; i<total; i++ )); do
        case "${RUN_FINDING_STATUSES[i]}" in
            open|failed|manual) ;;
            *) continue ;;
        esac
        review_ids+=("${RUN_FINDING_IDS[i]}")
        review_titles+=("${RUN_FINDING_TITLES[i]}")
        review_sevs+=("${RUN_FINDING_SEVERITIES[i]}")
        review_statuses+=("${RUN_FINDING_STATUSES[i]}")
        review_details+=("${RUN_FINDING_DETAILS[i]}")
    done

    local review_total="${#review_ids[@]}"
    if [[ ${review_total} -eq 0 ]]; then
        log_notice "review" "All findings are compliant or not applicable. Nothing to review."
        return 0
    fi

    echo ""
    echo -e "${CLR_BOLD}${CLR_CYAN}╔══════════════════════════════════════════════════════╗"
    echo -e "║   Interactive STIG Review Mode — ${review_total} Open Findings    ║"
    echo -e "╚══════════════════════════════════════════════════════╝${CLR_RESET}"
    echo -e "${CLR_GRAY}Commands: [A]pply  [S]kip  [W]aive  [?]Details  [Q]uit${CLR_RESET}"
    echo ""

    local applied=0 skipped=0 waived=0

    for (( i=0; i<review_total; i++ )); do
        local fid="${review_ids[i]}"
        local title="${review_titles[i]}"
        local sev="${review_sevs[i]}"
        local status="${review_statuses[i]}"
        local details="${review_details[i]}"

        local sev_clr="${CLR_YELLOW}"
        [[ "${sev}" == "HIGH" ]] && sev_clr="${CLR_RED}"
        [[ "${sev}" == "LOW"  ]] && sev_clr="${CLR_GRAY}"

        echo -e "─────────────────────────────────────────────────────────"
        echo -e "${CLR_BOLD}Finding $((i+1)) of ${review_total}: ${fid}${CLR_RESET}"
        echo -e "  Title:    ${title}"
        echo -e "  Severity: ${sev_clr}${CLR_BOLD}${sev}${CLR_RESET}"
        echo -e "  Status:   ${CLR_RED}${status}${CLR_RESET}"
        echo -e "  Details:  ${CLR_GRAY}${details}${CLR_RESET}"
        echo ""

        local choice=""
        while true; do
            printf "%b" "${CLR_BOLD}Action [A/S/W/?/Q]: ${CLR_RESET}"
            read -r -n1 choice
            echo ""
            choice="$(echo "${choice}" | tr '[:upper:]' '[:lower:]')"

            case "${choice}" in
                a)
                    echo -e "  ${CLR_GREEN}→ Applying remediation for ${fid}...${CLR_RESET}"
                    run_finding_module "${fid}" "apply" "${run_id}" "${is_dry_run}" "false"
                    applied=$((applied + 1))
                    break
                    ;;
                s)
                    echo -e "  ${CLR_YELLOW}→ Skipped: ${fid}${CLR_RESET}"
                    skipped=$((skipped + 1))
                    break
                    ;;
                w)
                    printf "  Enter waiver reason: "
                    local waiver_reason=""
                    read -r waiver_reason
                    printf "  Expiry date (YYYY-MM-DD or 'never'): "
                    local waiver_expiry=""
                    read -r waiver_expiry
                    printf "  Authorized by (name/title): "
                    local waiver_auth=""
                    read -r waiver_auth

                    if declare -f add_exception > /dev/null 2>&1; then
                        add_exception "${fid}" "accepted_risk" "${waiver_reason}" \
                            "${waiver_expiry:-never}" "${waiver_auth:-ISSO}"
                        echo -e "  ${CLR_MAGENTA}→ Waiver recorded for ${fid} (expires: ${waiver_expiry:-never})${CLR_RESET}"
                    else
                        echo -e "  ${CLR_YELLOW}→ exceptions.sh not loaded — waiver not saved.${CLR_RESET}"
                    fi
                    waived=$((waived + 1))
                    break
                    ;;
                '?')
                    echo ""
                    echo -e "  ${CLR_BOLD}Finding Details: ${fid}${CLR_RESET}"
                    echo -e "  ${CLR_GRAY}${details}${CLR_RESET}"
                    echo ""
                    # Try to show the module's manual note if available
                    local script_path
                    if declare -f resolve_finding_script > /dev/null 2>&1; then
                        script_path="$(resolve_finding_script "${fid}" 2>/dev/null || true)"
                        if [[ -n "${script_path}" && -f "${script_path}" ]]; then
                            local manual_func="${fid//-/_}_manual_note"
                            source "${script_path}" 2>/dev/null || true
                            if declare -F "${manual_func}" > /dev/null 2>&1; then
                                echo -e "  ${CLR_CYAN}Manual Guidance:${CLR_RESET}"
                                "${manual_func}" | sed 's/^/    /'
                            fi
                        fi
                    fi
                    ;;
                q)
                    echo ""
                    echo -e "${CLR_YELLOW}→ Review session ended by operator.${CLR_RESET}"
                    break 2
                    ;;
                *)
                    echo -e "  ${CLR_GRAY}Invalid input. Use A, S, W, ?, or Q.${CLR_RESET}"
                    ;;
            esac
        done
        echo ""
    done

    echo -e "${CLR_BOLD}═══════════════════════════════════════════════"
    echo -e "Review Summary: Applied=${applied} Skipped=${skipped} Waived=${waived}"
    echo -e "═══════════════════════════════════════════════${CLR_RESET}"
    echo ""
}
