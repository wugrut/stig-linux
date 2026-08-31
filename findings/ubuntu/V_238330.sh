#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238330 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must disable account identifiers (individuals, groups, roles, and devices) after 35 days of inactivity.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238330_meta() {
    cat <<META_EOF
ID=V-238330
TITLE=The Ubuntu operating system must disable account identifiers (individuals, groups, roles, and devices) after 35 days of inactivity.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Inactive identifiers pose a risk to systems and applications because attackers may exploit an inactive identifier and potentially obtain undetected access to the system. Owners of inactive accounts will not notice if unauthorized access to their user account has been obtained. 
 
Operating systems need to track periods of inactivity and disable application identifiers after 35 days of inactivity.false
META_EOF
}

V_238330_applicable() {
    return 0
}

V_238330_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the account identifiers (individuals, groups, roles, and devices) are disabled after 35 days of inactivity with the following command: 
 
Check the account inactivity value by performing the following command: 
 
$ sudo grep INACTIVE /etc/default/useradd 
 
INACTIVE=35 
 
If \"INACTIVE\" is not set to a value 0<[VALUE]<=35, or is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to disable account identifiers after 35 days of inactivity after the password expiration.  
 
Run the following command to change the configuration for adduser: 
 
$ sudo useradd -D -f 35 
 
Note: DoD recommendation is 35 days, but a lower value is acceptable. The value \"0\" will disable the account immediately after the password expires.
MANUAL_EOF
}

V_238330_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238330_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238330."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238330_verify() {
    V_238330_check
}
