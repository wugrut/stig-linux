#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238373 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must display the date and time of the last successful account logon upon logon.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238373_meta() {
    cat <<META_EOF
ID=V-238373
TITLE=The Ubuntu operating system must display the date and time of the last successful account logon upon logon.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Configuration settings are the set of parameters that can be changed in hardware, software, or firmware components of the system that affect the security posture and/or functionality of the system. Security-related parameters are those parameters impacting the security state of the system, including the parameters required to satisfy other security control requirements. Security-related parameters include, for example: registry settings; account, file, directory permission settings; and settings for functions, ports, protocols, services, and remote connections.false
META_EOF
}

V_238373_applicable() {
    return 0
}

V_238373_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify users are provided with feedback on when account accesses last occurred. 
 
Check that \"pam_lastlog\" is used and not silent with the following command: 
 
$ grep pam_lastlog /etc/pam.d/login 
 
session     required      pam_lastlog.so showfailed 
 
If \"pam_lastlog\" is missing from \"/etc/pam.d/login\" file, is not \"required\", or the \"silent\" option is present, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to provide users with feedback on when account accesses last occurred by setting the required configuration options in \"/etc/pam.d/login\".  
 
Add the following line to the top of \"/etc/pam.d/login\": 
 
session     required      pam_lastlog.so showfailed
MANUAL_EOF
}

V_238373_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238373_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238373."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238373_verify() {
    V_238373_check
}
