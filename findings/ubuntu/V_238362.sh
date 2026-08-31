#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238362 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must be configured such that Pluggable Authentication Module (PAM) prohibits the use of cached authentications after one day.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238362_meta() {
    cat <<META_EOF
ID=V-238362
TITLE=The Ubuntu operating system must be configured such that Pluggable Authentication Module (PAM) prohibits the use of cached authentications after one day.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=If cached authentication information is out-of-date, the validity of the authentication information may be questionable.false
META_EOF
}

V_238362_applicable() {
    return 0
}

V_238362_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
If smart card authentication is not being used on the system, this s Not Applicable. 
 
Verify that PAM prohibits the use of cached authentications after one day with the following command: 
 
$ sudo grep offline_credentials_expiration /etc/sssd/sssd.conf /etc/sssd/conf.d/*.conf 
 
offline_credentials_expiration = 1 
 
If \"offline_credentials_expiration\" is not set to a value of \"1\" in \"/etc/sssd/sssd.conf\" or in a file with a name ending in .conf in the \"/etc/sssd/conf.d/\" directory, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure PAM to prohibit the use of cached authentications after one day. Add or change the following line in \"/etc/sssd/sssd.conf\" just below the line \"[pam]\": 
 
offline_credentials_expiration = 1 
 
Note: It is valid for this configuration to be in a file with a name that ends with \".conf\" and does not begin with a \".\" in the \"/etc/sssd/conf.d/\" directory instead of the \"/etc/sssd/sssd.conf\" file.
MANUAL_EOF
}

V_238362_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238362_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238362."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238362_verify() {
    V_238362_check
}
