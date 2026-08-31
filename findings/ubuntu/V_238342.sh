#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238342 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must configure /var/log/syslog file to be owned by syslog.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238342_meta() {
    cat <<META_EOF
ID=V-238342
TITLE=The Ubuntu operating system must configure /var/log/syslog file to be owned by syslog.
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

V_238342_applicable() {
    return 0
}

V_238342_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that the Ubuntu operating system configures the \"/var/log/syslog\" file to be owned by syslog with the following command: 
 
$ sudo stat -c \"%n %U\" /var/log/syslog 
/var/log/syslog syslog 
 
If the \"/var/log/syslog\" file is not owned by syslog, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to have syslog own the \"/var/log/syslog\" file by running the following command: 
 
$ sudo chown syslog /var/log/syslog
MANUAL_EOF
}

V_238342_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238342_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238342."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238342_verify() {
    V_238342_check
}
