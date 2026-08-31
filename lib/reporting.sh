#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/reporting.sh
# Multi-format report generation (Markdown, CSV, JSON/TSV) & Host Inventory State.
# ==============================================================================

HOSTS_STATE_DIR="${HOSTS_STATE_DIR:-${STIG_FRAMEWORK_DIR}/state/hosts}"
RUNS_STATE_DIR="${RUNS_STATE_DIR:-${STIG_FRAMEWORK_DIR}/state/runs}"
REPORTS_DIR="${REPORTS_DIR:-${STIG_FRAMEWORK_DIR}/reports}"

# Registers or updates host metadata in state/hosts/<hostname>.conf
update_host_inventory() {
    local run_id="$1"
    local mode="$2"

    ensure_dir "${HOSTS_STATE_DIR}" 0750
    local host_file="${HOSTS_STATE_DIR}/${DETECTED_HOSTNAME:-localhost}.conf"

    cat <<EOF > "${host_file}"
# STIG Remediation Host Profile
HOSTNAME=${DETECTED_HOSTNAME:-localhost}
FQDN=${DETECTED_FQDN:-localhost}
OS_NAME=${DETECTED_OS_NAME:-Unknown}
OS_FAMILY=${DETECTED_OS_FAMILY:-unknown}
OS_VERSION_ID=${DETECTED_OS_VERSION_ID:-unknown}
OS_TARGET=${DETECTED_OS_TARGET:-unknown}
KERNEL=${DETECTED_KERNEL:-unknown}
ARCH=${DETECTED_ARCH:-unknown}
FRAMEWORK_VERSION=${STIG_FRAMEWORK_VERSION:-1.0.0}
LAST_SEEN=$(get_iso_timestamp)
LAST_RUN_ID=${run_id}
LAST_MODE=${mode}
EOF
    chmod 0640 "${host_file}" 2>/dev/null || true
    log_debug "reporting" "Updated host inventory state in '${host_file}'"
}

# Saves run metadata and findings TSV record in state/runs/
save_run_state() {
    local run_id="$1"
    local mode="$2"
    local benchmark_id="$3"
    local is_dry_run="$4"
    local start_ts="$5"
    local end_ts="$6"

    ensure_dir "${RUNS_STATE_DIR}" 0750
    local meta_file="${RUNS_STATE_DIR}/${run_id}.meta"
    local tsv_file="${RUNS_STATE_DIR}/${run_id}.tsv"

    # Compute statistics
    local total="${#RUN_FINDING_IDS[@]}"
    local count_compliant=0
    local count_open=0
    local count_remediated=0
    local count_planned=0
    local count_failed=0
    local count_manual=0
    local count_na=0
    local count_unsupported=0

    for st in "${RUN_FINDING_STATUSES[@]}"; do
        case "${st}" in
            "${STATUS_COMPLIANT}") count_compliant=$((count_compliant + 1)) ;;
            "${STATUS_OPEN}") count_open=$((count_open + 1)) ;;
            "${STATUS_REMEDIATED}") count_remediated=$((count_remediated + 1)) ;;
            "${STATUS_PLANNED}") count_planned=$((count_planned + 1)) ;;
            "${STATUS_FAILED}") count_failed=$((count_failed + 1)) ;;
            "${STATUS_MANUAL}") count_manual=$((count_manual + 1)) ;;
            "${STATUS_NOT_APPLICABLE}") count_na=$((count_na + 1)) ;;
            *) count_unsupported=$((count_unsupported + 1)) ;;
        esac
    done

    cat <<EOF > "${meta_file}"
RUN_ID=${run_id}
HOSTNAME=${DETECTED_HOSTNAME:-localhost}
FQDN=${DETECTED_FQDN:-localhost}
OPERATOR=${USER:-$(whoami)}
MODE=${mode}
BENCHMARK_ID=${benchmark_id}
DRY_RUN=${is_dry_run}
START_TIMESTAMP=${start_ts}
END_TIMESTAMP=${end_ts}
TOTAL_FINDINGS=${total}
COUNT_COMPLIANT=${count_compliant}
COUNT_OPEN=${count_open}
COUNT_REMEDIATED=${count_remediated}
COUNT_PLANNED=${count_planned}
COUNT_FAILED=${count_failed}
COUNT_MANUAL=${count_manual}
COUNT_NOT_APPLICABLE=${count_na}
COUNT_UNSUPPORTED=${count_unsupported}
EOF
    chmod 0640 "${meta_file}" 2>/dev/null || true

    # Write per-finding TSV
    printf "FINDING_ID\tTITLE\tSEVERITY\tSTATUS\tMANUAL_REVIEW\tROLLBACK_SUPPORT\tDETAILS\n" > "${tsv_file}"
    for (( i=0; i<total; i++ )); do
        printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\n" \
            "${RUN_FINDING_IDS[i]}" \
            "${RUN_FINDING_TITLES[i]}" \
            "${RUN_FINDING_SEVERITIES[i]}" \
            "${RUN_FINDING_STATUSES[i]}" \
            "${RUN_FINDING_MANUAL_FLAGS[i]}" \
            "${RUN_FINDING_ROLLBACK_FLAGS[i]}" \
            "${RUN_FINDING_DETAILS[i]}" >> "${tsv_file}"
    done
    chmod 0640 "${tsv_file}" 2>/dev/null || true
}

# Generates human-readable Markdown report
generate_markdown_report() {
    local run_id="$1"
    local mode="$2"
    local benchmark_id="$3"
    local is_dry_run="$4"
    local start_ts="$5"
    local end_ts="$6"

    ensure_dir "${REPORTS_DIR}" 0755
    local md_file="${REPORTS_DIR}/${run_id}_report.md"

    local total="${#RUN_FINDING_IDS[@]}"
    local count_compliant=0
    local count_open=0
    local count_remediated=0
    local count_planned=0
    local count_failed=0
    local count_manual=0
    local count_na=0

    for st in "${RUN_FINDING_STATUSES[@]}"; do
        case "${st}" in
            "${STATUS_COMPLIANT}") count_compliant=$((count_compliant + 1)) ;;
            "${STATUS_OPEN}") count_open=$((count_open + 1)) ;;
            "${STATUS_REMEDIATED}") count_remediated=$((count_remediated + 1)) ;;
            "${STATUS_PLANNED}") count_planned=$((count_planned + 1)) ;;
            "${STATUS_FAILED}") count_failed=$((count_failed + 1)) ;;
            "${STATUS_MANUAL}") count_manual=$((count_manual + 1)) ;;
            "${STATUS_NOT_APPLICABLE}") count_na=$((count_na + 1)) ;;
        esac
    done

    cat <<EOF > "${md_file}"
# Linux STIG Technical Assessment & Remediation Report

> **DISCLAIMER & AUDIT NOTICE**
> This report details the **technical assessment and remediation status** produced by the local \`stig-linux\` engine. It does **not** constitute an official accreditation, Authorization to Operate (ATO), or formal DoD certification. Technical compliance metrics reflect script evaluation at the recorded timestamp only.

---

## Executive Summary

| Parameter | Value |
|:---|:---|
| **Run ID** | \`${run_id}\` |
| **Execution Mode** | \`${mode}\` (Dry-Run: \`${is_dry_run}\`) |
| **Target Hostname** | \`${DETECTED_HOSTNAME}\` (\`${DETECTED_FQDN}\`) |
| **Operating System** | ${DETECTED_OS_NAME} (${DETECTED_OS_VERSION_ID}) [Target: \`${DETECTED_OS_TARGET}\`] |
| **Kernel / Arch** | \`${DETECTED_KERNEL}\` (${DETECTED_ARCH}) |
| **Benchmark Profile** | **${benchmark_id}** |
| **Operator** | \`${USER:-$(whoami)}\` |
| **Execution Time** | ${start_ts} to ${end_ts} |

### Compliance Statistics

| Status Category | Count | Percentage |
|:---|:---:|:---:|
| **Compliant** | ${count_compliant} | $(( total > 0 ? (count_compliant * 100) / total : 0 ))% |
| **Remediated** | ${count_remediated} | $(( total > 0 ? (count_remediated * 100) / total : 0 ))% |
| **Planned (Dry-Run)** | ${count_planned} | $(( total > 0 ? (count_planned * 100) / total : 0 ))% |
| **Open (Non-Compliant)** | ${count_open} | $(( total > 0 ? (count_open * 100) / total : 0 ))% |
| **Manual Review Required** | ${count_manual} | $(( total > 0 ? (count_manual * 100) / total : 0 ))% |
| **Failed** | ${count_failed} | $(( total > 0 ? (count_failed * 100) / total : 0 ))% |
| **Not Applicable** | ${count_na} | $(( total > 0 ? (count_na * 100) / total : 0 ))% |
| **Total Findings Evaluated** | **${total}** | **100%** |

---

## Findings Detailed Breakdown

| Finding ID | Severity | Status | Manual | Rollback | Title & Details |
|:---|:---:|:---:|:---:|:---:|:---|
EOF

    for (( i=0; i<total; i++ )); do
        local fid="${RUN_FINDING_IDS[i]}"
        local title="${RUN_FINDING_TITLES[i]}"
        local sev="${RUN_FINDING_SEVERITIES[i]}"
        local st="${RUN_FINDING_STATUSES[i]}"
        local man="${RUN_FINDING_MANUAL_FLAGS[i]}"
        local rb="${RUN_FINDING_ROLLBACK_FLAGS[i]}"
        local det="${RUN_FINDING_DETAILS[i]}"

        # Markdown status badge
        local st_badge="\`${st}\`"
        case "${st}" in
            "${STATUS_COMPLIANT}"|"${STATUS_REMEDIATED}") st_badge="**\`${st}\`**" ;;
            "${STATUS_OPEN}"|"${STATUS_FAILED}") st_badge="**⚠️ \`${st}\`**" ;;
            "${STATUS_MANUAL}") st_badge="🔍 \`${st}\`" ;;
        esac

        cat <<EOF >> "${md_file}"
| **${fid}** | ${sev} | ${st_badge} | ${man} | ${rb} | **${title}**<br>_${det}_ |
EOF
    done

    cat <<EOF >> "${md_file}"

---

## Manual Review Checklist

The following items cannot be fully verified or remediated automatically without contextual mission verification:

EOF

    local has_manual=false
    for (( i=0; i<total; i++ )); do
        if [[ "${RUN_FINDING_MANUAL_FLAGS[i]}" == "yes" || "${RUN_FINDING_STATUSES[i]}" == "${STATUS_MANUAL}" ]]; then
            has_manual=true
            cat <<EOF >> "${md_file}"
- [ ] **${RUN_FINDING_IDS[i]}**: ${RUN_FINDING_TITLES[i]}
  - Current Status: \`${RUN_FINDING_STATUSES[i]}\`
  - Notes: ${RUN_FINDING_DETAILS[i]}

EOF
        fi
    done

    if [[ "${has_manual}" != "true" ]]; then
        echo "_No manual review findings triggered during this run._" >> "${md_file}"
    fi

    log_info "reporting" "Markdown report generated: ${md_file}"
}

# Generates standard CSV report for spreadsheet and compliance database ingestion
generate_csv_report() {
    local run_id="$1"
    local mode="$2"
    local benchmark_id="$3"
    local is_dry_run="$4"

    ensure_dir "${REPORTS_DIR}" 0755
    local csv_file="${REPORTS_DIR}/${run_id}_report.csv"

    cat <<EOF > "${csv_file}"
RunID,Hostname,FQDN,OSTarget,BenchmarkID,Mode,DryRun,FindingID,Title,Severity,Status,ManualReview,RollbackSupport,Details
EOF

    local total="${#RUN_FINDING_IDS[@]}"
    for (( i=0; i<total; i++ )); do
        printf "%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n" \
            "$(escape_csv_cell "${run_id}")" \
            "$(escape_csv_cell "${DETECTED_HOSTNAME}")" \
            "$(escape_csv_cell "${DETECTED_FQDN}")" \
            "$(escape_csv_cell "${DETECTED_OS_TARGET}")" \
            "$(escape_csv_cell "${benchmark_id}")" \
            "$(escape_csv_cell "${mode}")" \
            "$(escape_csv_cell "${is_dry_run}")" \
            "$(escape_csv_cell "${RUN_FINDING_IDS[i]}")" \
            "$(escape_csv_cell "${RUN_FINDING_TITLES[i]}")" \
            "$(escape_csv_cell "${RUN_FINDING_SEVERITIES[i]}")" \
            "$(escape_csv_cell "${RUN_FINDING_STATUSES[i]}")" \
            "$(escape_csv_cell "${RUN_FINDING_MANUAL_FLAGS[i]}")" \
            "$(escape_csv_cell "${RUN_FINDING_ROLLBACK_FLAGS[i]}")" \
            "$(escape_csv_cell "${RUN_FINDING_DETAILS[i]}")" >> "${csv_file}"
    done

    log_info "reporting" "CSV report generated: ${csv_file}"
}

# Generates a clean, valid JSON report without requiring jq or external interpreters
generate_json_report() {
    local run_id="$1"
    local mode="$2"
    local benchmark_id="$3"
    local is_dry_run="$4"
    local start_ts="$5"
    local end_ts="$6"

    ensure_dir "${REPORTS_DIR}" 0755
    local json_file="${REPORTS_DIR}/${run_id}_report.json"

    local total="${#RUN_FINDING_IDS[@]}"

    cat <<EOF > "${json_file}"
{
  "run_id": "${run_id}",
  "timestamp_start": "${start_ts}",
  "timestamp_end": "${end_ts}",
  "mode": "${mode}",
  "dry_run": ${is_dry_run},
  "operator": "${USER:-$(whoami)}",
  "host": {
    "hostname": "${DETECTED_HOSTNAME}",
    "fqdn": "${DETECTED_FQDN}",
    "os_name": "${DETECTED_OS_NAME}",
    "os_version": "${DETECTED_OS_VERSION_ID}",
    "os_target": "${DETECTED_OS_TARGET}",
    "kernel": "${DETECTED_KERNEL}",
    "arch": "${DETECTED_ARCH}"
  },
  "benchmark": {
    "id": "${benchmark_id}",
    "title": "${MANIFEST_BENCHMARK_TITLE:-}",
    "version": "${MANIFEST_BENCHMARK_VERSION:-}",
    "release": "${MANIFEST_BENCHMARK_RELEASE:-}"
  },
  "findings": [
EOF

    for (( i=0; i<total; i++ )); do
        local comma=","
        [[ $((i + 1)) -eq "${total}" ]] && comma=""

        # Escape all JSON-special characters using the safe json_escape() helper
        local safe_title safe_details safe_fid
        safe_fid="$(json_escape "${RUN_FINDING_IDS[i]}")"
        safe_title="$(json_escape "${RUN_FINDING_TITLES[i]}")"
        safe_details="$(json_escape "${RUN_FINDING_DETAILS[i]}")"

        cat <<EOF >> "${json_file}"
    {
      "id": "${safe_fid}",
      "title": "${safe_title}",
      "severity": "${RUN_FINDING_SEVERITIES[i]}",
      "status": "${RUN_FINDING_STATUSES[i]}",
      "manual_review": "${RUN_FINDING_MANUAL_FLAGS[i]}",
      "rollback_supported": "${RUN_FINDING_ROLLBACK_FLAGS[i]}",
      "details": "${safe_details}"
    }${comma}
EOF
    done

    cat <<EOF >> "${json_file}"
  ]
}
EOF

    log_info "reporting" "JSON report generated: ${json_file}"
}
