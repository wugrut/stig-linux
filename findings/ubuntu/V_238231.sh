#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238231 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must accept Personal Identity Verification (PIV) credentials.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238231_meta() {
    cat <<META_EOF
ID=V-238231
TITLE=The Ubuntu operating system must accept Personal Identity Verification (PIV) credentials.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=The use of PIV credentials facilitates standardization and reduces the risk of unauthorized access. 
 
DoD has mandated the use of the CAC to support identity management and personal authentication for systems covered under Homeland Security Presidential Directive (HSPD) 12, as well as making the CAC a primary component of layered protection for national security systems.false
META_EOF
}

V_238231_applicable() {
    return 0
}

V_238231_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system accepts PIV credentials. 
 
Verify the \"opensc-pcks11\" package is installed on the system with the following command: 
 
$ dpkg -l | grep opensc-pkcs11 
 
ii  opensc-pkcs11:amd64        0.15.0-1Ubuntu1    amd64        Smart card utilities with support for PKCS#15 compatible cards 
 
If the \"opensc-pcks11\" package is not installed, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to accept PIV credentials. 
 
Install the \"opensc-pkcs11\" package using the following command: 
 
$ sudo apt-get install opensc-pkcs11
MANUAL_EOF
}

V_238231_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238231_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238231."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238231_verify() {
    V_238231_check
}
