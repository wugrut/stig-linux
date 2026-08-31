#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238315 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must generate audit records for the /var/log/wtmp file.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238315_meta() {
    cat <<META_EOF
ID=V-238315
TITLE=The Ubuntu operating system must generate audit records for the /var/log/wtmp file.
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

V_238315_applicable() {
    return 0
}

V_238315_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system generates audit records showing start and stop times for user access to the system via the \"/var/log/wtmp\" file. 
 
Check the currently configured audit rules with the following command: 
 
$ sudo auditctl -l | grep '/var/log/wtmp' 
 
-w /var/log/wtmp -p wa -k logins 
 
If the command does not return a line matching the example or the line is commented out, this is a finding. 
 
Note: The \"-k\" allows for specifying an arbitrary identifier, and the string after it does not need to match the example output above.

DISA STIG REMEDIATION FIX TEXT:
Configure the audit system to generate audit events showing start and stop times for user access via the \"/var/log/wtmp\" file. 
 
Add or update the following rules in the \"/etc/audit/rules.d/stig.rules\" file: 
 
-w /var/log/wtmp -p wa -k logins 
  
To reload the rules file, issue the following command: 
 
$ sudo augenrules --load
MANUAL_EOF
}

V_238315_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238315_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238315."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238315_verify() {
    V_238315_check
}
