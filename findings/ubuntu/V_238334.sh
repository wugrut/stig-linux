#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238334 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must disable kernel core dumps  so that it can fail to a secure state if system initialization fails, shutdown fails or aborts fail.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238334_meta() {
    cat <<META_EOF
ID=V-238334
TITLE=The Ubuntu operating system must disable kernel core dumps  so that it can fail to a secure state if system initialization fails, shutdown fails or aborts fail.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Kernel core dumps may contain the full contents of system memory at the time of the crash. Kernel core dumps may consume a considerable amount of disk space and may result in denial of service by exhausting the available space on the target file system partition.false
META_EOF
}

V_238334_applicable() {
    return 0
}

V_238334_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that kernel core dumps are disabled unless needed. 
 
Check if \"kdump\" service is active with the following command: 
 
$ systemctl is-active kdump.service 
inactive 
 
If the \"kdump\" service is active, ask the SA if the use of the service is required and documented with the ISSO. 
 
If the service is active and is not documented, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
If kernel core dumps are not required, disable the \"kdump\" service with the following command: 
 
$ sudo systemctl disable kdump.service 
 
If kernel core dumps are required, document the need with the ISSO.
MANUAL_EOF
}

V_238334_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238334_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238334."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238334_verify() {
    V_238334_check
}
