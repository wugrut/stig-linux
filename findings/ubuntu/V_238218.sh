#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238218 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must not allow unattended or automatic login via SSH.
# Severity: HIGH
# Target OS: ubuntu20
# ==============================================================================

V_238218_meta() {
    cat <<META_EOF
ID=V-238218
TITLE=The Ubuntu operating system must not allow unattended or automatic login via SSH.
SEVERITY=HIGH
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Failure to restrict system access to authenticated users negatively impacts Ubuntu operating system security.false
META_EOF
}

V_238218_applicable() {
    return 0
}

V_238218_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that unattended or automatic login via SSH is disabled with the following command: 
 
$ egrep '(Permit(.*?)(Passwords|Environment))' /etc/ssh/sshd_config 
 
PermitEmptyPasswords no 
PermitUserEnvironment no 
 
If \"PermitEmptyPasswords\" or \"PermitUserEnvironment\" keywords are not set to \"no\", are missing completely, or are commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to allow the SSH daemon to not allow unattended or automatic login to the system. 
 
Add or edit the following lines in the \"/etc/ssh/sshd_config\" file: 
 
PermitEmptyPasswords no 
PermitUserEnvironment no 
 
Restart the SSH daemon for the changes to take effect: 
 
$ sudo systemctl restart sshd.service
MANUAL_EOF
}

V_238218_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238218_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238218."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238218_verify() {
    V_238218_check
}
