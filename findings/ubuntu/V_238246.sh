#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238246 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must be configured to permit only authorized users ownership of the audit log files.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238246_meta() {
    cat <<META_EOF
ID=V-238246
TITLE=The Ubuntu operating system must be configured to permit only authorized users ownership of the audit log files.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Unauthorized disclosure of audit records can reveal system and configuration data to attackers, thus compromising its confidentiality. 
 
Audit information includes all information (e.g., audit records, audit settings, audit reports) needed to successfully audit operating system activity.

Satisfies: SRG-OS-000057-GPOS-00027, SRG-OS-000058-GPOS-00028, SRG-OS-000059-GPOS-00029false
META_EOF
}

V_238246_applicable() {
    return 0
}

V_238246_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the audit log files are owned by \"root\" account. 
 
Determine where the audit logs are stored with the following command: 
 
$ sudo grep -iw log_file /etc/audit/auditd.conf 
log_file = /var/log/audit/audit.log 
 
Using the path of the directory containing the audit logs, determine if the audit log files are owned by the \"root\" user by using the following command: 
 
$ sudo stat -c \"%n %U\" /var/log/audit/* 
/var/log/audit/audit.log root 
 
If the audit log files are owned by an user other than \"root\", this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the audit log directory and its underlying files to be owned by \"root\" user. 
 
Determine where the audit logs are stored with the following command: 
 
$ sudo grep -iw log_file /etc/audit/auditd.conf 
log_file = /var/log/audit/audit.log 
 
Using the path of the directory containing the audit logs, configure the audit log files to be owned by \"root\" user by using the following command: 
 
$ sudo chown root /var/log/audit/*
MANUAL_EOF
}

V_238246_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238246_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238246."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238246_verify() {
    V_238246_check
}
