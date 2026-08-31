#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238338 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must configure the /var/log directory to be group-owned by syslog.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238338_meta() {
    cat <<META_EOF
ID=V-238338
TITLE=The Ubuntu operating system must configure the /var/log directory to be group-owned by syslog.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Only authorized personnel should be aware of errors and the details of the errors. Error messages are an indicator of an organization's operational state or can identify the operating system or platform. Additionally, Personally Identifiable Information (PII) and operational information must not be revealed through error messages to unauthorized personnel or their designated representatives. 
 
The structure and content of error messages must be carefully considered by the organization and development team. The extent to which the information system is able to identify and handle error conditions is guided by organizational policy and operational requirements.false
META_EOF
}

V_238338_applicable() {
    return 0
}

V_238338_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that the Ubuntu operating system configures the \"/var/log\" directory to be group-owned by syslog with the following command: 
 
$ sudo stat -c \"%n %G\" /var/log 
/var/log syslog 
 
If the \"/var/log\" directory is not group-owned by syslog, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to have syslog group-own the \"/var/log\" directory by running the following command: 
 
$ sudo chgrp syslog /var/log
MANUAL_EOF
}

V_238338_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238338_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238338."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238338_verify() {
    V_238338_check
}
