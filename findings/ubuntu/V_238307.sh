#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238307 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must immediately notify the SA and ISSO (at a minimum) when allocated audit record storage volume reaches 75% of the repository maximum audit record storage capacity.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238307_meta() {
    cat <<META_EOF
ID=V-238307
TITLE=The Ubuntu operating system must immediately notify the SA and ISSO (at a minimum) when allocated audit record storage volume reaches 75% of the repository maximum audit record storage capacity.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=If security personnel are not notified immediately when storage volume reaches 75% utilization, they are unable to plan for audit record storage capacity expansion.false
META_EOF
}

V_238307_applicable() {
    return 0
}

V_238307_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system notifies the SA and ISSO (at a minimum) when allocated audit record storage volume reaches 75% of the repository maximum audit record storage capacity with the following command: 
 
$ sudo grep ^space_left_action /etc/audit/auditd.conf 
 
space_left_action email 
 
$ sudo grep ^space_left /etc/audit/auditd.conf 
 
space_left 250000 
 
If the \"space_left\" parameter is missing, set to blanks, or set to a value less than 25% of the space free in the allocated audit record storage, this is a finding. 
 
If the \"space_left_action\" parameter is missing or set to blanks, this is a finding. 
 
If the \"space_left_action\" is set to \"syslog\", the system logs the event but does not generate a notification, and this is a finding. 
 
If the \"space_left_action\" is set to \"exec\", the system executes a designated script. If this script informs the SA of the event, this is not a finding. 
 
If the \"space_left_action\" is set to \"email\", check the value of the \"action_mail_acct\" parameter with the following command: 
 
$ sudo grep ^action_mail_acct /etc/audit/auditd.conf 
 
action_mail_acct root@localhost 
 
The \"action_mail_acct\" parameter, if missing, defaults to \"root\". If the \"action_mail_acct parameter\" is not set to the email address of the SA(s) and/or ISSO, this is a finding.   
 
Note: If the email address of the System Administrator
 is on a remote system, a mail package must be available.

DISA STIG REMEDIATION FIX TEXT:
Edit \"/etc/audit/auditd.conf\" and set the \"space_left_action\" parameter to \"exec\" or \"email\".  
 
If the \"space_left_action\" parameter is set to \"email\", set the \"action_mail_acct\" parameter to an email address for the SA and ISSO. 
 
If the \"space_left_action\" parameter is set to \"exec\", ensure the command being executed notifies the SA and ISSO. 
 
Edit \"/etc/audit/auditd.conf\" and set the \"space_left\" parameter to be at least 25% of the repository maximum audit record storage capacity.
MANUAL_EOF
}

V_238307_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238307_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238307."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238307_verify() {
    V_238307_check
}
