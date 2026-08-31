#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238225 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must enforce a minimum 15-character password length.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238225_meta() {
    cat <<META_EOF
ID=V-238225
TITLE=The Ubuntu operating system must enforce a minimum 15-character password length.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=The shorter the password, the lower the number of possible combinations that need to be tested before the password is compromised. 
 
Password complexity, or strength, is a measure of the effectiveness of a password in resisting attempts at guessing and brute-force attacks. Password length is one factor of several that helps to determine strength and how long it takes to crack a password. Use of more characters in a password helps to exponentially increase the time and/or resources required to compromise the password.false
META_EOF
}

V_238225_applicable() {
    return 0
}

V_238225_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the pwquality configuration file enforces a minimum 15-character password length by running the following command: 
 
$ grep -i ^minlen /etc/security/pwquality.conf 
 minlen=15 
 
If \"minlen\" parameter value is not \"15\" or higher or is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to enforce a minimum 15-character password length. 
 
Add or modify the \"minlen\" parameter value to the \"/etc/security/pwquality.conf\" file: 
 
minlen=15
MANUAL_EOF
}

V_238225_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238225_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238225."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238225_verify() {
    V_238225_check
}
