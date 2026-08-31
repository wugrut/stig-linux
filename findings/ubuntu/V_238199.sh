#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238199 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must retain a user's session lock until that user reestablishes access using established identification and authentication procedures.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238199_meta() {
    cat <<META_EOF
ID=V-238199
TITLE=The Ubuntu operating system must retain a user's session lock until that user reestablishes access using established identification and authentication procedures.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=A session lock is a temporary action taken when a user stops work and moves away from the immediate physical vicinity of the information system but does not want to log out because of the temporary nature of the absence. 
 
The session lock is implemented at the point where session activity can be determined. 
 
Regardless of where the session lock is determined and implemented, once invoked, a session lock of the Ubuntu operating system must remain in place until the user reauthenticates. No other activity aside from reauthentication must unlock the system.

Satisfies: SRG-OS-000028-GPOS-00009, SRG-OS-000029-GPOS-00010false
META_EOF
}

V_238199_applicable() {
    return 0
}

V_238199_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operation system has a graphical user interface session lock enabled.  
 
Note: If the Ubuntu operating system does not have a graphical user interface installed, this requirement is Not Applicable. 
 
Get the \"lock-enabled\" setting to verify the graphical user interface session has the lock enabled with the following command: 
  
$ sudo gsettings get org.gnome.desktop.screensaver lock-enabled 
 
 true  
 
If \"lock-enabled\" is not set to \"true\", this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to allow a user to lock the current graphical user interface session.  
 
Note: If the Ubuntu operating system does not have a graphical user interface installed, this requirement is Not Applicable.  
 
Set the \"lock-enabled\" setting to allow graphical user interface session locks with the following command:  
 
$ sudo gsettings set org.gnome.desktop.screensaver lock-enabled true
MANUAL_EOF
}

V_238199_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238199_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238199."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238199_verify() {
    V_238199_check
}
