#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238318 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must generate audit records when successful/unsuccessful attempts to use modprobe command.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238318_meta() {
    cat <<META_EOF
ID=V-238318
TITLE=The Ubuntu operating system must generate audit records when successful/unsuccessful attempts to use modprobe command.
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

V_238318_applicable() {
    return 0
}

V_238318_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify if the Ubuntu operating system is configured to audit the execution of the module management program \"modprobe\" by running the following command: 
 
$ sudo auditctl -l | grep \"/sbin/modprobe\" 
 
-w /sbin/modprobe -p x -k modules 
 
If the command does not return a line, or the line is commented out, this is a finding. 
 
Note: The \"-k\" allows for specifying an arbitrary identifier, and the string after it does not need to match the example output above.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to audit the execution of the module management program \"modprobe\". 
 
Add or update the following rule in the \"/etc/audit/rules.d/stig.rules\" file: 
 
-w /sbin/modprobe -p x -k modules 
  
To reload the rules file, issue the following command: 
 
$ sudo augenrules --load
MANUAL_EOF
}

V_238318_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238318_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238318."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238318_verify() {
    V_238318_check
}
