#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238200 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must allow users to directly initiate a session lock for all connection types.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238200_meta() {
    cat <<META_EOF
ID=V-238200
TITLE=The Ubuntu operating system must allow users to directly initiate a session lock for all connection types.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=A session lock is a temporary action taken when a user stops work and moves away from the immediate physical vicinity of the information system but does not want to log out because of the temporary nature of the absence. 
 
The session lock is implemented at the point where session activity can be determined. Rather than be forced to wait for a period of time to expire before the user session can be locked, the Ubuntu operating systems need to provide users with the ability to manually invoke a session lock so users may secure their session if they need to temporarily vacate the immediate physical vicinity.

Satisfies: SRG-OS-000030-GPOS-00011, SRG-OS-000031-GPOS-00012false
META_EOF
}

V_238200_applicable() {
    return 0
}

V_238200_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system has the \"vlock\" package installed by running the following command: 
 
$ dpkg -l | grep vlock 
 
If \"vlock\" is not installed, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Install the \"vlock\" package (if it is not already installed) by running the following command: 
 
$ sudo apt-get install vlock
MANUAL_EOF
}

V_238200_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238200_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238200."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238200_verify() {
    V_238200_check
}
