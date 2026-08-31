#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238321 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must have a crontab script running weekly to offload audit events of standalone systems.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238321_meta() {
    cat <<META_EOF
ID=V-238321
TITLE=The Ubuntu operating system must have a crontab script running weekly to offload audit events of standalone systems.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Information stored in one location is vulnerable to accidental or incidental deletion or alteration. 
 
Offloading is a common process in information systems with limited audit storage capacity.false
META_EOF
}

V_238321_applicable() {
    return 0
}

V_238321_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Note: If this is an interconnected system, this is Not Applicable. 
 
Verify there is a script that offloads audit data and that script runs weekly. 
 
Check if there is a script in the \"/etc/cron.weekly\" directory that offloads audit data: 
 
# sudo ls /etc/cron.weekly 
 
audit-offload 
 
Check if the script inside the file does offloading of audit logs to external media. 
 
If the script file does not exist or does not offload audit logs, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Create a script that offloads audit logs to external media and runs weekly. 
 
The script must be located in the \"/etc/cron.weekly\" directory.
MANUAL_EOF
}

V_238321_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238321_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238321."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238321_verify() {
    V_238321_check
}
