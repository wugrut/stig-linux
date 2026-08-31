#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238333 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must be configured to use TCP syncookies.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238333_meta() {
    cat <<META_EOF
ID=V-238333
TITLE=The Ubuntu operating system must be configured to use TCP syncookies.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=DoS is a condition when a resource is not available for legitimate users. When this occurs, the organization either cannot accomplish its mission or must operate at degraded capacity.  
 
Managing excess capacity ensures that sufficient capacity is available to counter flooding attacks. Employing increased capacity and service redundancy may reduce the susceptibility to some DoS attacks. Managing excess capacity may include, for example, establishing selected usage priorities, quotas, or partitioning.false
META_EOF
}

V_238333_applicable() {
    return 0
}

V_238333_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system is configured to use TCP syncookies. 
 
Check the value of TCP syncookies with the following command: 
 
$ sysctl net.ipv4.tcp_syncookies 
net.ipv4.tcp_syncookies = 1 
 
If the value is not \"1\", this is a finding. 
 
Check the saved value of TCP syncookies with the following command: 
 
$ sudo grep -i net.ipv4.tcp_syncookies /etc/sysctl.conf /etc/sysctl.d/* | grep -v '#' 
 
If no output is returned, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to use TCP syncookies by running the following command: 
 
$ sudo sysctl -w net.ipv4.tcp_syncookies=1 
 
If \"1\" is not the system's default value, add or update the following line in \"/etc/sysctl.conf\": 
 
net.ipv4.tcp_syncookies = 1
MANUAL_EOF
}

V_238333_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238333_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238333."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238333_verify() {
    V_238333_check
}
