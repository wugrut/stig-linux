#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238224 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must require the change of at least 8 characters when passwords are changed.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238224_meta() {
    cat <<META_EOF
ID=V-238224
TITLE=The Ubuntu operating system must require the change of at least 8 characters when passwords are changed.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION= If the operating system allows the user to consecutively reuse extensive portions of passwords, this increases the chances of password compromise by increasing the window of opportunity for attempts at guessing and brute-force attacks. 
 
The number of changed characters refers to the number of changes required with respect to the total number of positions in the current password. In other words, characters may be the same within the two passwords; however, the positions of the like characters must be different. 
 
If the password length is an odd number then number of changed characters must be rounded up.  For example, a password length of 15 characters must require the change of at least 8 characters.false
META_EOF
}

V_238224_applicable() {
    return 0
}

V_238224_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system requires the change of at least eight characters when passwords are changed. 
 
Determine if the field \"difok\" is set in the \"/etc/security/pwquality.conf\" file with the following command: 
 
$ grep -i \"difok\" /etc/security/pwquality.conf 
difok=8 
 
If the \"difok\" parameter is less than \"8\" or is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to require the change of at least eight characters when passwords are changed. 
 
Add or update the \"/etc/security/pwquality.conf\" file to include the \"difok=8\" parameter: 
 
difok=8
MANUAL_EOF
}

V_238224_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238224_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238224."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238224_verify() {
    V_238224_check
}
