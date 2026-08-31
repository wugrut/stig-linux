#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238344 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must have directories that contain system commands set to a mode of 0755 or less permissive.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238344_meta() {
    cat <<META_EOF
ID=V-238344
TITLE=The Ubuntu operating system must have directories that contain system commands set to a mode of 0755 or less permissive.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Protecting audit information also includes identifying and protecting the tools used to view and manipulate log data. Therefore, protecting audit tools is necessary to prevent unauthorized operation on audit information. 
 
Operating systems providing tools to interface with audit information will leverage user permissions and roles identifying the user accessing the tools and the corresponding rights the user has in order to make access decisions regarding the deletion of audit tools. 
 
Audit tools include, but are not limited to, vendor-provided and open source audit tools needed to successfully view and manipulate audit information system activity and records. Audit tools include custom queries and report generators.false
META_EOF
}

V_238344_applicable() {
    return 0
}

V_238344_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the system commands directories have mode 0755 or less permissive: 
 
/bin 
/sbin 
/usr/bin 
/usr/sbin 
/usr/local/bin 
/usr/local/sbin 
 
Check that the system command directories have mode 0755 or less permissive with the following command: 
 
$ find /bin /sbin /usr/bin /usr/sbin /usr/local/bin /usr/local/sbin -perm /022 -type d -exec stat -c \"%n %a\" '{}' \; 
 
If any directories are found to be group-writable or world-writable, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the system commands directories to be protected from unauthorized access. Run the following command: 
 
$ sudo find /bin /sbin /usr/bin /usr/sbin /usr/local/bin /usr/local/sbin -perm /022 -type d -exec chmod -R 755 '{}' \;
MANUAL_EOF
}

V_238344_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238344_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238344."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238344_verify() {
    V_238344_check
}
