#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238234 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must prohibit password reuse for a minimum of five generations.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238234_meta() {
    cat <<META_EOF
ID=V-238234
TITLE=The Ubuntu operating system must prohibit password reuse for a minimum of five generations.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Password complexity, or strength, is a measure of the effectiveness of a password in resisting attempts at guessing and brute-force attacks. If the information system or application allows the user to consecutively reuse their password when that password has exceeded its defined lifetime, the end result is a password that is not changed as per policy requirements.

Satisfies: SRG-OS-000077-GPOS-00045, SRG-OS-000073-GPOS-00041false
META_EOF
}

V_238234_applicable() {
    return 0
}

V_238234_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system prevents passwords from being reused for a minimum of five generations by running the following command: 
 
$ grep -i remember /etc/pam.d/common-password 
 
password [success=1 default=ignore] pam_unix.so obsecure sha512 shadow remember=5 rounds=5000 
 
If the \"remember\" parameter value is not greater than or equal to \"5\", is commented out, or is not set at all, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to prevent passwords from being reused for a minimum of five generations. 
 
Add or modify the \"remember\" parameter value to the following line in \"/etc/pam.d/common-password\" file: 
 
password [success=1 default=ignore] pam_unix.so obsecure sha512 shadow remember=5 rounds=5000
MANUAL_EOF
}

V_238234_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238234_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238234."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238234_verify() {
    V_238234_check
}
