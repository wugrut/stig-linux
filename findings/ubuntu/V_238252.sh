#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238252 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must generate audit records for successful/unsuccessful uses of the su command.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238252_meta() {
    cat <<META_EOF
ID=V-238252
TITLE=The Ubuntu operating system must generate audit records for successful/unsuccessful uses of the su command.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Without generating audit records that are specific to the security and mission needs of the organization, it would be difficult to establish, correlate, and investigate the events relating to an incident or identify those responsible for one. 
 
Audit records can be generated from various components within the information system (e.g., module or policy filter).false
META_EOF
}

V_238252_applicable() {
    return 0
}

V_238252_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system generates audit records upon successful/unsuccessful attempts to use the \"su\" command. 
 
Check the configured audit rules with the following commands: 
 
$ sudo auditctl -l | grep '/bin/su' 
 
-a always,exit -F path=/bin/su -F perm=x -F auid>=1000 -F auid!=4294967295 -k privileged-priv_change 
 
If the command does not return lines that match the example or the lines are commented out, this is a finding. 
 
Note: The \"-k\" allows for specifying an arbitrary identifier, and the string after it does not need to match the example output above.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to generate audit records when successful/unsuccessful attempts to use the \"su\" command occur. 
 
Add or update the following rules in the \"/etc/audit/rules.d/stig.rules\" file: 
 
-a always,exit -F path=/bin/su -F perm=x -F auid>=1000 -F auid!=4294967295 -k privileged-priv_change  
 
To reload the rules file, issue the following command: 
 
$ sudo augenrules --load
MANUAL_EOF
}

V_238252_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238252_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238252."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238252_verify() {
    V_238252_check
}
