#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238355 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must enable and run the uncomplicated firewall(ufw).
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238355_meta() {
    cat <<META_EOF
ID=V-238355
TITLE=The Ubuntu operating system must enable and run the uncomplicated firewall(ufw).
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

V_238355_applicable() {
    return 0
}

V_238355_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Uncomplicated Firewall is enabled on the system by running the following command: 
 
$ systemctl is-enabled ufw 
 
If the above command returns the status as \"disabled\", this is a finding. 
 
Verify the Uncomplicated Firewall is active on the system by running the following command: 
 
$ systemctl is-active ufw 
 
If the above command returns \"inactive\" or any kind of error, this is a finding. 
 
If the Uncomplicated Firewall is not installed, ask the System Administrator if another application firewall is installed.  
 
If no application firewall is installed, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Enable the Uncomplicated Firewall by using the following command: 
 
$ sudo systemctl enable --now ufw.service
MANUAL_EOF
}

V_238355_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238355_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238355."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238355_verify() {
    V_238355_check
}
