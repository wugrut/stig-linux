#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238348 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system library directories must have mode 0755 or less permissive.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238348_meta() {
    cat <<META_EOF
ID=V-238348
TITLE=The Ubuntu operating system library directories must have mode 0755 or less permissive.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION= If the operating system were to allow any user to make changes to software libraries, then those changes might be implemented without undergoing the appropriate testing and approvals that are part of a robust change management process. 
 
This requirement applies to operating systems with software libraries that are accessible and configurable, as in the case of interpreted languages. Software libraries also include privileged programs which execute with escalated privileges. Only qualified and authorized individuals must be allowed to obtain access to information system components for purposes of initiating changes, including upgrades and modifications.false
META_EOF
}

V_238348_applicable() {
    return 0
}

V_238348_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the system-wide shared library directories \"/lib\", \"/lib64\", and \"/usr/lib have mode 0755 or less permissive with the following command: 
 
$ sudo find /lib /lib64 /usr/lib -perm /022 -type d -exec stat -c \"%n %a\" '{}' \; 
 
If any of the aforementioned directories are found to be group-writable or world-writable, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the shared library directories to be protected from unauthorized access. Run the following command: 
 
$ sudo find /lib /lib64 /usr/lib -perm /022 -type d -exec chmod 755 '{}' \;
MANUAL_EOF
}

V_238348_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238348_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238348."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238348_verify() {
    V_238348_check
}
