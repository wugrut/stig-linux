#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238244 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must shut down by default upon audit failure (unless availability is an overriding concern).
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238244_meta() {
    cat <<META_EOF
ID=V-238244
TITLE=The Ubuntu operating system must shut down by default upon audit failure (unless availability is an overriding concern).
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=It is critical that when the operating system is at risk of failing to process audit logs as required, it takes action to mitigate the failure. Audit processing failures include: software/hardware errors; failures in the audit capturing mechanisms; and audit storage capacity being reached or exceeded. Responses to audit failure depend upon the nature of the failure mode. 
 
When availability is an overriding concern, other approved actions in response to an audit failure are as follows:  
 
1) If the failure was caused by the lack of audit record storage capacity, the operating system must continue generating audit records if possible (automatically restarting the audit service if necessary), overwriting the oldest audit records in a first-in-first-out manner. 
 
2) If audit records are sent to a centralized collection server and communication with this server is lost or the server fails, the operating system must queue audit records locally until communication is restored or until the audit records are retrieved manually. Upon restoration of the connection to the centralized collection server, action should be taken to synchronize the local audit data with the collection server.false
META_EOF
}

V_238244_applicable() {
    return 0
}

V_238244_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system takes the appropriate action when the audit storage volume is full with the following command: 
 
$ sudo grep '^disk_full_action' /etc/audit/auditd.conf 
 
disk_full_action = HALT 
 
If the value of the \"disk_full_action\" option is not \"SYSLOG\", \"SINGLE\", or \"HALT\", or the line is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to shut down by default upon audit failure (unless availability is an overriding concern). 
 
Add or update the following line (depending on configuration, \"disk_full_action\" can be set to \"SYSLOG\", \"HALT\" or \"SINGLE\") in \"/etc/audit/auditd.conf\" file: 
 
disk_full_action = HALT 
 
Restart the \"auditd\" service so the changes take effect: 
 
$ sudo systemctl restart auditd.service
MANUAL_EOF
}

V_238244_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238244_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238244."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238244_verify() {
    V_238244_check
}
