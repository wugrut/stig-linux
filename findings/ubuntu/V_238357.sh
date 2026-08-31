#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238357 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must synchronize internal information system clocks to the authoritative time source when the time difference is greater than one second.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238357_meta() {
    cat <<META_EOF
ID=V-238357
TITLE=The Ubuntu operating system must synchronize internal information system clocks to the authoritative time source when the time difference is greater than one second.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Inaccurate time stamps make it more difficult to correlate events and can lead to an inaccurate analysis. Determining the correct time a particular event occurred on a system is critical when conducting forensic analysis and investigating system events. 
 
Synchronizing internal information system clocks provides uniformity of time stamps for information systems with multiple system clocks and systems connected over a network. Organizations should consider setting time periods for different types of systems (e.g., financial, legal, or mission-critical systems). 
 
Organizations should also consider endpoints that may not have regular access to the authoritative time server (e.g., mobile, teleworking, and tactical endpoints). This requirement is related to the comparison done every 24 hours in SRG-OS-000355 because a comparison must be done in order to determine the time difference.false
META_EOF
}

V_238357_applicable() {
    return 0
}

V_238357_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the operating system synchronizes internal system clocks to the authoritative time source when the time difference is greater than one second. 
 
Check the value of \"makestep\" by running the following command: 
 
$ sudo grep makestep /etc/chrony/chrony.conf 
 
makestep 1 -1 
 
If the makestep option is commented out or is not set to \"1 -1\", this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure chrony to synchronize the internal system clocks to the authoritative source when the time difference is greater than one second by doing the following: 
 
Edit the \"/etc/chrony/chrony.conf\" file and add: 
 
makestep 1 -1 
 
Restart the chrony service: 
 
$ sudo systemctl restart chrony.service
MANUAL_EOF
}

V_238357_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238357_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238357."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238357_verify() {
    V_238357_check
}
