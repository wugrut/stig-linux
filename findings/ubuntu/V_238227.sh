#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238227 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must prevent the use of dictionary words for passwords.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238227_meta() {
    cat <<META_EOF
ID=V-238227
TITLE=The Ubuntu operating system must prevent the use of dictionary words for passwords.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=If the Ubuntu operating system allows the user to select passwords based on dictionary words, then this increases the chances of password compromise by increasing the opportunity for successful guesses and brute-force attacks.false
META_EOF
}

V_238227_applicable() {
    return 0
}

V_238227_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system uses the \"cracklib\" library to prevent the use of dictionary words with the following command: 
 
$ grep dictcheck /etc/security/pwquality.conf 
 
dictcheck=1 
 
If the \"dictcheck\" parameter is not set to \"1\" or is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to prevent the use of dictionary words for passwords. 
 
Add or update the following line in the \"/etc/security/pwquality.conf\" file to include the \"dictcheck=1\" parameter: 
 
dictcheck=1
MANUAL_EOF
}

V_238227_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238227_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238227."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238227_verify() {
    V_238227_check
}
