#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: tools/lint_findings.sh
# Linter and API compliance validator for finding modules in findings/.
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export STIG_FRAMEWORK_DIR="${SCRIPT_DIR}"

source "${STIG_FRAMEWORK_DIR}/lib/common.sh"
source "${STIG_FRAMEWORK_DIR}/lib/logging.sh"

log_notice "linter" "Starting STIG Finding Module Linter..."

FINDINGS_ROOT="${STIG_FRAMEWORK_DIR}/findings"
total_modules=0
passed_modules=0
failed_modules=0

# Iterate through all finding scripts
while IFS= read -r -d '' script_path; do
    total_modules=$((total_modules + 1))
    file_basename="$(basename "${script_path}" .sh)"
    clean_func_prefix="${file_basename//-/_}"

    local_errors=()

    # 1. Check Bash Syntax
    if ! bash -n "${script_path}" 2>/dev/null; then
        local_errors+=("Bash syntax check failed (bash -n).")
    fi

    # 2. Source in isolated subshell to check functions and metadata
    validation_output="$(
        (
            source "${STIG_FRAMEWORK_DIR}/lib/common.sh" >/dev/null 2>&1 || true
            source "${STIG_FRAMEWORK_DIR}/lib/logging.sh" >/dev/null 2>&1 || true
            source "${STIG_FRAMEWORK_DIR}/lib/platform_rhel_common.sh" >/dev/null 2>&1 || true
            source "${STIG_FRAMEWORK_DIR}/lib/platform_ubuntu_common.sh" >/dev/null 2>&1 || true
            source "${script_path}"

            meta_func="${clean_func_prefix}_meta"
            appl_func="${clean_func_prefix}_applicable"
            check_func="${clean_func_prefix}_check"
            apply_func="${clean_func_prefix}_apply"
            verify_func="${clean_func_prefix}_verify"

            missing_funcs=()
            declare -F "${meta_func}" >/dev/null || missing_funcs+=("${meta_func}")
            declare -F "${appl_func}" >/dev/null || missing_funcs+=("${appl_func}")
            declare -F "${check_func}" >/dev/null || missing_funcs+=("${check_func}")
            declare -F "${apply_func}" >/dev/null || missing_funcs+=("${apply_func}")
            declare -F "${verify_func}" >/dev/null || missing_funcs+=("${verify_func}")

            if [[ "${#missing_funcs[@]}" -gt 0 ]]; then
                echo "MISSING_FUNCS:${missing_funcs[*]}"
            fi

            # Check metadata fields
            if declare -F "${meta_func}" >/dev/null; then
                raw_meta="$("${meta_func}")"
                for field in ID TITLE SEVERITY SUPPORTED_OS ROLLBACK_SUPPORT MANUAL_REVIEW; do
                    if ! echo "${raw_meta}" | grep -qE "^${field}="; then
                        echo "MISSING_META:${field}"
                    fi
                done
            fi
        ) 2>&1 || echo "CRASH:Subshell failed to source module"
    )"

    if [[ -n "${validation_output}" ]]; then
        while IFS= read -r v_line; do
            [[ -z "${v_line}" ]] && continue
            local_errors+=("${v_line}")
        done <<< "${validation_output}"
    fi

    if [[ "${#local_errors[@]}" -eq 0 ]]; then
        log_info "linter" "[OK] ${file_basename} (${script_path#${STIG_FRAMEWORK_DIR}/})"
        passed_modules=$((passed_modules + 1))
    else
        log_error "linter" "[FAIL] ${file_basename} (${script_path#${STIG_FRAMEWORK_DIR}/})"
        for err in "${local_errors[@]}"; do
            echo -e "       ${CLR_RED}- ${err}${CLR_RESET}"
        done
        failed_modules=$((failed_modules + 1))
    fi

done < <(find "${FINDINGS_ROOT}" -type f -name "*.sh" -print0)

echo ""
log_notice "linter" "======================================================="
log_notice "linter" "Linter Summary: ${total_modules} scanned, ${passed_modules} passed, ${failed_modules} failed."
log_notice "linter" "======================================================="

if [[ "${failed_modules}" -gt 0 ]]; then
    exit 1
fi
exit 0
