#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238316 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must generate audit records for the /var/run/wtmp file.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238316_meta() {
    cat <<META_EOF
ID=V-238316
TITLE=The Ubuntu operating system must generate audit records for the /var/run/wtmp file.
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

V_238316_applicable() {
    return 0
}

V_238316_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system generates audit records showing start and stop times for user access to the system via the \"/var/run/wtmp\" file. 
 
Check the currently configured audit rules with the following command: 
 
$ sudo auditctl -l | grep '/var/run/wtmp' 
 
-w /var/run/wtmp -p wa -k logins 
 
If the command does not return a line matching the example or the line is commented out, this is a finding. 
 
Note: The \"-k\" allows for specifying an arbitrary identifier, and the string after it does not need to match the example output above.

DISA STIG REMEDIATION FIX TEXT:
Configure the audit system to generate audit events showing start and stop times for user access via the \"/var/run/wtmp\" file. 
 
Add or update the following rules in the \"/etc/audit/rules.d/stig.rules\" file: 
 
-w /var/run/wtmp -p wa -k logins 
  
To reload the rules file, issue the following command: 
 
$ sudo augenrules --load
MANUAL_EOF
}

V_238316_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238316_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238316."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238316_verify() {
    V_238316_check
}
