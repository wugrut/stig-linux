#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238337 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must generate error messages that provide information necessary for corrective actions without revealing information that could be exploited by adversaries.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238337_meta() {
    cat <<META_EOF
ID=V-238337
TITLE=The Ubuntu operating system must generate error messages that provide information necessary for corrective actions without revealing information that could be exploited by adversaries.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION= Any operating system providing too much information in error messages risks compromising the data and security of the structure, and content of error messages needs to be carefully considered by the organization. 
 
Organizations carefully consider the structure/content of error messages. The extent to which information systems are able to identify and handle error conditions is guided by organizational policy and operational requirements. Information that could be exploited by adversaries includes, for example, erroneous logon attempts with passwords entered by mistake as the username, mission/business information that can be derived from (if not stated explicitly by) information recorded, and personal information, such as account numbers, social security numbers, and credit card numbers.false
META_EOF
}

V_238337_applicable() {
    return 0
}

V_238337_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system has all system log files under the \"/var/log\" directory with a permission set to 640 or less permissive by using the following command: 
 
$ sudo find /var/log -perm /137 -type f -exec stat -c \"%n %a\" {} \;  
 
If the command displays any output, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to set permissions of all log files under the \"/var/log\" directory to 640 or more restricted by using the following command: 
 
$ sudo find /var/log -perm /137 -type f -exec chmod 640 '{}' \;
MANUAL_EOF
}

V_238337_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238337_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238337."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238337_verify() {
    V_238337_check
}
