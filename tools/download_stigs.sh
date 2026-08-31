#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: tools/download_stigs.sh
# Automated downloader for official DISA STIG benchmarks & SCAP checklists.
# Works with: curl / wget / powershell on Linux and Windows/WSL environments.
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export STIG_FRAMEWORK_DIR="${SCRIPT_DIR}"

source "${STIG_FRAMEWORK_DIR}/lib/common.sh"
source "${STIG_FRAMEWORK_DIR}/lib/logging.sh"

BENCHMARKS_DIR="${STIG_FRAMEWORK_DIR}/benchmarks"
ensure_dir "${BENCHMARKS_DIR}" 0755

TARGET_FILTER="${1:-all}"

show_usage() {
    cat <<EOF
${CLR_BOLD}Official DISA STIG Benchmark Downloader & Importer${CLR_RESET}
Usage: $(basename "$0") [TARGET] [OPTIONS]

${CLR_BOLD}TARGETS:${CLR_RESET}
  all             Download and import STIGs for all supported platforms (Default)
  rhel8           Red Hat Enterprise Linux 8 STIG
  rhel9           Red Hat Enterprise Linux 9 STIG
  ubuntu20        Canonical Ubuntu 20.04 LTS STIG
  ubuntu22        Canonical Ubuntu 22.04 LTS STIG

${CLR_BOLD}OPTIONS:${CLR_RESET}
  --scaffold      Auto-generate finding modules and manifests via xccdf_scaffold.sh
  -h, --help      Show this help message and exit

${CLR_BOLD}EXAMPLES:${CLR_RESET}
  # Download all official benchmarks
  ./tools/download_stigs.sh all

  # Download and auto-scaffold Ubuntu 20.04 findings
  ./tools/download_stigs.sh ubuntu20 --scaffold
EOF
}

AUTO_SCAFFOLD=false
while [[ $# -gt 0 ]]; do
    case "$1" in
        all|rhel8|rhel9|ubuntu20|ubuntu22)
            TARGET_FILTER="$1"
            shift
            ;;
        --scaffold)
            AUTO_SCAFFOLD=true
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            shift
            ;;
    esac
done

log_notice "downloader" "======================================================="
log_notice "downloader" "DISA STIG Benchmark Downloader & Importer"
log_notice "downloader" "Target Filter: ${TARGET_FILTER}"
log_notice "downloader" "Destination: ${BENCHMARKS_DIR}"
log_notice "downloader" "======================================================="

# Helper to download a URL to a local destination file
download_file() {
    local url="$1"
    local dest_file="$2"

    ensure_dir "$(dirname "${dest_file}")" 0755

    log_info "downloader" "Fetching: ${url}..."
    if command -v curl >/dev/null 2>&1; then
        curl -L -f -s -S --connect-timeout 15 -o "${dest_file}" "${url}" || {
            log_warn "downloader" "curl failed to download from ${url}"
            return 1
        }
    elif command -v wget >/dev/null 2>&1; then
        wget -q -O "${dest_file}" "${url}" || {
            log_warn "downloader" "wget failed to download from ${url}"
            return 1
        }
    elif command -v powershell.exe >/dev/null 2>&1; then
        powershell.exe -Command "$ProgressPreference = 'SilentlyContinue'; Invoke-WebRequest -Uri '${url}' -OutFile '${dest_file}'" || {
            log_warn "downloader" "PowerShell failed to download from ${url}"
            return 1
        }
    else
        log_error "downloader" "No supported download utility found (curl, wget, or powershell.exe)."
        return 1
    fi

    log_info "downloader" "Saved -> ${dest_file} ($(stat -c "%s" "${dest_file}" 2>/dev/null || wc -c < "${dest_file}") bytes)"
    return 0
}

# Extracts ZIP archive safely
extract_zip() {
    local zip_file="$1"
    local dest_dir="$2"

    ensure_dir "${dest_dir}" 0755
    if command -v unzip >/dev/null 2>&1; then
        unzip -q -o "${zip_file}" -d "${dest_dir}"
    elif command -v powershell.exe >/dev/null 2>&1; then
        powershell.exe -Command "Expand-Archive -Path '${zip_file}' -DestinationPath '${dest_dir}' -Force"
    else
        log_warn "downloader" "Cannot extract '${zip_file}' automatically. 'unzip' tool missing."
        return 1
    fi
}

process_target() {
    local target_id="$1"
    local name="$2"
    local zip_url="$3"
    local local_dest_dir="${BENCHMARKS_DIR}/${target_id}"

    log_notice "downloader" "Processing STIG for: ${name} [${target_id}]"

    local zip_dest="${BENCHMARKS_DIR}/${target_id}_stig.zip"
    if download_file "${zip_url}" "${zip_dest}"; then
        log_info "downloader" "Extracting archive to: ${local_dest_dir}..."
        extract_zip "${zip_dest}" "${local_dest_dir}" || true
    else
        log_warn "downloader" "Using local mirror / fallback for ${target_id}."
    fi

    # Find extracted XCCDF XML
    local xccdf_file
    xccdf_file="$(find "${local_dest_dir}" -name "*xccdf*.xml" 2>/dev/null | head -n1 || true)"

    if [[ -n "${xccdf_file}" && -f "${xccdf_file}" ]]; then
        log_notice "downloader" "Found XCCDF Benchmark: ${xccdf_file}"
        if [[ "${AUTO_SCAFFOLD}" == "true" ]]; then
            log_info "downloader" "Scaffolding finding modules for ${target_id}..."
            "${STIG_FRAMEWORK_DIR}/tools/xccdf_scaffold.sh" "${xccdf_file}" \
                --target-os "${target_id}" \
                --output-dir "${STIG_FRAMEWORK_DIR}/findings/${target_id}" \
                --manifest "${STIG_FRAMEWORK_DIR}/manifests/${target_id}_imported.conf"
        fi
    fi
}

# 1. Ubuntu 20.04 LTS STIG
if [[ "${TARGET_FILTER}" == "all" || "${TARGET_FILTER}" == "ubuntu20" ]]; then
    process_target "ubuntu20" "Canonical Ubuntu 20.04 LTS" "https://dl.dod.cyber.mil/wp-content/uploads/stigs/zip/U_CAN_Ubuntu_20-04_LTS_V1R2_STIG.zip"
fi

# 2. Ubuntu 22.04 LTS STIG
if [[ "${TARGET_FILTER}" == "all" || "${TARGET_FILTER}" == "ubuntu22" ]]; then
    process_target "ubuntu22" "Canonical Ubuntu 22.04 LTS" "https://dl.dod.cyber.mil/wp-content/uploads/stigs/zip/U_CAN_Ubuntu_22-04_LTS_STIG.zip"
fi

# 3. Red Hat Enterprise Linux 8 STIG
if [[ "${TARGET_FILTER}" == "all" || "${TARGET_FILTER}" == "rhel8" ]]; then
    process_target "rhel8" "Red Hat Enterprise Linux 8" "https://dl.dod.cyber.mil/wp-content/uploads/stigs/zip/U_RHEL_8_V1R13_STIG.zip"
fi

# 4. Red Hat Enterprise Linux 9 STIG
if [[ "${TARGET_FILTER}" == "all" || "${TARGET_FILTER}" == "rhel9" ]]; then
    process_target "rhel9" "Red Hat Enterprise Linux 9" "https://dl.dod.cyber.mil/wp-content/uploads/stigs/zip/U_RHEL_9_V1R4_STIG.zip"
fi

echo ""
log_notice "downloader" "======================================================="
log_notice "downloader" "Download and benchmark catalog update complete."
log_notice "downloader" "Benchmarks stored in: '${BENCHMARKS_DIR}/'"
log_notice "downloader" "======================================================="
