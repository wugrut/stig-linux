#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_FAILLOCK_001
# Title: Configure Account Lockout Thresholds (/etc/security/faillock.conf)
# Target OS: RHEL 8/9/10, Ubuntu 20.04/22.04
# ==============================================================================

V_FAILLOCK_001_meta() {
    cat <<EOF
ID=V-FAILLOCK-001
TITLE=Configure Consecutive Failed Logon Attempt Lockout (pam_faillock)
SEVERITY=HIGH
SUPPORTED_OS=rhel8,rhel9,rhel10,ubuntu20,ubuntu22
ROLLBACK_SUPPORT=yes
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=no
AFFECTED_FILES=/etc/security/faillock.conf
AFFECTED_SERVICES=none
DESCRIPTION=Enforce account lockout after 3 consecutive failed authentication attempts within a 15 minute window (deny=3, fail_interval=900, unlock_time=900, even_deny_root).
EOF
}

V_FAILLOCK_001_applicable() {
    [[ -f "/etc/security/faillock.conf" ]] || [[ -f "/usr/sbin/faillock" ]] || [[ -f "/usr/bin/faillock" ]]
}

V_FAILLOCK_001_check() {
    if ! V_FAILLOCK_001_applicable; then
        echo "${STATUS_NOT_APPLICABLE}: pam_faillock / faillock.conf not installed."
        return 0
    fi

    local conf="/etc/security/faillock.conf"
    if [[ ! -f "${conf}" ]]; then
        echo "${STATUS_OPEN}: /etc/security/faillock.conf is missing."
        return 0
    fi

    local deny fail_int unlock_time
    deny="$(grep -E "^[[:space:]]*deny[[:space:]]*=" "${conf}" 2>/dev/null | tail -n1 | awk -F'=' '{print $2}' | xargs || echo "unset")"
    fail_int="$(grep -E "^[[:space:]]*fail_interval[[:space:]]*=" "${conf}" 2>/dev/null | tail -n1 | awk -F'=' '{print $2}' | xargs || echo "unset")"
    unlock_time="$(grep -E "^[[:space:]]*unlock_time[[:space:]]*=" "${conf}" 2>/dev/null | tail -n1 | awk -F'=' '{print $2}' | xargs || echo "unset")"

    if [[ "${deny}" =~ ^[1-3]$ ]] && [[ "${fail_int}" -ge 900 2>/dev/null ]] && [[ "${unlock_time}" -ge 900 2>/dev/null || "${unlock_time}" == "0" ]]; then
        echo "${STATUS_COMPLIANT}: faillock thresholds compliant (deny: ${deny}, interval: ${fail_int}s, unlock: ${unlock_time}s)."
        return 0
    fi

    echo "${STATUS_OPEN}: faillock thresholds non-compliant (deny: ${deny}, interval: ${fail_int}, unlock: ${unlock_time})."
    return 0
}

V_FAILLOCK_001_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"
    local conf="/etc/security/faillock.conf"

    log_info "V_FAILLOCK_001" "Configuring /etc/security/faillock.conf lockout thresholds"

    if [[ "${is_dry_run}" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Would configure deny=3, fail_interval=900, unlock_time=900, even_deny_root in ${conf}."
        return 0
    fi

    local backup_path="none"
    if [[ -f "${conf}" ]]; then
        backup_path="$(create_file_backup "${conf}" "${run_id}" "V_FAILLOCK_001")"
        local orig_sha orig_mode orig_owner
        orig_sha="$(calc_sha256 "${conf}")"
        orig_mode="$(stat -c "%a" "${conf}" 2>/dev/null || echo "0644")"
        orig_owner="$(stat -c "%u:%g" "${conf}" 2>/dev/null || echo "0:0")"
        tx_record_file "${run_id}" "V_FAILLOCK_001" "${conf}" "${backup_path}" "${orig_sha}" "${orig_mode}" "${orig_owner}"
    fi

    ensure_dir "$(dirname "${conf}")" 0755

    cat <<EOF > "${conf}"
# STIG Faillock Lockout Configuration
dir = /var/run/faillock
audit
silent
deny = 3
fail_interval = 900
unlock_time = 900
even_deny_root
root_unlock_time = 900
EOF
    chmod 0644 "${conf}"
    chown root:root "${conf}" 2>/dev/null || true

    echo "${STATUS_REMEDIATED}: Configured standard pam_faillock settings in ${conf}."
    return 0
}

V_FAILLOCK_001_verify() {
    V_FAILLOCK_001_check
}
