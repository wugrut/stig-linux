#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238326 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must not have the telnet package installed.
# Severity: HIGH
# Target OS: ubuntu20
# ==============================================================================

V_238326_meta() {
    cat <<META_EOF
ID=V-238326
TITLE=The Ubuntu operating system must not have the telnet package installed.
SEVERITY=HIGH
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Passwords need to be protected at all times, and encryption is the standard method for protecting passwords. If passwords are not encrypted, they can be plainly read (i.e., clear text) and easily compromised.false
META_EOF
}

V_238326_applicable() {
    return 0
}

V_238326_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that the telnet package is not installed on the Ubuntu operating system by running the following command: 
 
$ dpkg -l | grep telnetd 
 
If the package is installed, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Remove the telnet package from the Ubuntu operating system by running the following command: 
 
$ sudo apt-get remove telnetd
MANUAL_EOF
}

V_238326_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238326_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238326."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238326_verify() {
    V_238326_check
}
