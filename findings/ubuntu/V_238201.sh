#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238201 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must map the authenticated identity to the user or group account for PKI-based authentication.
# Severity: HIGH
# Target OS: ubuntu20
# ==============================================================================

V_238201_meta() {
    cat <<META_EOF
ID=V-238201
TITLE=The Ubuntu operating system must map the authenticated identity to the user or group account for PKI-based authentication.
SEVERITY=HIGH
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Without mapping the certificate used to authenticate to the user account, the ability to determine the identity of the individual user or group will not be available for forensic analysis.false
META_EOF
}

V_238201_applicable() {
    return 0
}

V_238201_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that \"use_mappers\" is set to \"pwent\" in \"/etc/pam_pkcs11/pam_pkcs11.conf\" file: 
 
$ grep ^use_mappers /etc/pam_pkcs11/pam_pkcs11.conf 
use_mappers = pwent 
 
If \"use_mappers\" is not found or the list does not contain \"pwent\" this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Set \"use_mappers=pwent\" in \"/etc/pam_pkcs11/pam_pkcs11.conf\" or, if there is already a comma-separated list of mappers, add it to the list, separated by comma, and before the null mapper. 
 
If the system is missing an \"/etc/pam_pkcs11/\" directory and an \"/etc/pam_pkcs11/pam_pkcs11.conf\", find an example to copy into place and modify accordingly at \"/usr/share/doc/libpam-pkcs11/examples/pam_pkcs11.conf.example.gz\".
MANUAL_EOF
}

V_238201_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238201_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238201."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238201_verify() {
    V_238201_check
}
