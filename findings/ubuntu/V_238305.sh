#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238305 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must allocate audit record storage capacity to store at least one weeks' worth of audit records, when audit records are not immediately sent to a central audit record storage facility.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238305_meta() {
    cat <<META_EOF
ID=V-238305
TITLE=The Ubuntu operating system must allocate audit record storage capacity to store at least one weeks' worth of audit records, when audit records are not immediately sent to a central audit record storage facility.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=In order to ensure operating systems have a sufficient storage capacity in which to write the audit logs, operating systems need to be able to allocate audit record storage capacity. 
 
The task of allocating audit record storage capacity is usually performed during initial installation of the operating system.false
META_EOF
}

V_238305_applicable() {
    return 0
}

V_238305_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system allocates audit record storage capacity to store at least one week's worth of audit records when audit records are not immediately sent to a central audit record storage facility. 
 
Determine which partition the audit records are being written to with the following command: 
 
$ sudo grep ^log_file /etc/audit/auditd.conf 
log_file = /var/log/audit/audit.log 
 
Check the size of the partition that audit records are written to (with the example being \"/var/log/audit/\") with the following command: 
 
$ sudo df â€“h /var/log/audit/ 
/dev/sda2 24G 10.4G 13.6G 43% /var/log/audit 
 
If the audit records are not written to a partition made specifically for audit records (\"/var/log/audit\" is a separate partition), determine the amount of space being used by other files in the partition with the following command: 
 
$ sudo du â€“sh [audit_partition] 
1.8G /var/log/audit 
 
Note: The partition size needed to capture a week's worth of audit records is based on the activity level of the system and the total storage capacity available. In normal circumstances, 10.0 GB of storage space for audit records will be sufficient. 
 
If the audit record partition is not allocated for sufficient storage capacity, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Allocate enough storage capacity for at least one week's worth of audit records when audit records are not immediately sent to a central audit record storage facility. 
 
If audit records are stored on a partition made specifically for audit records, use the \"parted\" program to resize the partition with sufficient space to contain one week's worth of audit records. 
 
If audit records are not stored on a partition made specifically for audit records, a new partition with sufficient amount of space will need be to be created. 
 
Set the auditd server to point to the mount point where the audit records must be located: 
 
$ sudo sed -i -E 's@^(log_file\s*=\s*).*@\1 /audit.log@' /etc/audit/auditd.conf 
 
where  is the aforementioned mount point.
MANUAL_EOF
}

V_238305_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238305_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238305."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238305_verify() {
    V_238305_check
}
