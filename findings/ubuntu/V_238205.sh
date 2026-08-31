#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238205 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must uniquely identify interactive users.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238205_meta() {
    cat <<META_EOF
ID=V-238205
TITLE=The Ubuntu operating system must uniquely identify interactive users.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=To assure accountability and prevent unauthenticated access, organizational users must be identified and authenticated to prevent potential misuse and compromise of the system. 
 
Organizational users include organizational employees or individuals the organization deems to have equivalent status of employees (e.g., contractors). Organizational users (and processes acting on behalf of users) must be uniquely identified and authenticated to all accesses, except for the following:  
 
1) Accesses explicitly identified and documented by the organization. Organizations document specific user actions that can be performed on the information system without identification or authentication; and 
 
2) Accesses that occur through authorized use of group authenticators without individual authentication. Organizations may require unique identification of individuals in group accounts (e.g., shared privilege accounts) or for detailed accountability of individual activity.

Satisfies: SRG-OS-000104-GPOS-00051, SRG-OS-000121-GPOS-00062false
META_EOF
}

V_238205_applicable() {
    return 0
}

V_238205_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system contains no duplicate User IDs (UIDs) for interactive users with the following command: 
 
$ awk -F \":\" 'list[$3]++{print $1, $3}' /etc/passwd 
 
If output is produced and the accounts listed are interactive user accounts, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Edit the file \"/etc/passwd\" and provide each interactive user account that has a duplicate UID with a unique UID.
MANUAL_EOF
}

V_238205_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238205_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238205."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238205_verify() {
    V_238205_check
}
