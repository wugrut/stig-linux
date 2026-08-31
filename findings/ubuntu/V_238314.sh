#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238314 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must generate audit records when loading dynamic kernel modules.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238314_meta() {
    cat <<META_EOF
ID=V-238314
TITLE=The Ubuntu operating system must generate audit records when loading dynamic kernel modules.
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

V_238314_applicable() {
    return 0
}

V_238314_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system generates an audit record when loading dynamic kernel modules. 

Check the currently configured audit rules with the following command: 
$ sudo auditctl -l | grep -init_module 

always,exit -F arch=b32 -S init_module -k modules 
always,exit -F arch=b64 -S init_module -k modules 

If the command does not return lines that matches the example or the lines are commented out, this is a finding.

Notes: 
- For 32-bit architectures, only the 32-bit specific output lines from the commands are required.
- The \"-k\" allows for specifying an arbitrary identifier, and the string after it does not need to match the example output above.

DISA STIG REMEDIATION FIX TEXT:
Configure the audit system to generate audit events when loading dynamic kernel modules. 

Add or update the following rules in the \"/etc/audit/rules.d/stig.rules\" file: 
always,exit -F arch=b32 -S init_module -k modules 
always,exit -F arch=b64 -S init_module-k modules 

Notes: For 32-bit architectures, only the 32-bit specific entries are required.

To reload the rules file, issue the following command: 
$ sudo augenrules --load
MANUAL_EOF
}

V_238314_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238314_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238314."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238314_verify() {
    V_238314_check
}
