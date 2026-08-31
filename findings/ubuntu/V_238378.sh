#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238378 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must have system commands group-owned by root.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238378_meta() {
    cat <<META_EOF
ID=V-238378
TITLE=The Ubuntu operating system must have system commands group-owned by root.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=If the Ubuntu operating system were to allow any user to make changes to software libraries, then those changes might be implemented without undergoing the appropriate testing and approvals that are part of a robust change management process. 
 
This requirement applies to Ubuntu operating systems with software libraries that are accessible and configurable, as in the case of interpreted languages. Software libraries also include privileged programs which execute with escalated privileges. Only qualified and authorized individuals must be allowed to obtain access to information system components for purposes of initiating changes, including upgrades and modifications.false
META_EOF
}

V_238378_applicable() {
    return 0
}

V_238378_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the system commands contained in the following directories are group-owned by root: 
 
/bin 
/sbin 
/usr/bin 
/usr/sbin 
/usr/local/bin 
/usr/local/sbin 
 
Run the check with the following command: 
 
$ sudo find -L /bin /sbin /usr/bin /usr/sbin /usr/local/bin /usr/local/sbin ! -group root -type f -exec stat -c \"%n %G\" '{}' \; 
 
If any system commands are returned that are not Set Group ID up on execution (SGID) files and owned by a privileged account, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the system commands to be protected from unauthorized access. Run the following command: 
 
$ sudo find /bin /sbin /usr/bin /usr/sbin /usr/local/bin /usr/local/sbin ! -group root -type f ! -perm /2000 -exec chgrp root '{}' \;
MANUAL_EOF
}

V_238378_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238378_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238378."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238378_verify() {
    V_238378_check
}
