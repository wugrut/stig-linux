#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238232 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must electronically verify Personal Identity Verification (PIV) credentials.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238232_meta() {
    cat <<META_EOF
ID=V-238232
TITLE=The Ubuntu operating system must electronically verify Personal Identity Verification (PIV) credentials.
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

V_238232_applicable() {
    return 0
}

V_238232_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system electronically verifies PIV credentials. 
 
Verify that certificate status checking for multifactor authentication is implemented with the following command: 
 
$ sudo grep use_pkcs11_module /etc/pam_pkcs11/pam_pkcs11.conf | awk '/pkcs11_module opensc {/,/}/' /etc/pam_pkcs11/pam_pkcs11.conf | grep cert_policy | grep ocsp_on 
 
cert_policy = ca,signature,ocsp_on; 
 
If \"cert_policy\" is not set to \"ocsp_on\", or the line is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to do certificate status checking for multifactor authentication. 
 
Modify all of the \"cert_policy\" lines in \"/etc/pam_pkcs11/pam_pkcs11.conf\" to include \"ocsp_on\".
MANUAL_EOF
}

V_238232_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238232_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238232."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238232_verify() {
    V_238232_check
}
