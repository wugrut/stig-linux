#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238208 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must require users to reauthenticate for privilege escalation or when changing roles.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238208_meta() {
    cat <<META_EOF
ID=V-238208
TITLE=The Ubuntu operating system must require users to reauthenticate for privilege escalation or when changing roles.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Without reauthentication, users may access resources or perform tasks for which they do not have authorization.  
 
When operating systems provide the capability to escalate a functional capability, it is critical the user reauthenticate.

Satisfies: SRG-OS-000373-GPOS-00156, SRG-OS-000373-GPOS-00157false
META_EOF
}

V_238208_applicable() {
    return 0
}

V_238208_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the \"/etc/sudoers\" file has no occurrences of \"NOPASSWD\" or \"!authenticate\" by running the following command: 
 
$ sudo egrep -i '(nopasswd|!authenticate)' /etc/sudoers /etc/sudoers.d/* 
 
If any occurrences of \"NOPASSWD\" or \"!authenticate\" return from the command, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Remove any occurrence of \"NOPASSWD\" or \"!authenticate\" found in \"/etc/sudoers\" file or files in the \"/etc/sudoers.d\" directory.
MANUAL_EOF
}

V_238208_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238208_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238208."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238208_verify() {
    V_238208_check
}
