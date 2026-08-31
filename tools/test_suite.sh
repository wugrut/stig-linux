#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: tools/test_suite.sh
# Comprehensive automated self-test and verification suite.
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export STIG_FRAMEWORK_DIR="${SCRIPT_DIR}"

source "${STIG_FRAMEWORK_DIR}/lib/common.sh"
source "${STIG_FRAMEWORK_DIR}/lib/logging.sh"

TEST_COUNT=0
TEST_PASSED=0
TEST_FAILED=0

run_test() {
    local test_name="$1"
    local cmd="$2"
    TEST_COUNT=$((TEST_COUNT + 1))

    log_info "test" "[RUN] ${test_name}..."
    if eval "${cmd}" >/dev/null 2>&1; then
        echo -e "  -> ${CLR_GREEN}[PASS]${CLR_RESET} ${test_name}"
        TEST_PASSED=$((TEST_PASSED + 1))
    else
        echo -e "  -> ${CLR_RED}[FAIL]${CLR_RESET} ${test_name}"
        TEST_FAILED=$((TEST_FAILED + 1))
    fi
}

log_notice "test" "======================================================="
log_notice "test" "Starting STIG Linux Automated Verification Test Suite"
log_notice "test" "======================================================="

# 1. Finding Module Linter
run_test "Finding Modules API & Syntax Linter" \
    "${STIG_FRAMEWORK_DIR}/tools/lint_findings.sh"

# 2. CLI Help & Version
run_test "CLI Help output (--help)" \
    "${STIG_FRAMEWORK_DIR}/main.sh --help"

run_test "CLI Version output (--version)" \
    "${STIG_FRAMEWORK_DIR}/main.sh --version"

# 3. OS Detection Simulation Tests
TMP_TEST_DIR="$(mktemp -d "${STIG_FRAMEWORK_DIR}/state/test_tmp_XXXXXX" 2>/dev/null || mktemp -d)"
trap 'rm -rf "${TMP_TEST_DIR}"' EXIT

cat <<EOF > "${TMP_TEST_DIR}/rhel9.os-release"
NAME="Red Hat Enterprise Linux"
VERSION="9.2 (Plow)"
ID="rhel"
VERSION_ID="9.2"
PLATFORM_ID="platform:el9"
EOF

run_test "OS Detection (Simulated RHEL 9)" \
    "STIG_OS_RELEASE_FILE=${TMP_TEST_DIR}/rhel9.os-release ${STIG_FRAMEWORK_DIR}/main.sh list-findings"

cat <<EOF > "${TMP_TEST_DIR}/ubuntu22.os-release"
NAME="Ubuntu"
VERSION="22.04.3 LTS (Jammy Jellyfish)"
ID="ubuntu"
VERSION_ID="22.04"
EOF

run_test "OS Detection (Simulated Ubuntu 22.04)" \
    "STIG_OS_RELEASE_FILE=${TMP_TEST_DIR}/ubuntu22.os-release ${STIG_FRAMEWORK_DIR}/main.sh list-findings"

# 4. Manifest Loading
for m_file in "${STIG_FRAMEWORK_DIR}/manifests"/*.conf; do
    m_name="$(basename "${m_file}")"
    run_test "Load Manifest: ${m_name}" \
        "${STIG_FRAMEWORK_DIR}/main.sh list-findings --manifest ${m_file}"
done

# 5. Dry-Run Remediation Simulation
run_test "Dry-Run Apply (V_BANNER_001)" \
    "${STIG_FRAMEWORK_DIR}/main.sh apply --finding V_BANNER_001 --dry-run"

run_test "Dry-Run Apply (V_SYSCTL_001)" \
    "${STIG_FRAMEWORK_DIR}/main.sh apply --finding V_SYSCTL_001 --dry-run"

run_test "Dry-Run Apply (V_PWQUALITY_001)" \
    "${STIG_FRAMEWORK_DIR}/main.sh apply --finding V_PWQUALITY_001 --dry-run"

# 6. Transaction & Rollback Engine Verification
test_tx_rollback() {
    source "${STIG_FRAMEWORK_DIR}/lib/common.sh"
    source "${STIG_FRAMEWORK_DIR}/lib/backup.sh"
    source "${STIG_FRAMEWORK_DIR}/lib/transaction.sh"
    source "${STIG_FRAMEWORK_DIR}/lib/rollback.sh"

    local mock_target="${TMP_TEST_DIR}/mock_config.conf"
    local mock_run_id="test_run_$$"
    echo "ORIGINAL_VALUE=123" > "${mock_target}"

    # Backup & Mutate
    local bak_file
    bak_file="$(create_file_backup "${mock_target}" "${mock_run_id}" "V_TEST_001")"
    tx_record_file "${mock_run_id}" "V_TEST_001" "${mock_target}" "${bak_file}" "none" "0644" "root:root"
    echo "MUTATED_VALUE=999" > "${mock_target}"

    # Execute rollback
    execute_rollback "${mock_run_id}" false >/dev/null 2>&1

    # Verify restoration
    grep -q "ORIGINAL_VALUE=123" "${mock_target}"
}

run_test "Transaction Recording & LIFO Rollback Restoration" \
    "test_tx_rollback"

# 7. XCCDF Scaffolder Verification with Mock XML
cat <<EOF > "${TMP_TEST_DIR}/sample_xccdf.xml"
<?xml version="1.0" encoding="UTF-8"?>
<Benchmark id="MOCK-STIG-BENCHMARK">
  <title>Mock Test STIG Benchmark</title>
  <Group id="V-999901">
    <title>Ensure mock testing security control is enabled</title>
    <description>Mock description for automated verification testing.</description>
    <Rule id="SV-999901r1_rule" severity="high">
      <fixtext fixref="F-999901r1_fix">Set mock setting to enabled in config.</fixtext>
      <check-content>Verify mock setting is enabled.</check-content>
    </Rule>
  </Group>
</Benchmark>
EOF

run_test "XCCDF XML Scaffolding Parser" \
    "${STIG_FRAMEWORK_DIR}/tools/xccdf_scaffold.sh ${TMP_TEST_DIR}/sample_xccdf.xml --output-dir ${TMP_TEST_DIR}/scaffolded_findings --manifest ${TMP_TEST_DIR}/mock_manifest.conf --target-os common"

# 8. Multi-Host Aggregator & HTML Dashboard Generation
run_test "Multi-Host Aggregator & Dashboard Generator" \
    "${STIG_FRAMEWORK_DIR}/tools/aggregate_reports.sh"

echo ""
log_notice "test" "======================================================="
log_notice "test" "Test Suite Complete: ${TEST_PASSED} / ${TEST_COUNT} Passed (${TEST_FAILED} Failed)"
log_notice "test" "======================================================="

if [[ "${TEST_FAILED}" -gt 0 ]]; then
    exit 1
fi
exit 0
