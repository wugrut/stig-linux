#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238331 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must automatically remove or disable emergency accounts after 72 hours.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238331_meta() {
    cat <<META_EOF
ID=V-238331
TITLE=The Ubuntu operating system must automatically remove or disable emergency accounts after 72 hours.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Emergency accounts are different from infrequently used accounts (i.e., local logon accounts used by the organization's System Administrator
s when network or normal logon/access is not available). Infrequently used accounts are not subject to automatic termination dates.  Emergency accounts are accounts created in response to crisis situations, usually for use by maintenance personnel. The automatic expiration or disabling time period may be extended as needed until the crisis is resolved; however, it must not be extended indefinitely. A permanent account should be established for privileged users who need long-term maintenance accounts.false
META_EOF
}

V_238331_applicable() {
    return 0
}

V_238331_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system expires emergency  accounts within 72 hours or less. 

For every emergency account, run the following command to obtain its account expiration information: 
 
$ sudo chage -l account_name | grep expires 
 
Password expires                                        : Aug 07, 2019 
Account expires                                           : Aug 07, 2019 
 
Verify each of these accounts has an expiration date set within 72 hours of account creation. 
 
If any of these accounts do not expire within 72 hours of that account's creation, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
If an emergency account must be created, configure the system to terminate the account after a 72-hour time period with the following command to set an expiration date on it. Substitute \"account_name\" with the account to be created. 
 
$ sudo chage -E $(date -d \"+3 days\" +%F) account_name
MANUAL_EOF
}

V_238331_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238331_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238331."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238331_verify() {
    V_238331_check
}
