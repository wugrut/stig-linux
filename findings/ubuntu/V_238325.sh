#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238325 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must encrypt all stored passwords with a FIPS 140-2 approved cryptographic hashing algorithm.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238325_meta() {
    cat <<META_EOF
ID=V-238325
TITLE=The Ubuntu operating system must encrypt all stored passwords with a FIPS 140-2 approved cryptographic hashing algorithm.
SEVERITY=MEDIUM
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

V_238325_applicable() {
    return 0
}

V_238325_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that the shadow password suite configuration is set to encrypt passwords with a FIPS 140-2 approved cryptographic hashing algorithm. 
 
Check the hashing algorithm that is being used to hash passwords with the following command: 
 
$ cat /etc/login.defs | grep -i encrypt_method 
 
ENCRYPT_METHOD SHA512 
 
If \"ENCRYPT_METHOD\" does not equal SHA512 or greater, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to encrypt all stored passwords.  
 
Edit/modify the following line in the \"/etc/login.defs\" file and set \"ENCRYPT_METHOD\" to SHA512: 
 
ENCRYPT_METHOD SHA512
MANUAL_EOF
}

V_238325_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238325_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238325."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238325_verify() {
    V_238325_check
}
