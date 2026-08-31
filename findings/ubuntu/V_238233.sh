#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238233 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system for PKI-based authentication, must implement a local cache of revocation data in case of the inability to access revocation information via the network.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238233_meta() {
    cat <<META_EOF
ID=V-238233
TITLE=The Ubuntu operating system for PKI-based authentication, must implement a local cache of revocation data in case of the inability to access revocation information via the network.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Without configuring a local cache of revocation data, there is the potential to allow access to users who are no longer authorized (users with revoked certificates).false
META_EOF
}

V_238233_applicable() {
    return 0
}

V_238233_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system, for PKI-based authentication, uses local revocation data when unable to access it from the network.  
 
Verify that \"crl_offline\" or \"crl_auto\" is part of the \"cert_policy\" definition in \"/etc/pam_pkcs11/pam_pkcs11.conf\" using the following command: 
 
# sudo grep cert_policy /etc/pam_pkcs11/pam_pkcs11.conf | grep  -E -- 'crl_auto|crl_offline' 
 
cert_policy = ca,signature,ocsp_on,crl_auto; 
 
If \"cert_policy\" is not set to include \"crl_auto\" or \"crl_offline\", this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system, for PKI-based authentication, to use local revocation data when unable to access the network to obtain it remotely. 
 
Add or update the \"cert_policy\" option in \"/etc/pam/_pkcs11/pam_pkcs11.conf\" to include \"crl_auto\" or \"crl_offline\". 
 
cert_policy = ca,signature,ocsp_on, crl_auto; 
 
If the system is missing an \"/etc/pam_pkcs11/\" directory and an \"/etc/pam_pkcs11/pam_pkcs11.conf\", find an example to copy into place and modify accordingly at \"/usr/share/doc/libpam-pkcs11/examples/pam_pkcs11.conf.example.gz\".
MANUAL_EOF
}

V_238233_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238233_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238233."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238233_verify() {
    V_238233_check
}
