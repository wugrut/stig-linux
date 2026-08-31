#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_PAM_AUTHSELECT_001 (RHEL)
# Title: Validate and Enforce PAM Profile via Authselect (sssd / faillock)
# Target OS: RHEL 8, 9, 10
# ==============================================================================

V_PAM_AUTHSELECT_001_meta() {
    cat <<EOF
ID=V-PAM-AUTHSELECT-001
TITLE=Configure and Validate PAM Profile Integrity via Authselect
SEVERITY=HIGH
SUPPORTED_OS=rhel8,rhel9,rhel10
ROLLBACK_SUPPORT=yes
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=no
AFFECTED_FILES=/etc/pam.d/system-auth,/etc/pam.d/password-auth,/etc/authselect/authselect.conf
AFFECTED_SERVICES=none
DESCRIPTION=The operating system must use authselect to manage PAM configuration files and enforce faillock and access control features.
EOF
}

V_PAM_AUTHSELECT_001_applicable() {
    [[ "${DETECTED_OS_FAMILY}" == "rhel" ]] && command -v authselect >/dev/null 2>&1
}

V_PAM_AUTHSELECT_001_check() {
    if ! V_PAM_AUTHSELECT_001_applicable; then
        echo "${STATUS_NOT_APPLICABLE}: authselect utility not present on system."
        return 0
    fi

    # Check authselect profile integrity
    if ! authselect check >/dev/null 2>&1; then
        echo "${STATUS_OPEN}: authselect profile integrity check failed (manual edits detected in /etc/pam.d)."
        return 0
    fi

    local current_prof
    current_prof="$(authselect current 2>/dev/null | grep -i "Profile ID:" | awk '{print $3}' || echo "none")"

    local current_features
    current_features="$(authselect current 2>/dev/null | grep -i "Enabled features:" || echo "")"

    if [[ "${current_prof}" =~ (sssd|minimal) ]] && echo "${current_features}" | grep -q "with-faillock"; then
        echo "${STATUS_COMPLIANT}: authselect profile '${current_prof}' is active with-faillock."
        return 0
    fi

    echo "${STATUS_OPEN}: authselect profile '${current_prof}' missing required with-faillock feature."
    return 0
}

V_PAM_AUTHSELECT_001_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    log_info "V_PAM_AUTHSELECT_001" "Enforcing authselect sssd profile with-faillock with-mkhomedir"

    if [[ "${is_dry_run}" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Would execute 'authselect select sssd with-faillock with-mkhomedir --force'."
        return 0
    fi

    # Backup critical PAM files
    for p_file in /etc/pam.d/system-auth /etc/pam.d/password-auth /etc/authselect/authselect.conf; do
        if [[ -f "${p_file}" ]]; then
            local bak_path
            bak_path="$(create_file_backup "${p_file}" "${run_id}" "V_PAM_AUTHSELECT_001")"
            local orig_sha orig_mode orig_owner
            orig_sha="$(calc_sha256 "${p_file}")"
            orig_mode="$(stat -c "%a" "${p_file}" 2>/dev/null || echo "0644")"
            orig_owner="$(stat -c "%u:%g" "${p_file}" 2>/dev/null || echo "0:0")"
            tx_record_file "${run_id}" "V_PAM_AUTHSELECT_001" "${p_file}" "${bak_path}" "${orig_sha}" "${orig_mode}" "${orig_owner}"
        fi
    done

    authselect select sssd with-faillock with-mkhomedir --force >/dev/null 2>&1 || {
        echo "${STATUS_FAILED}: Failed to apply authselect profile."
        return 1
    }

    echo "${STATUS_REMEDIATED}: Configured authselect profile 'sssd with-faillock with-mkhomedir'."
    return 0
}

V_PAM_AUTHSELECT_001_verify() {
    V_PAM_AUTHSELECT_001_check
}
