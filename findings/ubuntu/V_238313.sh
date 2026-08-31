#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238313 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must generate audit records for any successful/unsuccessful use of renameat system call.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238313_meta() {
    cat <<META_EOF
ID=V-238313
TITLE=The Ubuntu operating system must generate audit records for any successful/unsuccessful use of renameat system call.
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

V_238313_applicable() {
    return 0
}

V_238313_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system generates audit records for any successful/unsuccessful use of renameat system call. 
 
Check the currently configured audit rules with the following command: 
 
$ sudo auditctl -l | grep renameat 
 
-a always,exit -F arch=b64  -S renameat -F auid>=1000 -F auid!=-1 -k delete 
-a always,exit -F arch=b32 -S renameat -F auid>=1000 -F auid!=-1 -k delete 
 
If the command does not return lines that match the example or the lines are commented out, this is a finding. 
 
Notes: 
- For 32-bit architectures, only the 32-bit specific output lines from the commands are required. 
- The \"-k\" allows for specifying an arbitrary identifier, and the string after it does not need to match the example output above.

DISA STIG REMEDIATION FIX TEXT:
Configure the audit system to generate audit events for any successful/unsuccessful use of the renameat system call. 
 
Add or update the following rules in the \"/etc/audit/rules.d/stig.rules\" file: 
 
-a always,exit -F arch=b64 -S renameat -Fauid>=1000 -F auid!=4294967295 -k delete 
-a always,exit -F arch=b32 -S renameat -F auid>=1000 -F auid!=4294967295 -k delete 
 
Notes: For 32-bit architectures, only the 32-bit specific entries are required.  
 
To reload the rules file, issue the following command: 
 
$ sudo augenrules --load
MANUAL_EOF
}

V_238313_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238313_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238313."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238313_verify() {
    V_238313_check
}
