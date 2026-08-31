#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238376 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must have system commands set to a mode of 0755 or less permissive.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238376_meta() {
    cat <<META_EOF
ID=V-238376
TITLE=The Ubuntu operating system must have system commands set to a mode of 0755 or less permissive.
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

V_238376_applicable() {
    return 0
}

V_238376_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the system commands contained in the following directories have mode 0755 or less permissive: 
 
/bin 
/sbin 
/usr/bin 
/usr/sbin 
/usr/local/bin 
/usr/local/sbin 
 
Check that the system command files have mode 0755 or less permissive with the following command: 
 
$ sudo find /bin /sbin /usr/bin /usr/sbin /usr/local/bin /usr/local/sbin -perm /022 -type f -exec stat -c \"%n %a\" '{}' \; 
 
If any files are found to be group-writable or world-writable, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the system commands to be protected from unauthorized access. Run the following command: 
 
$ sudo find /bin /sbin /usr/bin /usr/sbin /usr/local/bin /usr/local/sbin -perm /022 -type f -exec chmod 755 '{}' \;
MANUAL_EOF
}

V_238376_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238376_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238376."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238376_verify() {
    V_238376_check
}
