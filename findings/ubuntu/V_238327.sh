#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238327 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must not have the rsh-server package installed.
# Severity: HIGH
# Target OS: ubuntu20
# ==============================================================================

V_238327_meta() {
    cat <<META_EOF
ID=V-238327
TITLE=The Ubuntu operating system must not have the rsh-server package installed.
SEVERITY=HIGH
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=It is detrimental for operating systems to provide, or install by default, functionality exceeding requirements or mission objectives. These unnecessary capabilities or services are often overlooked and therefore may remain unsecured. They increase the risk to the platform by providing additional attack vectors. 
 
Operating systems are capable of providing a wide variety of functions and services. Some of the functions and services, provided by default, may not be necessary to support essential organizational operations (e.g., key missions, functions). 
 
Examples of non-essential capabilities include, but are not limited to, games, software packages, tools, and demonstration software, not related to requirements or providing a wide array of functionality not required for every mission, but which cannot be disabled.false
META_EOF
}

V_238327_applicable() {
    return 0
}

V_238327_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the rsh-server package is installed with the following command: 
 
$ dpkg -l | grep rsh-server 
 
If the rsh-server package is installed, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to disable non-essential capabilities by removing the rsh-server package from the system with the following command: 
 
$ sudo apt-get remove rsh-server
MANUAL_EOF
}

V_238327_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238327_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238327."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238327_verify() {
    V_238327_check
}
