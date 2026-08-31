#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238221 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must enforce password complexity by requiring that at least one upper-case character be used.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238221_meta() {
    cat <<META_EOF
ID=V-238221
TITLE=The Ubuntu operating system must enforce password complexity by requiring that at least one upper-case character be used.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Use of a complex password helps to increase the time and resources required to compromise the password. Password complexity, or strength, is a measure of the effectiveness of a password in resisting attempts at guessing and brute-force attacks. 
 
Password complexity is one factor of several that determines how long it takes to crack a password. The more complex the password, the greater the number of possible combinations that need to be tested before the password is compromised.false
META_EOF
}

V_238221_applicable() {
    return 0
}

V_238221_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system enforces password complexity by requiring that at least one upper-case character be used. 
 
Determine if the field \"ucredit\" is set in the \"/etc/security/pwquality.conf\" file with the following command: 
 
$ grep -i \"ucredit\" /etc/security/pwquality.conf  
ucredit=-1 
 
If the \"ucredit\" parameter is greater than \"-1\" or is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Add or update the \"/etc/security/pwquality.conf\" file to contain the \"ucredit\" parameter: 
 
ucredit=-1
MANUAL_EOF
}

V_238221_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238221_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238221."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238221_verify() {
    V_238221_check
}
