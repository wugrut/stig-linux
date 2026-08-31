#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238354 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must have an application firewall installed in order to control remote access methods.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238354_meta() {
    cat <<META_EOF
ID=V-238354
TITLE=The Ubuntu operating system must have an application firewall installed in order to control remote access methods.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Remote access services, such as those providing remote access to network devices and information systems, which lack automated control capabilities, increase risk and make remote user access management difficult at best. 
 
Remote access is access to DoD nonpublic information systems by an authorized user (or an information system) communicating through an external, non-organization-controlled network. Remote access methods include, for example, dial-up, broadband, and wireless. 
 
Ubuntu operating system functionality (e.g., RDP) must be capable of taking enforcement action if the audit reveals unauthorized activity. Automated control of remote access sessions allows organizations to ensure ongoing compliance with remote access policies by enforcing connection rules of remote access applications on a variety of information system components (e.g., servers, workstations, notebook computers, smartphones, and tablets).false
META_EOF
}

V_238354_applicable() {
    return 0
}

V_238354_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that the Uncomplicated Firewall is installed with the following command: 
 
$ dpkg -l | grep ufw 
 
ii  ufw         0.36-6 
 
If the \"ufw\" package is not installed, ask the System Administrator if another application firewall is installed.  
 
If no application firewall is installed, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Install the Uncomplicated Firewall by using the following command: 
 
$ sudo apt-get install ufw
MANUAL_EOF
}

V_238354_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238354_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238354."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238354_verify() {
    V_238354_check
}
