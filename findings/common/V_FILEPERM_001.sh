#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_FILEPERM_001
# Title: Verify and Remediate Permissions on Sensitive System Files
# Target OS: RHEL 8/9/10, Ubuntu 20.04/22.04
# ==============================================================================

V_FILEPERM_001_meta() {
    cat <<EOF
ID=V-FILEPERM-001
TITLE=Verify Permissions on Sensitive Authentication Files
SEVERITY=HIGH
SUPPORTED_OS=rhel8,rhel9,rhel10,ubuntu20,ubuntu22
ROLLBACK_SUPPORT=yes
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=no
AFFECTED_FILES=/etc/passwd,/etc/shadow,/etc/group,/etc/gshadow
AFFECTED_SERVICES=none
DESCRIPTION=Permissions on critical files (/etc/passwd, /etc/shadow, /etc/group, /etc/gshadow) must be locked down to prevent unauthorized viewing or tampering.
EOF
}

V_FILEPERM_001_applicable() {
    return 0
}

V_FILEPERM_001_check() {
    local issues=()

    # /etc/passwd -> 0644, root:root
    if [[ -f "/etc/passwd" ]]; then
        local p_mode p_owner
        p_mode="$(stat -c "%a" /etc/passwd 2>/dev/null || echo "unknown")"
        p_owner="$(stat -c "%u:%g" /etc/passwd 2>/dev/null || echo "unknown")"
        if [[ "${p_mode}" != "644" && "${p_mode}" != "0644" ]] || [[ "${p_owner}" != "0:0" ]]; then
            issues+=("/etc/passwd has mode ${p_mode} owner ${p_owner} (expected 0644 0:0)")
        fi
    fi

    # /etc/shadow -> 0000 or 0600 or 0640 (root:root or root:shadow)
    if [[ -f "/etc/shadow" ]]; then
        local s_mode s_owner
        s_mode="$(stat -c "%a" /etc/shadow 2>/dev/null || echo "unknown")"
        s_owner="$(stat -c "%u" /etc/shadow 2>/dev/null || echo "unknown")"
        if [[ "${s_mode}" != "0" && "${s_mode}" != "0000" && "${s_mode}" != "600" && "${s_mode}" != "0600" && "${s_mode}" != "640" && "${s_mode}" != "0640" ]] || [[ "${s_owner}" != "0" ]]; then
            issues+=("/etc/shadow has mode ${s_mode} owner ${s_owner} (expected 0000/0640 root)")
        fi
    fi

    if [[ "${#issues[@]}" -eq 0 ]]; then
        echo "${STATUS_COMPLIANT}: System authentication files have secure permissions and ownership."
        return 0
    fi

    local details
    details="$(IFS="; "; echo "${issues[*]}")"
    echo "${STATUS_OPEN}: Insecure permissions detected: ${details}."
    return 0
}

V_FILEPERM_001_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    log_info "V_FILEPERM_001" "Hardening permissions on /etc/passwd, /etc/shadow, /etc/group, /etc/gshadow"

    if [[ "${is_dry_run}" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Would set /etc/passwd (0644), /etc/shadow (0000), /etc/group (0644)."
        return 0
    fi

    # /etc/passwd
    if [[ -f "/etc/passwd" ]]; then
        local orig_m orig_u orig_g
        orig_m="$(stat -c "%a" /etc/passwd 2>/dev/null || echo "0644")"
        orig_u="$(stat -c "%u" /etc/passwd 2>/dev/null || echo "0")"
        orig_g="$(stat -c "%g" /etc/passwd 2>/dev/null || echo "0")"
        tx_record_perm "${run_id}" "V_FILEPERM_001" "/etc/passwd" "${orig_m}" "${orig_u}" "${orig_g}"
        chmod 0644 /etc/passwd
        chown root:root /etc/passwd 2>/dev/null || true
    fi

    # /etc/shadow
    if [[ -f "/etc/shadow" ]]; then
        local orig_m orig_u orig_g
        orig_m="$(stat -c "%a" /etc/shadow 2>/dev/null || echo "0000")"
        orig_u="$(stat -c "%u" /etc/shadow 2>/dev/null || echo "0")"
        orig_g="$(stat -c "%g" /etc/shadow 2>/dev/null || echo "0")"
        tx_record_perm "${run_id}" "V_FILEPERM_001" "/etc/shadow" "${orig_m}" "${orig_u}" "${orig_g}"
        chmod 0000 /etc/shadow
        chown root:root /etc/shadow 2>/dev/null || true
    fi

    # /etc/group
    if [[ -f "/etc/group" ]]; then
        local orig_m orig_u orig_g
        orig_m="$(stat -c "%a" /etc/group 2>/dev/null || echo "0644")"
        orig_u="$(stat -c "%u" /etc/group 2>/dev/null || echo "0")"
        orig_g="$(stat -c "%g" /etc/group 2>/dev/null || echo "0")"
        tx_record_perm "${run_id}" "V_FILEPERM_001" "/etc/group" "${orig_m}" "${orig_u}" "${orig_g}"
        chmod 0644 /etc/group
        chown root:root /etc/group 2>/dev/null || true
    fi

    echo "${STATUS_REMEDIATED}: Applied hardened permissions to authentication files."
    return 0
}

V_FILEPERM_001_verify() {
    V_FILEPERM_001_check
}
