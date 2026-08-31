#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238202 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must enforce 24 hours/1 day as the minimum password lifetime. Passwords for new users must have a 24 hours/1 day minimum password lifetime restriction.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238202_meta() {
    cat <<META_EOF
ID=V-238202
TITLE=The Ubuntu operating system must enforce 24 hours/1 day as the minimum password lifetime. Passwords for new users must have a 24 hours/1 day minimum password lifetime restriction.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Enforcing a minimum password lifetime helps to prevent repeated password changes to defeat the password reuse or history enforcement requirement. If users are allowed to immediately and continually change their password, then the password could be repeatedly changed in a short period of time to defeat the organization's policy regarding password reuse.false
META_EOF
}

V_238202_applicable() {
    return 0
}

V_238202_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system enforces a 24 hours/1 day minimum password lifetime for new user accounts by running the following command: 
 
$ grep -i ^pass_min_days /etc/login.defs 
 
PASS_MIN_DAYS    1 
 
If the \"PASS_MIN_DAYS\" parameter value is less than \"1\" or is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to enforce a 24 hours/1 day minimum password lifetime. 
 
Add or modify the following line in the \"/etc/login.defs\" file: 
 
PASS_MIN_DAYS    1
MANUAL_EOF
}

V_238202_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238202_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238202."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238202_verify() {
    V_238202_check
}
