#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: tools/new_finding.sh
# Interactive and CLI helper to scaffold a new standardized finding module.
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export STIG_FRAMEWORK_DIR="${SCRIPT_DIR}"

source "${STIG_FRAMEWORK_DIR}/lib/common.sh"
source "${STIG_FRAMEWORK_DIR}/lib/logging.sh"

show_usage() {
    cat <<EOF
${CLR_BOLD}STIG Finding Module Generator${CLR_RESET}
Usage: $(basename "$0") [OPTIONS]

${CLR_BOLD}OPTIONS:${CLR_RESET}
  -i, --id <ID>           Finding ID (e.g. V-CUSTOM-001 or V_CUSTOM_001)
  -t, --title <title>     Title of the finding
  -s, --severity <sev>    Severity: HIGH, MEDIUM, LOW, INFORMATIONAL (Default: MEDIUM)
  -o, --os <target>       Supported OS: common, rhel, ubuntu, rhel9, etc. (Default: common)
  -d, --desc <text>       Brief description
  -f, --files <paths>     Affected configuration files (comma-separated)
  -m, --manual            Mark as manual-review only finding
  -h, --help              Show this help menu

${CLR_BOLD}EXAMPLE:${CLR_RESET}
  ./tools/new_finding.sh --id V-NTP-001 --title "Configure NTP Chrony Daemon" --severity HIGH --os common
EOF
}

F_ID=""
F_TITLE="Custom Security Finding"
F_SEVERITY="MEDIUM"
F_OS="common"
F_DESC="Security Technical Implementation Rule"
F_FILES="/etc/custom.conf"
F_MANUAL="no"

while [[ $# -gt 0 ]]; do
    case "$1" in
        -i|--id) F_ID="$2"; shift 2 ;;
        -t|--title) F_TITLE="$2"; shift 2 ;;
        -s|--severity) F_SEVERITY="$(to_upper "$2")"; shift 2 ;;
        -o|--os) F_OS="$2"; shift 2 ;;
        -d|--desc) F_DESC="$2"; shift 2 ;;
        -f|--files) F_FILES="$2"; shift 2 ;;
        -m|--manual) F_MANUAL="yes"; shift ;;
        -h|--help) show_usage; exit 0 ;;
        *) log_error "new_finding" "Unknown argument: $1"; show_usage; exit 1 ;;
    esac
done

if [[ -z "${F_ID}" ]]; then
    # Interactive prompt if executed in terminal without flags
    if [[ -t 0 ]]; then
        read -r -p "Enter Finding ID (e.g. V-CUSTOM-001): " F_ID
        read -r -p "Enter Finding Title: " F_TITLE
        read -r -p "Enter Severity (HIGH/MEDIUM/LOW): " F_SEVERITY
        read -r -p "Target OS (common/rhel/ubuntu): " F_OS
    else
        log_error "new_finding" "Finding ID (-i/--id) is required."
        show_usage
        exit 1
    fi
fi

clean_func_id="${F_ID//-/_}"
clean_disp_id="${F_ID//_/-}"

target_dir="${STIG_FRAMEWORK_DIR}/findings/${F_OS}"
ensure_dir "${target_dir}" 0755
target_file="${target_dir}/${clean_func_id}.sh"

if [[ -f "${target_file}" ]]; then
    log_warn "new_finding" "File '${target_file}' already exists. Refusing to overwrite."
    exit 1
fi

cat <<EOF > "${target_file}"
#!/usr/bin/env bash
# ==============================================================================
# Finding Module: ${clean_func_id}
# Title: ${F_TITLE}
# Target OS: ${F_OS}
# ==============================================================================

${clean_func_id}_meta() {
    cat <<EOF
ID=${clean_disp_id}
TITLE=${F_TITLE}
SEVERITY=${F_SEVERITY}
SUPPORTED_OS=${F_OS}
ROLLBACK_SUPPORT=yes
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=${F_MANUAL}
AFFECTED_FILES=${F_FILES}
AFFECTED_SERVICES=none
DESCRIPTION=${F_DESC}
EOF
}

${clean_func_id}_applicable() {
    # Check if target packages or configuration files exist
    return 0
}

${clean_func_id}_check() {
    # TODO: Implement compliance inspection logic
    local is_compliant=false

    if [[ "\${is_compliant}" == "true" ]]; then
        echo "\${STATUS_COMPLIANT}: System is compliant with ${clean_disp_id}."
        return 0
    fi

    echo "\${STATUS_OPEN}: Configuration does not meet standard."
    return 0
}

${clean_func_id}_apply() {
    local run_id="\${1:-}"
    local is_dry_run="\${2:-false}"

    log_info "${clean_func_id}" "Applying remediation for ${clean_disp_id}"

    if [[ "\${is_dry_run}" == "true" ]]; then
        echo "\${STATUS_PLANNED}: [Dry-Run] Would apply remediation for ${clean_disp_id}."
        return 0
    fi

    # Snapshot target file before mutation
    local target_file="${F_FILES%%,*}"
    if [[ -f "\${target_file}" ]]; then
        local bak_path orig_sha orig_mode orig_owner
        bak_path="\$(create_file_backup "\${target_file}" "\${run_id}" "${clean_func_id}")"
        orig_sha="\$(calc_sha256 "\${target_file}")"
        orig_mode="\$(stat -c "%a" "\${target_file}" 2>/dev/null || echo "0644")"
        orig_owner="\$(stat -c "%u:%g" "\${target_file}" 2>/dev/null || echo "0:0")"
        tx_record_file "\${run_id}" "${clean_func_id}" "\${target_file}" "\${bak_path}" "\${orig_sha}" "\${orig_mode}" "\${orig_owner}"
    fi

    # TODO: Perform actual remediation here

    echo "\${STATUS_REMEDIATED}: Applied remediation for ${clean_disp_id}."
    return 0
}

${clean_func_id}_verify() {
    ${clean_func_id}_check
}
EOF

chmod 0755 "${target_file}"
log_notice "new_finding" "Successfully created finding module at: ${target_file}"
log_info "new_finding" "Remember to add '${clean_func_id}' to relevant manifests in 'manifests/*.conf'"
