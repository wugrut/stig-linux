#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/manifest.sh
# STIG benchmark manifest loading, validation, and finding discovery.
# ==============================================================================

MANIFESTS_DIR="${MANIFESTS_DIR:-${STIG_FRAMEWORK_DIR}/manifests}"
FINDINGS_DIR="${FINDINGS_DIR:-${STIG_FRAMEWORK_DIR}/findings}"

# Global manifest metadata
MANIFEST_FILE=""
MANIFEST_BENCHMARK_ID=""
MANIFEST_BENCHMARK_TITLE=""
MANIFEST_BENCHMARK_VERSION=""
MANIFEST_BENCHMARK_RELEASE=""
MANIFEST_TARGET_OS=""
MANIFEST_FINDINGS=()

# Finds the default manifest file for a given target OS identifier
get_default_manifest_for_target() {
    local target_os="$1"
    local found_manifest=""

    case "${target_os}" in
        rhel8)
            found_manifest="$(ls -1 "${MANIFESTS_DIR}"/rhel8_stig_*.conf 2>/dev/null | sort -V | tail -n1 || true)"
            ;;
        rhel9)
            found_manifest="$(ls -1 "${MANIFESTS_DIR}"/rhel9_stig_*.conf 2>/dev/null | sort -V | tail -n1 || true)"
            ;;
        rhel10)
            found_manifest="$(ls -1 "${MANIFESTS_DIR}"/rhel10_stig_*.conf 2>/dev/null | sort -V | tail -n1 || true)"
            ;;
        ubuntu20)
            found_manifest="$(ls -1 "${MANIFESTS_DIR}"/ubuntu20_stig_*.conf 2>/dev/null | sort -V | tail -n1 || true)"
            ;;
        ubuntu22)
            found_manifest="$(ls -1 "${MANIFESTS_DIR}"/ubuntu22_stig_*.conf 2>/dev/null | sort -V | tail -n1 || true)"
            ;;
        *)
            found_manifest=""
            ;;
    esac

    echo "${found_manifest}"
}

# Loads and parses a manifest configuration file
load_manifest() {
    local manifest_path="$1"

    if [[ ! -f "${manifest_path}" ]]; then
        log_error "manifest" "Manifest file not found: '${manifest_path}'"
        return 1
    fi

    MANIFEST_FILE="${manifest_path}"
    MANIFEST_FINDINGS=()

    local in_findings_section=false

    while IFS= read -r raw_line || [[ -n "${raw_line}" ]]; do
        # Strip comments and trim whitespace
        local line
        line="$(echo "${raw_line}" | sed 's/#.*$//' | xargs 2>/dev/null || true)"
        [[ -z "${line}" ]] && continue

        if [[ "${line}" =~ ^\[FINDINGS\] ]]; then
            in_findings_section=true
            continue
        elif [[ "${line}" =~ ^\[.*\] ]]; then
            in_findings_section=false
            continue
        fi

        if [[ "${in_findings_section}" == "true" ]]; then
            MANIFEST_FINDINGS+=("${line}")
        else
            case "${line}" in
                BENCHMARK_ID=*)
                    MANIFEST_BENCHMARK_ID="${line#*=}"
                    ;;
                BENCHMARK_TITLE=*)
                    MANIFEST_BENCHMARK_TITLE="${line#*=}"
                    ;;
                BENCHMARK_VERSION=*)
                    MANIFEST_BENCHMARK_VERSION="${line#*=}"
                    ;;
                BENCHMARK_RELEASE=*)
                    MANIFEST_BENCHMARK_RELEASE="${line#*=}"
                    ;;
                TARGET_OS=*)
                    MANIFEST_TARGET_OS="${line#*=}"
                    ;;
            esac
        fi
    done < "${manifest_path}"

    log_info "manifest" "Loaded Benchmark: ${MANIFEST_BENCHMARK_ID:-unknown} (Ver: ${MANIFEST_BENCHMARK_VERSION:-v1} Rel: ${MANIFEST_BENCHMARK_RELEASE:-r1})"
    log_debug "manifest" "Included findings in manifest: ${#MANIFEST_FINDINGS[@]}"
}

# Locates the script module corresponding to a finding ID
# Search order: OS-specific folder (findings/rhel or findings/ubuntu) -> findings/common
resolve_finding_script() {
    local finding_id="$1"
    local os_family="${DETECTED_OS_FAMILY:-common}"

    # Normalize finding name for filename (e.g. V-SSH-001 or V_SSH_001 -> V_SSH_001.sh)
    local sanitized_id="${finding_id//-/_}"

    local candidate_paths=(
        "${FINDINGS_DIR}/${os_family}/${sanitized_id}.sh"
        "${FINDINGS_DIR}/${DETECTED_OS_TARGET}/${sanitized_id}.sh"
        "${FINDINGS_DIR}/common/${sanitized_id}.sh"
    )

    for path in "${candidate_paths[@]}"; do
        if [[ -f "${path}" ]]; then
            echo "${path}"
            return 0
        fi
    done

    echo ""
    return 1
}
