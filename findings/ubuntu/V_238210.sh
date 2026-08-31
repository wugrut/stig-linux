#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238210 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must implement smart card logins for multifactor authentication for local and network access to privileged and non-privileged accounts.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238210_meta() {
    cat <<META_EOF
ID=V-238210
TITLE=The Ubuntu operating system must implement smart card logins for multifactor authentication for local and network access to privileged and non-privileged accounts.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Without the use of multifactor authentication, the ease of access to privileged functions is greatly increased. 
 
Multifactor authentication requires using two or more factors to achieve authentication. 
 
Factors include:  
1) something a user knows (e.g., password/PIN); 
2) something a user has (e.g., cryptographic identification device, token); and 
3) something a user is (e.g., biometric). 
 
A privileged account is defined as an information system account with authorizations of a privileged user. 
 
Network access is defined as access to an information system by a user (or a process acting on behalf of a user) communicating through a network (e.g., local area network, wide area network, or the internet). 
 
The DoD CAC with DoD-approved PKI is an example of multifactor authentication.

Satisfies: SRG-OS-000105-GPOS-00052, SRG-OS-000106-GPOS-00053, SRG-OS-000107-GPOS-00054, SRG-OS-000108-GPOS-00055false
META_EOF
}

V_238210_applicable() {
    return 0
}

V_238210_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system has the packages required for multifactor authentication installed with the following commands: 
 
$ dpkg -l | grep libpam-pkcs11 
 
ii  libpam-pkcs11    0.6.8-4    amd64    Fully featured PAM module for using PKCS#11 smart cards 
 
If the \"libpam-pkcs11\" package is not installed, this is a finding. 
 
Verify the sshd daemon allows public key authentication with the following, 
  
$ grep ^Pubkeyauthentication /etc/ssh/sshd_config 
 
PubkeyAuthentication yes 
 
If this option is set to \"no\" or is missing, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to use multifactor authentication for network access to accounts. 
 
Add or update \"pam_pkcs11.so\" in \"/etc/pam.d/common-auth\" to match the following line: 
 
auth    [success=2 default=ignore] pam_pkcs11.so 
 
Set the sshd option \"PubkeyAuthentication yes\" in the \"/etc/ssh/sshd_config\" file.
MANUAL_EOF
}

V_238210_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238210_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238210."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238210_verify() {
    V_238210_check
}
