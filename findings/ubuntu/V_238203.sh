#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238203 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must enforce a 60-day maximum password lifetime restriction. Passwords for new users must have a 60-day maximum password lifetime restriction.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238203_meta() {
    cat <<META_EOF
ID=V-238203
TITLE=The Ubuntu operating system must enforce a 60-day maximum password lifetime restriction. Passwords for new users must have a 60-day maximum password lifetime restriction.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Any password, no matter how complex, can eventually be cracked. Therefore, passwords need to be changed periodically. If the operating system does not limit the lifetime of passwords and force users to change their passwords, there is the risk that the operating system passwords could be compromised.false
META_EOF
}

V_238203_applicable() {
    return 0
}

V_238203_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system enforces a 60-day maximum password lifetime for new user accounts by running the following command: 
 
$ grep -i ^pass_max_days /etc/login.defs 
PASS_MAX_DAYS    60 
 
If the \"PASS_MAX_DAYS\" parameter value is less than \"60\" or is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to enforce a 60-day maximum password lifetime. 
 
Add or modify the following line in the \"/etc/login.defs\" file: 
 
PASS_MAX_DAYS    60
MANUAL_EOF
}

V_238203_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238203_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238203."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238203_verify() {
    V_238203_check
}
