#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238248 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must be configured so that the audit log directory is not write-accessible by unauthorized users.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238248_meta() {
    cat <<META_EOF
ID=V-238248
TITLE=The Ubuntu operating system must be configured so that the audit log directory is not write-accessible by unauthorized users.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=If audit information were to become compromised, then forensic analysis and discovery of the true source of potentially malicious system activity is impossible to achieve. 
 
To ensure the veracity of audit information, the operating system must protect audit information from unauthorized deletion. This requirement can be achieved through multiple methods, which will depend upon system architecture and design. 
 
Audit information includes all information (e.g., audit records, audit settings, audit reports) needed to successfully audit information system activity.false
META_EOF
}

V_238248_applicable() {
    return 0
}

V_238248_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that the audit log directory has a mode of \"0750\" or less permissive. 
 
Determine where the audit logs are stored with the following command: 
 
$ sudo grep -iw ^log_file /etc/audit/auditd.conf 
log_file = /var/log/audit/audit.log 
 
Using the path of the directory containing the audit logs, determine if the directory has a mode of \"0750\" or less by using the following command: 
 
$ sudo stat -c \"%n %a\" /var/log/audit /var/log/audit/* 
/var/log/audit 750 
/var/log/audit/audit.log 600 
 
If the audit log directory has a mode more permissive than \"0750\", this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the audit log directory to have a mode of \"0750\" or less permissive. 
 
Determine where the audit logs are stored with the following command: 
 
$ sudo grep -iw ^log_file /etc/audit/auditd.conf 
log_file = /var/log/audit/audit.log 
 
Using the path of the directory containing the audit logs, configure the audit log directory to have a mode of \"0750\" or less permissive by 
 using the following command: 
 
$ sudo chmod -R  g-w,o-rwx /var/log/audit
MANUAL_EOF
}

V_238248_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238248_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238248."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238248_verify() {
    V_238248_check
}
