#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238276 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must generate audit records for successful/unsuccessful uses of the open_by_handle_at system call.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238276_meta() {
    cat <<META_EOF
ID=V-238276
TITLE=The Ubuntu operating system must generate audit records for successful/unsuccessful uses of the open_by_handle_at system call.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Without generating audit records that are specific to the security and mission needs of the organization, it would be difficult to establish, correlate, and investigate the events relating to an incident or identify those responsible for one. 
 
Audit records can be generated from various components within the information system (e.g., module or policy filter).

Satisfies: SRG-OS-000064-GPOS-00033, SRG-OS-000474-GPOS-00219false
META_EOF
}

V_238276_applicable() {
    return 0
}

V_238276_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system generates an audit record upon unsuccessful attempts to use the \"open_by_handle_at\" system call. 
 
Check the  configured audit rules with the following command: 
 
$ sudo auditctl -l | grep open_by_handle_at 
 
-a always,exit -F arch=b32 -S open_by_handle_at -F exit=-EPERM -F auid>=1000 -F auid!=-1 -k perm_access 
-a always,exit -F arch=b32 -S open_by_handle_at -F exit=-EACCES -F auid>=1000 -F auid!=-1 -k perm_access 
-a always,exit -F arch=b64 -S open_by_handle_at -F exit=-EPERM -F auid>=1000 -F auid!=-1 -k perm_access 
-a always,exit -F arch=b64 -S open_by_handle_at -F exit=-EACCES -F auid>=1000 -F auid!=-1 -k perm_access 
 
If the command does not return lines that match the example or the lines are commented out, this is a finding. 
 
Notes: 
- For 32-bit architectures, only the 32-bit specific output lines from the commands are required. 
- The \"-k\" allows for specifying an arbitrary identifier, and the string after it does not need to match the example output above.

DISA STIG REMEDIATION FIX TEXT:
Configure the audit system to generate an audit event for any unsuccessful use of the \"open_by_handle_at\" system call.  
 
Add or update the following rules in the \"/etc/audit/rules.d/stig.rules\" file: 
 
-a always,exit -F arch=b32 -S open_by_handle_at -F exit=-EPERM -F auid>=1000 -F auid!=4294967295 -k perm_access 
-a always,exit -F arch=b32 -S open_by_handle_at -F exit=-EACCES -F auid>=1000 -F auid!=4294967295 -k perm_access 
-a always,exit -F arch=b64 -S open_by_handle_at -F exit=-EPERM -F auid>=1000 -F auid!=4294967295 -k perm_access 
-a always,exit -F arch=b64 -S open_by_handle_at -F exit=-EACCES -F auid>=1000 -F auid!=4294967295 -k perm_access 
 
Notes: For 32-bit architectures, only the 32-bit specific entries are required.  
 
To reload the rules file, issue the following command: 
 
$ sudo augenrules --load
MANUAL_EOF
}

V_238276_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238276_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238276."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238276_verify() {
    V_238276_check
}
