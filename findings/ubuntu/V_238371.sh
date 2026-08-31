#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238371 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must use a file integrity tool to verify correct operation of all security functions.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238371_meta() {
    cat <<META_EOF
ID=V-238371
TITLE=The Ubuntu operating system must use a file integrity tool to verify correct operation of all security functions.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Without verification of the security functions, security functions may not operate correctly and the failure may go unnoticed. Security function is defined as the hardware, software, and/or firmware of the information system responsible for enforcing the system security policy and supporting the isolation of code and data on which the protection is based. Security functionality includes, but is not limited to, establishing system accounts, configuring access authorizations (i.e., permissions, privileges), setting events to be audited, and setting intrusion detection parameters. 
 
This requirement applies to the Ubuntu operating system performing security function verification/testing and/or systems and environments that require this functionality.false
META_EOF
}

V_238371_applicable() {
    return 0
}

V_238371_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that Advanced Intrusion Detection Environment (AIDE) is installed and verifies the correct operation of all security functions. 
 
Check that the AIDE package is installed with the following command: 
 
$ sudo dpkg -l | grep aide 
ii  aide   0.16.1-1build2  amd64    Advanced Intrusion Detection Environment - static binary 
  
If AIDE is not installed, ask the System Administrator how file integrity checks are performed on the system.  
 
If no application is installed to perform integrity checks, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Install the AIDE package by running the following command: 
 
$ sudo apt-get install aide
MANUAL_EOF
}

V_238371_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238371_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238371."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238371_verify() {
    V_238371_check
}
