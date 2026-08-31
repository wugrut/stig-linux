#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238230 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must implement multifactor authentication for remote access to privileged accounts in such a way that one of the factors is provided by a device separate from the system gaining access.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238230_meta() {
    cat <<META_EOF
ID=V-238230
TITLE=The Ubuntu operating system must implement multifactor authentication for remote access to privileged accounts in such a way that one of the factors is provided by a device separate from the system gaining access.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Using an authentication device, such as a CAC or token that is separate from the information system, ensures that even if the information system is compromised, that compromise will not affect credentials stored on the authentication device. 
 
Multifactor solutions that require devices separate from information systems gaining access include, for example, hardware tokens providing time-based or challenge-response authenticators and smart cards such as the U.S. Government Personal Identity Verification card and the DoD Common Access Card. 
 
A privileged account is defined as an information system account with authorizations of a privileged user. 
 
Remote access is access to DoD nonpublic information systems by an authorized user (or an information system) communicating through an external, non-organization-controlled network. Remote access methods include, for example, dial-up, broadband, and wireless. 
 
This requirement only applies to components where this is specific to the function of the device or has the concept of an organizational user (e.g., VPN, proxy capability). This does not apply to authentication for the purpose of configuring the device itself (management).false
META_EOF
}

V_238230_applicable() {
    return 0
}

V_238230_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system has the packages required for multifactor authentication installed with the following commands: 
 
$ dpkg -l | grep libpam-pkcs11 
 
ii  libpam-pkcs11    0.6.8-4    amd64    Fully featured PAM module for using PKCS#11 smart cards 
 
If the \"libpam-pkcs11\" package is not installed, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to implement multifactor authentication by installing the required packages. 
 
Install the \"libpam-pkcs11\" package on the system with the following command: 
 
$ sudo apt install libpam-pkcs11
MANUAL_EOF
}

V_238230_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238230_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238230."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238230_verify() {
    V_238230_check
}
