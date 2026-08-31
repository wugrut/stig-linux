#!/usr/bin/env bash
# ==============================================================================
# Linux STIG Remediation Management Framework
# Entrypoint: main.sh  — v2.0 with all 12 enhancements
# ==============================================================================

set -euo pipefail

# Determine framework directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export STIG_FRAMEWORK_DIR="${SCRIPT_DIR}"

# Source core libraries
source "${STIG_FRAMEWORK_DIR}/lib/common.sh"
source "${STIG_FRAMEWORK_DIR}/lib/logging.sh"
source "${STIG_FRAMEWORK_DIR}/lib/os_detect.sh"
source "${STIG_FRAMEWORK_DIR}/lib/vault.sh"
source "${STIG_FRAMEWORK_DIR}/lib/backup.sh"
source "${STIG_FRAMEWORK_DIR}/lib/transaction.sh"
source "${STIG_FRAMEWORK_DIR}/lib/rollback.sh"
source "${STIG_FRAMEWORK_DIR}/lib/manifest.sh"
source "${STIG_FRAMEWORK_DIR}/lib/reporting.sh"
source "${STIG_FRAMEWORK_DIR}/lib/runner.sh"
source "${STIG_FRAMEWORK_DIR}/lib/exceptions.sh"
source "${STIG_FRAMEWORK_DIR}/lib/history.sh"
source "${STIG_FRAMEWORK_DIR}/lib/drift.sh"
source "${STIG_FRAMEWORK_DIR}/lib/poam.sh"
source "${STIG_FRAMEWORK_DIR}/lib/ckl.sh"
source "${STIG_FRAMEWORK_DIR}/lib/alerting.sh"
source "${STIG_FRAMEWORK_DIR}/lib/review.sh"
source "${STIG_FRAMEWORK_DIR}/lib/remote.sh"

# CLI Defaults
CLI_MODE=""
CLI_MANIFEST=""
CLI_FINDING=""
CLI_DRY_RUN=false
CLI_DIFF=false
CLI_ENCRYPT_BACKUPS=false
CLI_VAULT_PASS=""
CLI_RUN_ID=""
CLI_QUIET=false
CLI_VERBOSE=false
CLI_USER="${STIG_SUDO_USER:-}"
CLI_SUDO_PASS="${STIG_SUDO_PASS:-}"
CLI_SEVERITY=""           # NEW: severity filter e.g. HIGH,MEDIUM
CLI_PARALLEL=1            # NEW: parallel check workers
CLI_REMOTE=""             # NEW: remote host user@host
CLI_SSH_KEY=""            # NEW: SSH key path
CLI_SSH_PORT="22"         # NEW: SSH port
CLI_FLEET_FILE=""         # NEW: fleet hosts file
CLI_REPORT_FORMAT="all"  # NEW: report output format
CLI_POAM=false            # NEW: generate POAM report
CLI_CKL=false             # NEW: generate .ckl checklist
CLI_DRIFT_FROM=""         # NEW: drift "from" run ID
CLI_DRIFT_TO=""           # NEW: drift "to" run ID

show_help() {
    cat <<EOF
${CLR_BOLD}Linux STIG Remediation Management Framework (${STIG_FRAMEWORK_VERSION})${CLR_RESET}
Usage: $(basename "$0") <MODE> [OPTIONS]

${CLR_BOLD}MODES:${CLR_RESET}
  ${CLR_CYAN}check${CLR_RESET}           Evaluate compliance status of STIG findings (read-only)
  ${CLR_CYAN}apply${CLR_RESET}           Remediate non-compliant findings (requires root or --dry-run)
  ${CLR_CYAN}verify${CLR_RESET}          Verify current state against compliance rules
  ${CLR_CYAN}rollback${CLR_RESET}        Reverse changes applied in a previous run
  ${CLR_CYAN}review${CLR_RESET}          Interactive step-through review of open findings
  ${CLR_CYAN}diff${CLR_RESET}            Compare two run IDs and show drift (improvements/regressions)
  ${CLR_CYAN}report${CLR_RESET}          Generate assessment reports from state records
  ${CLR_CYAN}exceptions${CLR_RESET}      List all active exceptions and waivers
  ${CLR_CYAN}list-findings${CLR_RESET}   List findings included in the target benchmark manifest

${CLR_BOLD}FILTERING:${CLR_RESET}
  -f, --finding <id>          Target a specific finding ID (e.g. V_SSH_001)
  -s, --severity <level>      Filter by severity: HIGH, MEDIUM, LOW (comma-separated)

${CLR_BOLD}REMOTE / FLEET:${CLR_RESET}
  --remote <user@host>        Execute against a remote host via SSH
  --ssh-key <path>            SSH private key path for remote connections
  --ssh-port <port>           SSH port (default: 22)
  --fleet <hosts_file>        Run against all hosts listed in file (one user@host per line)

${CLR_BOLD}CREDENTIALS:${CLR_RESET}
  -u, --user <user>           Execute with specific user / credential profile
  --sudo-password <pass>      Password for sudo privilege escalation
  --sudo-password-file <f>    Read sudo password from file (safer; avoids ps exposure)
  -K, --ask-pass              Prompt interactively for sudo escalation password

${CLR_BOLD}EXECUTION:${CLR_RESET}
  -d, --dry-run               Simulate execution without modifying system state
  --diff                      Show unified diff of proposed file modifications
  --parallel <N>              Run check mode with N parallel workers (default: 1)
  -m, --manifest <file>       Path to custom STIG benchmark manifest file

${CLR_BOLD}REPORTS & EXPORT:${CLR_RESET}
  -r, --run-id <id>           Specify Run ID (for rollback, report, diff modes)
  --from <run_id>             Drift analysis: starting run ID
  --to <run_id>               Drift analysis: ending run ID (default: latest)
  --poam                      Generate DoD POA&M report (CSV + HTML)
  --ckl                       Generate STIG Viewer 2 .ckl checklist
  --format <fmt>              Report format: all|json|csv|markdown|poam|ckl

${CLR_BOLD}VAULT / ENCRYPTION:${CLR_RESET}
  --encrypt-backups           Encrypt pre-change backups with AES-256-CBC
  --vault-password <pass>     Passphrase for encrypting or decrypting backups
  --vault-password-file <f>   Read vault password from file

${CLR_BOLD}GENERAL:${CLR_RESET}
  -q, --quiet                 Suppress non-essential console output
  -v, --verbose               Enable detailed debug logging
  -h, --help                  Show this help message and exit
  -V, --version               Show framework version and exit

${CLR_BOLD}EXAMPLES:${CLR_RESET}
  # Audit local host (HIGH severity only, parallel)
  sudo ./main.sh check --severity HIGH --parallel 4

  # Scan a remote RHEL9 host via SSH
  ./main.sh check --remote admin@10.0.1.50 --ssh-key ~/.ssh/id_ed25519

  # Scan entire fleet
  ./main.sh check --fleet hosts.txt --ssh-key ~/.ssh/stig_key

  # Interactive remediation review
  sudo ./main.sh review

  # Show drift between two runs
  ./main.sh diff --from 20260830_120000 --to 20260831_183000

  # Generate POAM for latest run
  ./main.sh report --poam

  # Generate STIG Viewer .ckl checklist
  ./main.sh report --ckl --run-id 20260831_183000

  # Apply remediations with encrypted snapshots
  sudo ./main.sh apply --encrypt-backups --vault-password-file /root/.vault_pass
EOF
}

parse_args() {
    if [[ $# -eq 0 ]]; then
        show_help
        exit 0
    fi

    while [[ $# -gt 0 ]]; do
        case "$1" in
            check|apply|verify|rollback|report|list-findings|diff|review|exceptions)
                CLI_MODE="$1"
                shift
                ;;
            -m|--manifest)
                CLI_MANIFEST="$2"
                shift 2
                ;;
            -f|--finding)
                CLI_FINDING="$2"
                shift 2
                ;;
            -s|--severity)
                CLI_SEVERITY="$2"
                shift 2
                ;;
            --parallel)
                CLI_PARALLEL="$2"
                shift 2
                ;;
            --remote)
                CLI_REMOTE="$2"
                shift 2
                ;;
            --ssh-key)
                CLI_SSH_KEY="$2"
                export REMOTE_SSH_KEY="${CLI_SSH_KEY}"
                shift 2
                ;;
            --ssh-port)
                CLI_SSH_PORT="$2"
                export REMOTE_SSH_PORT="${CLI_SSH_PORT}"
                shift 2
                ;;
            --fleet)
                CLI_FLEET_FILE="$2"
                shift 2
                ;;
            --from)
                CLI_DRIFT_FROM="$2"
                shift 2
                ;;
            --to)
                CLI_DRIFT_TO="$2"
                shift 2
                ;;
            --poam)
                CLI_POAM=true
                shift
                ;;
            --ckl)
                CLI_CKL=true
                shift
                ;;
            --format)
                CLI_REPORT_FORMAT="$2"
                shift 2
                ;;
            -u|--user)
                CLI_USER="$2"
                export STIG_SUDO_USER="${CLI_USER}"
                shift 2
                ;;
            --sudo-password)
                CLI_SUDO_PASS="$2"
                export STIG_SUDO_PASS="${CLI_SUDO_PASS}"
                shift 2
                ;;
            --sudo-password-file)
                if [[ ! -f "$2" ]]; then
                    log_error "core" "Sudo password file not found: '$2'"
                    exit 1
                fi
                CLI_SUDO_PASS="$(< "$2")"
                export STIG_SUDO_PASS="${CLI_SUDO_PASS}"
                shift 2
                ;;
            -K|--ask-pass)
                read -s -p "Enter sudo password: " CLI_SUDO_PASS
                echo ""
                export STIG_SUDO_PASS="${CLI_SUDO_PASS}"
                shift
                ;;
            -d|--dry-run)
                CLI_DRY_RUN=true
                shift
                ;;
            --diff)
                CLI_DIFF=true
                shift
                ;;
            --encrypt-backups)
                CLI_ENCRYPT_BACKUPS=true
                shift
                ;;
            --vault-password)
                CLI_VAULT_PASS="$2"
                shift 2
                ;;
            --vault-password-file)
                if [[ ! -f "$2" ]]; then
                    log_error "core" "Vault password file not found: '$2'"
                    exit 1
                fi
                CLI_VAULT_PASS="$(< "$2")"
                shift 2
                ;;
            -r|--run-id)
                CLI_RUN_ID="$2"
                shift 2
                ;;
            -q|--quiet)
                CLI_QUIET=true
                shift
                ;;
            -v|--verbose)
                CLI_VERBOSE=true
                shift
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            -V|--version)
                echo "stig-linux version ${STIG_FRAMEWORK_VERSION}"
                exit 0
                ;;
            *)
                log_error "core" "Unknown argument or option: '$1'"
                show_help
                exit 1
                ;;
        esac
    done

    if [[ -z "${CLI_MODE}" ]]; then
        log_error "core" "No execution mode specified."
        show_help
        exit 1
    fi
}

main() {
    parse_args "$@"

    LOG_QUIET="${CLI_QUIET}"
    LOG_VERBOSE="${CLI_VERBOSE}"

    if [[ "${CLI_ENCRYPT_BACKUPS}" == "true" ]]; then
        VAULT_ENABLED=true
    fi
    if [[ -n "${CLI_VAULT_PASS}" ]]; then
        VAULT_PASSWORD="${CLI_VAULT_PASS}"
    fi

    # Export severity filter for runner.sh
    export STIG_SEVERITY_FILTER="${CLI_SEVERITY}"
    export STIG_PARALLEL_WORKERS="${CLI_PARALLEL}"

    # ── REMOTE / FLEET MODES ──────────────────────────────────────────────────
    if [[ -n "${CLI_REMOTE}" ]]; then
        remote_scan_host "${CLI_REMOTE}" "${CLI_MODE}" "${CLI_DRY_RUN}" \
            "${CLI_FINDING}" "${CLI_SEVERITY}"
        exit $?
    fi

    if [[ -n "${CLI_FLEET_FILE}" ]]; then
        remote_scan_fleet "${CLI_FLEET_FILE}" "${CLI_MODE}" "${CLI_DRY_RUN}"
        exit $?
    fi

    # ── LOCAL EXECUTION ───────────────────────────────────────────────────────
    detect_os
    print_os_summary

    # Load exception registry
    load_exceptions 2>/dev/null || true

    # ── SPECIAL MODES (no manifest needed) ───────────────────────────────────
    if [[ "${CLI_MODE}" == "rollback" ]]; then
        execute_rollback "${CLI_RUN_ID}" "${CLI_DRY_RUN}"
        exit $?
    fi

    if [[ "${CLI_MODE}" == "exceptions" ]]; then
        list_exceptions
        exit 0
    fi

    if [[ "${CLI_MODE}" == "diff" ]]; then
        local from_run="${CLI_DRIFT_FROM:-$(get_previous_run_id)}"
        local to_run="${CLI_DRIFT_TO:-$(get_latest_run_id)}"
        if [[ -z "${from_run}" || -z "${to_run}" ]]; then
            log_error "core" "Not enough run history for drift comparison. Run 'check' or 'apply' at least twice."
            exit 1
        fi
        compare_runs "${from_run}" "${to_run}" --format "${CLI_REPORT_FORMAT:-table}"
        exit 0
    fi

    if [[ "${CLI_MODE}" == "report" && ( "${CLI_POAM}" == "true" || "${CLI_CKL}" == "true" ) ]]; then
        local target_run="${CLI_RUN_ID:-$(get_latest_run_id)}"
        if [[ -z "${target_run}" ]]; then
            log_error "core" "No run ID specified and no completed runs found."
            exit 1
        fi
        [[ "${CLI_POAM}" == "true" ]] && {
            generate_poam_csv "${target_run}"
            generate_poam_html "${target_run}"
        }
        [[ "${CLI_CKL}" == "true" ]] && generate_ckl "${target_run}"
        exit 0
    fi

    # Load OS-specific platform library
    if [[ "${DETECTED_OS_FAMILY}" == "rhel" ]]; then
        case "${DETECTED_OS_TARGET}" in
            rhel8)  source "${STIG_FRAMEWORK_DIR}/lib/platform_rhel8.sh" ;;
            rhel9)  source "${STIG_FRAMEWORK_DIR}/lib/platform_rhel9.sh" ;;
            rhel10) source "${STIG_FRAMEWORK_DIR}/lib/platform_rhel10.sh" ;;
            *)      source "${STIG_FRAMEWORK_DIR}/lib/platform_rhel_common.sh" ;;
        esac
    elif [[ "${DETECTED_OS_FAMILY}" == "ubuntu" ]]; then
        case "${DETECTED_OS_TARGET}" in
            ubuntu20) source "${STIG_FRAMEWORK_DIR}/lib/platform_ubuntu20.sh" ;;
            ubuntu22) source "${STIG_FRAMEWORK_DIR}/lib/platform_ubuntu22.sh" ;;
            *)        source "${STIG_FRAMEWORK_DIR}/lib/platform_ubuntu_common.sh" ;;
        esac
    fi

    # Load manifest
    local target_manifest="${CLI_MANIFEST}"
    if [[ -z "${target_manifest}" ]]; then
        target_manifest="$(get_default_manifest_for_target "${DETECTED_OS_TARGET}")"
        if [[ -z "${target_manifest}" ]]; then
            log_warn "core" "No matching default manifest for '${DETECTED_OS_TARGET}'."
            if [[ "${DETECTED_OS_FAMILY}" == "rhel" ]]; then
                target_manifest="${STIG_FRAMEWORK_DIR}/manifests/rhel9_stig_v1r4.conf"
            else
                target_manifest="${STIG_FRAMEWORK_DIR}/manifests/ubuntu22_stig_v1r1.conf"
            fi
            log_info "core" "Using fallback manifest: ${target_manifest}"
        fi
    fi

    load_manifest "${target_manifest}"

    # ── LIST-FINDINGS ─────────────────────────────────────────────────────────
    if [[ "${CLI_MODE}" == "list-findings" ]]; then
        echo -e "\n${CLR_BOLD}Benchmark: ${MANIFEST_BENCHMARK_ID} (${MANIFEST_BENCHMARK_TITLE})${CLR_RESET}"
        [[ -n "${CLI_SEVERITY}" ]] && echo -e "${CLR_YELLOW}Severity filter: ${CLI_SEVERITY}${CLR_RESET}"
        printf "%-18s | %-8s | %-6s | %-8s | %s\n" "FINDING ID" "SEVERITY" "MANUAL" "ROLLBACK" "TITLE"
        echo "--------------------------------------------------------------------------------"
        for fid in "${MANIFEST_FINDINGS[@]}"; do
            run_finding_module "${fid}" "list" "" false false
        done
        echo ""
        exit 0
    fi

    # Root check for mutating modes
    if [[ "${CLI_MODE}" == "apply" && "${CLI_DRY_RUN}" != "true" ]]; then
        require_root "apply remediations"
    fi

    local current_run_id
    current_run_id="$(generate_run_id)"
    local start_ts
    start_ts="$(get_iso_timestamp)"

    log_init_file "${STIG_FRAMEWORK_DIR}/state/runs/${current_run_id}.log"
    log_notice "core" "======================================================="
    log_notice "core" "Starting STIG Remediation Engine [Mode: ${CLI_MODE}]"
    log_notice "core" "Run ID: ${current_run_id}"
    log_notice "core" "Dry-Run: ${CLI_DRY_RUN} | Diff: ${CLI_DIFF} | Parallel: ${CLI_PARALLEL}"
    log_notice "core" "Severity Filter: ${CLI_SEVERITY:-ALL}"
    log_notice "core" "Benchmark: ${MANIFEST_BENCHMARK_ID}"
    log_notice "core" "======================================================="

    local -a findings_queue=()
    if [[ -n "${CLI_FINDING}" ]]; then
        findings_queue+=("${CLI_FINDING}")
    else
        findings_queue=("${MANIFEST_FINDINGS[@]}")
    fi

    # ── REVIEW MODE ───────────────────────────────────────────────────────────
    if [[ "${CLI_MODE}" == "review" ]]; then
        # First run a check to populate RUN_FINDING_* arrays
        log_info "core" "Running compliance check before interactive review..."
        for fid in "${findings_queue[@]}"; do
            run_finding_module "${fid}" "check" "${current_run_id}" false false
        done
        run_interactive_review "${current_run_id}" "${CLI_DRY_RUN}"
        exit 0
    fi

    # ── PARALLEL CHECK MODE ───────────────────────────────────────────────────
    if [[ "${CLI_MODE}" == "check" && "${CLI_PARALLEL}" -gt 1 ]]; then
        run_findings_parallel "${findings_queue[@]}"
    else
        # ── SEQUENTIAL EXECUTION ──────────────────────────────────────────────
        for fid in "${findings_queue[@]}"; do
            run_finding_module "${fid}" "${CLI_MODE}" "${current_run_id}" "${CLI_DRY_RUN}" "${CLI_DIFF}"
        done
    fi

    local end_ts
    end_ts="$(get_iso_timestamp)"

    update_host_inventory "${current_run_id}" "${CLI_MODE}"
    save_run_state "${current_run_id}" "${CLI_MODE}" "${MANIFEST_BENCHMARK_ID}" \
        "${CLI_DRY_RUN}" "${start_ts}" "${end_ts}"

    generate_markdown_report "${current_run_id}" "${CLI_MODE}" "${MANIFEST_BENCHMARK_ID}" \
        "${CLI_DRY_RUN}" "${start_ts}" "${end_ts}"
    generate_csv_report "${current_run_id}" "${CLI_MODE}" "${MANIFEST_BENCHMARK_ID}" "${CLI_DRY_RUN}"
    generate_json_report "${current_run_id}" "${CLI_MODE}" "${MANIFEST_BENCHMARK_ID}" \
        "${CLI_DRY_RUN}" "${start_ts}" "${end_ts}"

    # Auto-generate POAM and CKL if flags set
    [[ "${CLI_POAM}" == "true" ]] && {
        generate_poam_csv "${current_run_id}" > /dev/null
        generate_poam_html "${current_run_id}" > /dev/null
    }
    [[ "${CLI_CKL}" == "true" ]] && generate_ckl "${current_run_id}" > /dev/null

    # Compute compliance stats for alerting
    local total="${#RUN_FINDING_IDS[@]}"
    local count_compliant=0 count_open=0 count_failed=0
    local -a cat1_open=()
    for (( i=0; i<total; i++ )); do
        case "${RUN_FINDING_STATUSES[i]}" in
            compliant|remediated) count_compliant=$((count_compliant+1)) ;;
            open)
                count_open=$((count_open+1))
                [[ "${RUN_FINDING_SEVERITIES[i]}" == "HIGH" ]] && cat1_open+=("${RUN_FINDING_IDS[i]}")
                ;;
            failed) count_failed=$((count_failed+1)) ;;
        esac
    done

    # Fire alerts
    alert_scan_complete "${current_run_id}" "${CLI_MODE}" "${total}" \
        "${count_compliant}" "${count_open}" "${count_failed}"
    [[ ${#cat1_open[@]} -gt 0 ]] && alert_new_cat1_findings cat1_open

    log_notice "core" "======================================================="
    log_notice "core" "Execution Complete. Reports in '${STIG_FRAMEWORK_DIR}/reports/'"
    log_notice "core" "Run ID: ${current_run_id}"
    log_notice "core" "Compliance: ${count_compliant}/${total} | Open: ${count_open} | Failed: ${count_failed}"
    log_notice "core" "======================================================="
}

main "$@"
