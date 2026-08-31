#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238353 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must be configured to preserve log records from failure events.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238353_meta() {
    cat <<META_EOF
ID=V-238353
TITLE=The Ubuntu operating system must be configured to preserve log records from failure events.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Failure to a known state can address safety or security in accordance with the mission/business needs of the organization. Failure to a known secure state helps prevent a loss of confidentiality, integrity, or availability in the event of a failure of the information system or a component of the system.  
 
Preserving operating system state information helps to facilitate operating system restart and return to the operational mode of the organization with least disruption to mission/business processes.false
META_EOF
}

V_238353_applicable() {
    return 0
}

V_238353_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the log service is configured to collect system failure events. 
 
Check that the log service is installed properly with the following command: 
 
$ dpkg -l | grep rsyslog 
 
ii  rsyslog                                    8.32.0-1ubuntu4                                 amd64        reliable system and kernel logging daemon 
 
If the \"rsyslog\" package is not installed, this is a finding. 
 
Check that the log service is enabled with the following command: 
 
$ systemctl is-enabled rsyslog 
 
enabled 
 
If the command above returns \"disabled\", this is a finding. 
 
Check that the log service is properly running and active on the system with the following command: 
 
$ systemctl is-active rsyslog 
 
active 
 
If the command above returns \"inactive\", this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the log service to collect failure events. 
 
Install the log service (if the log service is not already installed) with the following command: 
 
$ sudo apt-get install rsyslog 
 
Enable the log service with the following command: 
 
$ sudo systemctl enable --now rsyslog
MANUAL_EOF
}

V_238353_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238353_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238353."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238353_verify() {
    V_238353_check
}
