#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238209 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system default filesystem permissions must be defined in such a way that all authenticated users can read and modify only their own files.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238209_meta() {
    cat <<META_EOF
ID=V-238209
TITLE=The Ubuntu operating system default filesystem permissions must be defined in such a way that all authenticated users can read and modify only their own files.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Setting the most restrictive default permissions ensures that when new accounts are created they do not have unnecessary access.false
META_EOF
}

V_238209_applicable() {
    return 0
}

V_238209_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system defines default permissions for all authenticated users in such a way that the user can read and modify only their own files. 
 
Verify the Ubuntu operating system defines default permissions for all authenticated users with the following command:  
 
$ grep -i \"umask\" /etc/login.defs 
 
UMASK 077 
 
If the \"UMASK\" variable is set to \"000\", this is a finding with the severity raised to a CAT I. 
 
If the value of \"UMASK\" is not set to \"077\", is commented out, or is missing completely, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the system to define the default permissions for all authenticated users in such a way that the user can read and modify only their own files. 
 
Edit the \"UMASK\" parameter in the \"/etc/login.defs\" file to match the example below: 
 
UMASK 077
MANUAL_EOF
}

V_238209_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238209_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238209."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238209_verify() {
    V_238209_check
}
