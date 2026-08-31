#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238336 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must deploy Endpoint Security for Linux Threat Prevention (ENSLTP).
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238336_meta() {
    cat <<META_EOF
ID=V-238336
TITLE=The Ubuntu operating system must deploy Endpoint Security for Linux Threat Prevention (ENSLTP).
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Without the use of automated mechanisms to scan for security flaws on a continuous and/or periodic basis, the operating system or other system components may remain vulnerable to the exploits presented by undetected software flaws. 
 
To support this requirement, the operating system may have an integrated solution incorporating continuous scanning using HBSS and periodic scanning using other tools, as specified in the requirement.false
META_EOF
}

V_238336_applicable() {
    return 0
}

V_238336_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
The Ubuntu operating system is not compliant with this requirement; hence, it is a finding. However, the severity level can be mitigated to a CAT III if the ENSLTP module is installed and running. 
 
Check that the \"mfetp\" package has been installed: 
 
# dpkg -l | grep mfetp 
 
If the \"mfetp\" package is not installed, this finding will remain as a CAT II. 
 
Check that the daemon is running: 
 
# /opt/McAfee/ens/tp/init/mfetpd-control.sh status 
 
If the daemon is not running, this finding will remain as a CAT II.

DISA STIG REMEDIATION FIX TEXT:
The Ubuntu operating system is not compliant with this requirement; however, the severity level can be mitigated to a CAT III if the ENSLTP module is installed and running. 
 
Configure the Ubuntu operating system to use ENSLTP. 
 
Install the \"mfetp\" package: 
 
# sudo apt-get install mfetp
MANUAL_EOF
}

V_238336_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238336_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238336."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238336_verify() {
    V_238336_check
}
