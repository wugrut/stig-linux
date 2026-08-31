#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238243 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must alert the ISSO and SA (at a minimum) in the event of an audit processing failure.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238243_meta() {
    cat <<META_EOF
ID=V-238243
TITLE=The Ubuntu operating system must alert the ISSO and SA (at a minimum) in the event of an audit processing failure.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=It is critical for the appropriate personnel to be aware if a system is at risk of failing to process audit logs as required. Without this notification, the security personnel may be unaware of an impending failure of the audit capability, and system operation may be adversely affected. 
 
Audit processing failures include software/hardware errors, failures in the audit capturing mechanisms, and audit storage capacity being reached or exceeded. 
 
This requirement applies to each audit data storage repository (i.e., distinct information system component where audit records are stored), the centralized audit storage capacity of organizations (i.e., all audit data storage repositories combined), or both.false
META_EOF
}

V_238243_applicable() {
    return 0
}

V_238243_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that the SA and ISSO (at a minimum) are notified in the event of an audit processing failure with the following command: 
 
$ sudo grep '^action_mail_acct = root' /etc/audit/auditd.conf 
 
action_mail_acct =  
 
If the value of the \"action_mail_acct\" keyword is not set to an accounts for security personnel, the \"action_mail_acct\" keyword is missing, or the returned line is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure \"auditd\" service to notify the SA and ISSO in the event of an audit processing failure.  
 
Edit the following line in \"/etc/audit/auditd.conf\" to ensure administrators are notified via email for those situations: 
 
action_mail_acct =  
 
Note: Change \"administrator_account\" to an account for security personnel. 
 
Restart the \"auditd\" service so the changes take effect: 
 
$ sudo systemctl restart auditd.service
MANUAL_EOF
}

V_238243_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238243_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238243."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238243_verify() {
    V_238243_check
}
