#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238196 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must provision temporary user accounts with an expiration time of 72 hours or less.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238196_meta() {
    cat <<META_EOF
ID=V-238196
TITLE=The Ubuntu operating system must provision temporary user accounts with an expiration time of 72 hours or less.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=If temporary user accounts remain active when no longer needed or for an excessive period, these accounts may be used to gain unauthorized access. To mitigate this risk, automated termination of all temporary accounts must be set upon account creation. 
 
Temporary accounts are established as part of normal account activation procedures when there is a need for short-term accounts without the demand for immediacy in account activation. 
 
If temporary accounts are used, the operating system must be configured to automatically terminate these types of accounts after a DoD-defined time period of 72 hours. 
 
To address access requirements, many operating systems may be integrated with enterprise-level authentication/access mechanisms that meet or exceed access control policy requirements.false
META_EOF
}

V_238196_applicable() {
    return 0
}

V_238196_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that the Ubuntu operating system expires temporary user accounts within 72 hours or less. 
 
For every existing temporary account, run the following command to obtain its account expiration information: 
 
$ sudo chage -l system_account_name | grep expires 
 
Password expires : Aug 07, 2019 
Account expires : Aug 07, 2019 
 
Verify that each of these accounts has an expiration date set within 72 hours of account creation. 
 
If any temporary account does not expire within 72 hours of that account's creation, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
If a temporary account must be created, configure the system to terminate the account after a 72-hour time period with the following command to set an expiration date on it.  
 
Substitute \"system_account_name\" with the account to be created. 
 
$ sudo chage -E $(date -d \"+3 days\" +%F) system_account_name
MANUAL_EOF
}

V_238196_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238196_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238196."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238196_verify() {
    V_238196_check
}
