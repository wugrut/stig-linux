#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238237 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must enforce a delay of at least 4 seconds between logon prompts following a failed logon attempt.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238237_meta() {
    cat <<META_EOF
ID=V-238237
TITLE=The Ubuntu operating system must enforce a delay of at least 4 seconds between logon prompts following a failed logon attempt.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Limiting the number of logon attempts over a certain time interval reduces the chances that an unauthorized user may gain access to an account.false
META_EOF
}

V_238237_applicable() {
    return 0
}

V_238237_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system enforces a delay of at least 4 seconds between logon prompts following a failed logon attempt with the following command: 
 
$ grep pam_faildelay /etc/pam.d/common-auth 
 
auth    required    pam_faildelay.so    delay=4000000 
 
If the line is not present or is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to enforce a delay of at least 4 seconds between logon prompts following a failed logon attempt. 
 
Edit the file \"/etc/pam.d/common-auth\" and set the parameter \"pam_faildelay\" to a value of  4000000 or greater: 
 
auth    required    pam_faildelay.so    delay=4000000
MANUAL_EOF
}

V_238237_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238237_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238237."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238237_verify() {
    V_238237_check
}
