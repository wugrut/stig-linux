#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238323 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must limit the number of concurrent sessions to ten for all accounts and/or account types.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238323_meta() {
    cat <<META_EOF
ID=V-238323
TITLE=The Ubuntu operating system must limit the number of concurrent sessions to ten for all accounts and/or account types.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=The Ubuntu operating system management includes the ability to control the number of users and user sessions that utilize an operating system. Limiting the number of allowed users and sessions per user is helpful in reducing the risks related to DoS attacks. 
 
This requirement addresses concurrent sessions for information system accounts and does not address concurrent sessions by single users via multiple system accounts. The maximum number of concurrent sessions should be defined based upon mission needs and the operational environment for each system.false
META_EOF
}

V_238323_applicable() {
    return 0
}

V_238323_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system limits the number of concurrent sessions to 10 for all accounts and/or account types by running the following command: 
 
$ grep maxlogins /etc/security/limits.conf | grep -v '^* hard maxlogins' 
 
The result must contain the following line: 
 
* hard maxlogins 10 
 
If the \"maxlogins\" item is missing or the value is not set to 10 or less or is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to limit the number of concurrent sessions to 10 for all accounts and/or account types. 
 
Add the following line to the top of the \"/etc/security/limits.conf\" file: 
 
* hard maxlogins 10
MANUAL_EOF
}

V_238323_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238323_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238323."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238323_verify() {
    V_238323_check
}
