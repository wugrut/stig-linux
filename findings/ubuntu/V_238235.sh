#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238235 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must automatically lock an account until the locked account is released by an administrator when three unsuccessful logon attempts have been made.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238235_meta() {
    cat <<META_EOF
ID=V-238235
TITLE=The Ubuntu operating system must automatically lock an account until the locked account is released by an administrator when three unsuccessful logon attempts have been made.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=By limiting the number of failed logon attempts, the risk of unauthorized system access via user password guessing, otherwise known as brute-forcing, is reduced. Limits are imposed by locking the account.

Satisfies: SRG-OS-000329-GPOS-00128, SRG-OS-000021-GPOS-00005false
META_EOF
}

V_238235_applicable() {
    return 0
}

V_238235_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that the Ubuntu operating system utilizes the \"pam_faillock\" module with the following command:
$ grep faillock /etc/pam.d/common-auth 

auth     [default=die]  pam_faillock.so authfail
auth     sufficient     pam_faillock.so authsucc

If the pam_faillock.so module is not present in the \"/etc/pam.d/common-auth\" file, this is a finding.

Verify the pam_faillock module is configured to use the following options:
$ sudo egrep 'silent|audit|deny|fail_interval| unlock_time' /etc/security/faillock.conf

audit
silent
deny = 3
fail_interval = 900
unlock_time = 0

If the \"silent\" keyword is missing or commented out, this is a finding.
If the \"audit\" keyword is missing or commented out, this is a finding.
If the \"deny\" keyword is missing, commented out, or set to a value greater than 3, this is a finding.
If the \"fail_interval\" keyword is missing, commented out, or set to a value greater than 900, this is a finding.
If the \"unlock_time\" keyword is missing, commented out, or not set to 0, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to utilize the \"pam_faillock\" module. 

Edit the /etc/pam.d/common-auth file. 

Add the following lines below the \"auth\" definition for pam_unix.so:
auth     [default=die]  pam_faillock.so authfail
auth     sufficient     pam_faillock.so authsucc

Configure the \"pam_faillock\" module to use the following options:

Edit the /etc/security/faillock.conf file and add/update the following keywords and values:
audit
silent
deny = 3
fail_interval = 900
unlock_time = 0
MANUAL_EOF
}

V_238235_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238235_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238235."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238235_verify() {
    V_238235_check
}
