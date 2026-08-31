#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238374 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must have an application firewall enabled.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238374_meta() {
    cat <<META_EOF
ID=V-238374
TITLE=The Ubuntu operating system must have an application firewall enabled.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Firewalls protect computers from network attacks by blocking or limiting access to open network ports. Application firewalls limit which applications are allowed to communicate over the network.false
META_EOF
}

V_238374_applicable() {
    return 0
}

V_238374_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Uncomplicated Firewall is enabled on the system by running the following command: 
 
$ systemctl status ufw.service | grep -i \"active:\" 
 
Active: active (exited) since Mon 2016-10-17 12:30:29 CDT; 1s ago 
 
If the above command returns the status as \"inactive\", this is a finding. 
 
If the Uncomplicated Firewall is not installed, ask the System Administrator if another application firewall is installed. If no application firewall is installed, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Enable the Uncomplicated Firewall by using the following command: 
 
$ sudo systemctl enable ufw.service  
 
If the Uncomplicated Firewall is not currently running on the system, start it with the following command: 
 
$ sudo systemctl start ufw.service
MANUAL_EOF
}

V_238374_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238374_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238374."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238374_verify() {
    V_238374_check
}
