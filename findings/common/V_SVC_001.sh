#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_SVC_001
# Title: Disable Insecure / Unnecessary Service (autofs)
# Target OS: RHEL 8/9/10, Ubuntu 20.04/22.04
# ==============================================================================

V_SVC_001_meta() {
    cat <<EOF
ID=V-SVC-001
TITLE=Disable Insecure or Unnecessary Automated Filesystem Service (autofs)
SEVERITY=MEDIUM
SUPPORTED_OS=rhel8,rhel9,rhel10,ubuntu20,ubuntu22
ROLLBACK_SUPPORT=yes
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=no
AFFECTED_FILES=/etc/systemd/system/autofs.service
AFFECTED_SERVICES=autofs
DESCRIPTION=The autofs service must be disabled and masked unless explicitly required for mission support to prevent unauthenticated file system mounting.
EOF
}

V_SVC_001_applicable() {
    # Applicable if autofs unit exists or is installed
    if systemctl list-unit-files autofs.service >/dev/null 2>&1 || [[ -f "/usr/lib/systemd/system/autofs.service" ]] || [[ -f "/lib/systemd/system/autofs.service" ]]; then
        return 0
    fi
    return 1
}

V_SVC_001_check() {
    if ! V_SVC_001_applicable; then
        echo "${STATUS_NOT_APPLICABLE}: autofs service is not installed on this system."
        return 0
    fi

    local is_enabled=false
    local is_active=false

    if systemctl is-enabled autofs 2>/dev/null | grep -qE "(enabled|indirect|static)"; then
        is_enabled=true
    fi

    if systemctl is-active --quiet autofs 2>/dev/null; then
        is_active=true
    fi

    if [[ "${is_enabled}" == "false" && "${is_active}" == "false" ]]; then
        echo "${STATUS_COMPLIANT}: autofs service is disabled and inactive."
        return 0
    fi

    echo "${STATUS_OPEN}: autofs service is running or enabled (enabled: ${is_enabled}, active: ${is_active})."
    return 0
}

V_SVC_001_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    log_info "V_SVC_001" "Stopping and disabling autofs service"

    if [[ "${is_dry_run}" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Would stop, disable, and mask autofs.service."
        return 0
    fi

    if [[ "${DETECTED_OS_FAMILY}" == "rhel" ]]; then
        rhel_disable_service "autofs" "${run_id}" "V_SVC_001"
    else
        ubuntu_disable_service "autofs" "${run_id}" "V_SVC_001"
    fi

    echo "${STATUS_REMEDIATED}: autofs service stopped and masked."
    return 0
}

V_SVC_001_verify() {
    V_SVC_001_check
}
