#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: tools/auto_sync.sh
# End-to-end automated pipeline: downloads DISA STIGs, scaffolds findings,
# lints modules, runs regression test suite, updates dashboards, and fires alerts.
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export STIG_FRAMEWORK_DIR="${SCRIPT_DIR}"

source "${STIG_FRAMEWORK_DIR}/lib/common.sh"
source "${STIG_FRAMEWORK_DIR}/lib/logging.sh"
source "${STIG_FRAMEWORK_DIR}/lib/alerting.sh"
source "${STIG_FRAMEWORK_DIR}/lib/drift.sh"

LOG_FILE="${STIG_FRAMEWORK_DIR}/state/runs/auto_sync_$(date +%Y%m%d_%H%M%S).log"
log_init_file "${LOG_FILE}"

log_notice "sync" "======================================================="
log_notice "sync" "Starting Automated DISA STIG Synchronization Pipeline"
log_notice "sync" "Timestamp: $(get_iso_timestamp)"
log_notice "sync" "======================================================="

# Get previous run ID for drift detection
PREV_RUN_ID="$(get_latest_run_id 2>/dev/null || echo "")"

# Step 1: Download & Ingest Latest Benchmarks
log_info "sync" "[1/5] Checking and downloading official DISA STIG benchmarks..."
if "${STIG_FRAMEWORK_DIR}/tools/download_stigs.sh" all --scaffold; then
    log_info "sync" "Benchmark download and scaffolding completed successfully."
else
    log_warn "sync" "One or more remote downloads failed; continuing with local catalog."
fi

# Step 2: Validate Finding Modules API Compliance
log_info "sync" "[2/5] Linting all finding modules for API and syntax compliance..."
if "${STIG_FRAMEWORK_DIR}/tools/lint_findings.sh"; then
    log_info "sync" "All finding modules passed linter checks."
else
    log_error "sync" "Linter detected syntax or schema errors in finding modules!"
    send_alert "${ALERT_REMEDIATION_FAILED}" "STIG Sync Failed" "Linter detected syntax errors in finding modules." "CRITICAL"
    exit 1
fi

# Step 3: Run Full Automated Test Suite
log_info "sync" "[3/5] Executing automated verification regression test suite..."
if "${STIG_FRAMEWORK_DIR}/tools/test_suite.sh"; then
    log_info "sync" "Regression test suite passed."
else
    log_error "sync" "Regression test suite encountered failures!"
    send_alert "${ALERT_REMEDIATION_FAILED}" "STIG Sync Failed" "Regression test suite encountered failures." "CRITICAL"
    exit 1
fi

# Step 4: Run Baseline Compliance Check on Local Host
log_info "sync" "[4/5] Executing baseline compliance audit on local host..."
"${STIG_FRAMEWORK_DIR}/main.sh" check --poam --ckl || true

# Step 5: Regenerate Consolidated Reports & HTML Dashboard
log_info "sync" "[5/5] Consolidating fleet inventory & updating visual HTML dashboard..."
"${STIG_FRAMEWORK_DIR}/tools/aggregate_reports.sh"

# Step 6: Drift Detection
NEW_RUN_ID="$(get_latest_run_id 2>/dev/null || echo "")"
if [[ -n "${PREV_RUN_ID}" && -n "${NEW_RUN_ID}" && "${PREV_RUN_ID}" != "${NEW_RUN_ID}" ]]; then
    log_info "sync" "[6/6] Analyzing compliance drift..."
    drift_output="$("${STIG_FRAMEWORK_DIR}/main.sh" diff --from "${PREV_RUN_ID}" --to "${NEW_RUN_ID}" 2>&1 || true)"
    log_info "sync" "Drift Analysis:\n${drift_output}"
fi

# Dispatch Notification
send_alert "${ALERT_SYNC_COMPLETE}" "STIG Synchronization Complete" "Automated pipeline executed successfully." "SUCCESS"

log_notice "sync" "======================================================="
log_notice "sync" "Automated Synchronization & Verification Complete."
log_notice "sync" "Dashboard available at: ${STIG_FRAMEWORK_DIR}/reports/enterprise_dashboard.html"
log_notice "sync" "======================================================="
