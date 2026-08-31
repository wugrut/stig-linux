#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_SYSCTL_001
# Title: Disable IPv4 Packet Forwarding (net.ipv4.ip_forward = 0)
# Target OS: RHEL 8/9/10, Ubuntu 20.04/22.04
# ==============================================================================

V_SYSCTL_001_meta() {
    cat <<EOF
ID=V-SYSCTL-001
TITLE=Disable IPv4 Packet Forwarding
SEVERITY=MEDIUM
SUPPORTED_OS=rhel8,rhel9,rhel10,ubuntu20,ubuntu22
ROLLBACK_SUPPORT=yes
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=no
AFFECTED_FILES=/etc/sysctl.d/99-stig.conf
AFFECTED_SERVICES=sysctl
DESCRIPTION=IPv4 packet forwarding must be disabled unless the system is an authorized router or gateway.
EOF
}

V_SYSCTL_001_applicable() {
    # Applicable on all standard Linux hosts
    return 0
}

V_SYSCTL_001_check() {
    local live_val
    live_val="$(sysctl -n net.ipv4.ip_forward 2>/dev/null || echo "unknown")"

    local conf_val=""
    if [[ -f "/etc/sysctl.d/99-stig.conf" ]]; then
        conf_val="$(grep -E "^[[:space:]]*net\.ipv4\.ip_forward[[:space:]]*=" /etc/sysctl.d/99-stig.conf 2>/dev/null | tail -n1 | awk -F'=' '{print $2}' | xargs || true)"
    fi

    if [[ "${live_val}" == "0" ]]; then
        if [[ "${conf_val}" == "0" ]]; then
            echo "${STATUS_COMPLIANT}: net.ipv4.ip_forward is 0 (runtime and /etc/sysctl.d/99-stig.conf)."
            return 0
        else
            echo "${STATUS_COMPLIANT}: net.ipv4.ip_forward is 0 at runtime."
            return 0
        fi
    fi

    echo "${STATUS_OPEN}: net.ipv4.ip_forward is '${live_val}' (Expected: 0)."
    return 0
}

V_SYSCTL_001_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    log_info "V_SYSCTL_001" "Remediating sysctl net.ipv4.ip_forward = 0"

    if [[ "${is_dry_run}" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Would set net.ipv4.ip_forward = 0 in /etc/sysctl.d/99-stig.conf and apply live."
        return 0
    fi

    if [[ "${DETECTED_OS_FAMILY}" == "rhel" ]]; then
        rhel_set_sysctl "net.ipv4.ip_forward" "0" "${run_id}" "V_SYSCTL_001"
    else
        ubuntu_set_sysctl "net.ipv4.ip_forward" "0" "${run_id}" "V_SYSCTL_001"
    fi

    echo "${STATUS_REMEDIATED}: Applied net.ipv4.ip_forward = 0."
    return 0
}

V_SYSCTL_001_verify() {
    V_SYSCTL_001_check
}
