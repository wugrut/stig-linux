#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238329 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must prevent direct login into the root account.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238329_meta() {
    cat <<META_EOF
ID=V-238329
TITLE=The Ubuntu operating system must prevent direct login into the root account.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=To assure individual accountability and prevent unauthorized access, organizational users must be individually identified and authenticated. 
 
A group authenticator is a generic account used by multiple individuals. Use of a group authenticator alone does not uniquely identify individual users. Examples of the group authenticator is the UNIX OS \"root\" user account, the Windows \"Administrator\" account, the \"sa\" account, or a \"helpdesk\" account. 
 
For example, the UNIX and Windows operating systems offer a 'switch user' capability allowing users to authenticate with their individual credentials and, when needed, 'switch' to the administrator role. This method provides for unique individual authentication prior to using a group authenticator. 
 
Users (and any processes acting on behalf of users) need to be uniquely identified and authenticated for all accesses other than those accesses explicitly identified and documented by the organization, which outlines specific user actions that can be performed on the operating system without identification or authentication. 
 
Requiring individuals to be authenticated with an individual authenticator prior to using a group authenticator allows for traceability of actions, as well as adding an additional level of protection of the actions that can be taken with group account knowledge.false
META_EOF
}

V_238329_applicable() {
    return 0
}

V_238329_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system prevents direct logins to the root account with the following command: 
 
$ sudo passwd -S root 
 
root L 04/23/2020 0 99999 7 -1 
 
If the output does not contain \"L\" in the second field to indicate the account is locked, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to prevent direct logins to the root account by performing the following operations: 
 
$ sudo passwd -l root
MANUAL_EOF
}

V_238329_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238329_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238329."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238329_verify() {
    V_238329_check
}
