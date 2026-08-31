#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238361 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must allow the use of a temporary password for system logons with an immediate change to a permanent password.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238361_meta() {
    cat <<META_EOF
ID=V-238361
TITLE=The Ubuntu operating system must allow the use of a temporary password for system logons with an immediate change to a permanent password.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Without providing this capability, an account may be created without a password. Non-repudiation cannot be guaranteed once an account is created if a user is not forced to change the temporary password upon initial logon. 
 
Temporary passwords are typically used to allow access when new accounts are created or passwords are changed. It is common practice for administrators to create temporary passwords for user accounts which allow the users to log on, yet force them to change the password once they have successfully authenticated.false
META_EOF
}

V_238361_applicable() {
    return 0
}

V_238361_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify a policy exists that ensures when a user account is created, it is created using a method that forces a user to change their password upon their next login. 
 
If a policy does not exist, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Create a policy that ensures when a user is created, it is created using a method that forces a user to change their password upon their next login. 
 
Below are two examples of how to create a user account that requires the user to change their password upon their next login. 
 
$ sudo chage -d 0 [UserName] 
 
or  
 
$ sudo passwd -e [UserName]
MANUAL_EOF
}

V_238361_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238361_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238361."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238361_verify() {
    V_238361_check
}
