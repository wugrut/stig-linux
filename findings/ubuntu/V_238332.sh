#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238332 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must set a sticky bit  on all public directories to prevent unauthorized and unintended information transferred via shared system resources.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238332_meta() {
    cat <<META_EOF
ID=V-238332
TITLE=The Ubuntu operating system must set a sticky bit  on all public directories to prevent unauthorized and unintended information transferred via shared system resources.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Preventing unauthorized information transfers mitigates the risk of information, including encrypted representations of information, produced by the actions of prior users/roles (or the actions of processes acting on behalf of prior users/roles) from being available to any current users/roles (or current processes) that obtain access to shared system resources (e.g., registers, main memory, hard disks) after those resources have been released back to information systems. The control of information in shared resources is also commonly referred to as object reuse and residual information protection. 
 
This requirement generally applies to the design of an information technology product, but it can also apply to the configuration of particular information system components that are, or use, such products. This can be verified by acceptance/validation processes in DoD or other government agencies. 
 
There may be shared resources with configurable protections (e.g., files in storage) that may be assessed on specific information system components.false
META_EOF
}

V_238332_applicable() {
    return 0
}

V_238332_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that all public (world-writeable) directories have the public sticky bit set. 
 
Find world-writable directories that lack the sticky bit by running the following command:  
 
$ sudo find / -type d -perm -002 ! -perm -1000 
 
If any world-writable directories are found missing the sticky bit, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure all public directories to have the sticky bit set to prevent unauthorized and unintended information transferred via shared system resources. 
 
Set the sticky bit on all public directories using the following command, replacing \"[Public Directory]\" with any directory path missing the sticky bit: 
 
$ sudo chmod +t  [Public Directory]
MANUAL_EOF
}

V_238332_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238332_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238332."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238332_verify() {
    V_238332_check
}
