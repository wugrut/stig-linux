#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_UFW_001 (Ubuntu)
# Title: Uncomplicated Firewall (UFW) Status
# Target OS: Ubuntu 20.04, 22.04
# ==============================================================================

V_UFW_001_meta() {
    cat <<EOF
ID=V-UFW-001
TITLE=Verify Uncomplicated Firewall (UFW) Active Status
SEVERITY=HIGH
SUPPORTED_OS=ubuntu20,ubuntu22
ROLLBACK_SUPPORT=yes
REBOOT_REQUIRED=no
SERVICE_RESTART=yes
MANUAL_REVIEW=no
AFFECTED_FILES=/etc/ufw/ufw.conf
AFFECTED_SERVICES=ufw
DESCRIPTION=The host-based packet filtering firewall (UFW) must be active and enabled to control inbound and outbound traffic.
EOF
}

V_UFW_001_applicable() {
    [[ "${DETECTED_OS_FAMILY}" == "ubuntu" ]]
}

V_UFW_001_check() {
    if ! command -v ufw >/dev/null 2>&1; then
        echo "${STATUS_OPEN}: UFW package is not installed."
        return 0
    fi

    local ufw_status
    ufw_status="$(ufw status 2>/dev/null | grep -i "^Status:" | awk '{print $2}' || echo "unknown")"

    if [[ "${ufw_status}" == "active" ]]; then
        echo "${STATUS_COMPLIANT}: UFW firewall is active."
        return 0
    fi

    echo "${STATUS_OPEN}: UFW status is '${ufw_status}' (Expected: active)."
    return 0
}

V_UFW_001_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    log_info "V_UFW_001" "Enabling UFW firewall"

    if [[ "${is_dry_run}" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Would enable ufw service and run 'ufw --force enable'."
        return 0
    fi

    local orig_enabled="unknown"
    local orig_active="unknown"
    if systemctl is-enabled ufw >/dev/null 2>&1; then
        orig_enabled="enabled"
    else
        orig_enabled="disabled"
    fi
    if systemctl is-active --quiet ufw 2>/dev/null; then
        orig_active="active"
    else
        orig_active="inactive"
    fi

    tx_record_service "${run_id}" "V_UFW_001" "ufw" "${orig_enabled}" "${orig_active}"

    # Ensure SSH port 22 is allowed before enabling to avoid lockouts
    ufw allow 22/tcp >/dev/null 2>&1 || true
    ufw --force enable >/dev/null 2>&1 || {
        echo "${STATUS_FAILED}: Failed to enable UFW."
        return 1
    }

    echo "${STATUS_REMEDIATED}: Enabled UFW firewall and ensured port 22/tcp is permitted."
    return 0
}

V_UFW_001_verify() {
    V_UFW_001_check
}
