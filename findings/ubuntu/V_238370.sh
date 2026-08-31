#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238370 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must be configured so that Advance Package Tool (APT) removes all software components after updated versions have been installed.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238370_meta() {
    cat <<META_EOF
ID=V-238370
TITLE=The Ubuntu operating system must be configured so that Advance Package Tool (APT) removes all software components after updated versions have been installed.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Previous versions of software components that are not removed from the information system after updates have been installed may be exploited by adversaries. Some information technology products may remove older versions of software automatically from the information system.false
META_EOF
}

V_238370_applicable() {
    return 0
}

V_238370_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify is configured to remove all software components after updated versions have been installed with the following command: 
 
$ grep -i remove-unused /etc/apt/apt.conf.d/50unattended-upgrades 
Unattended-Upgrade::Remove-Unused-Dependencies \"true\"; 
Unattended-Upgrade::Remove-Unused-Kernel-Packages \"true\"; 
 
If the \"::Remove-Unused-Dependencies\" and \"::Remove-Unused-Kernel-Packages\" parameters are not set to \"true\" or are missing or commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure APT to remove all software components after updated versions have been installed. 
 
Add or updated the following options to the \"/etc/apt/apt.conf.d/50unattended-upgrades\" file: 
 
Unattended-Upgrade::Remove-Unused-Dependencies \"true\"; 
Unattended-Upgrade::Remove-Unused-Kernel-Packages \"true\";
MANUAL_EOF
}

V_238370_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238370_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238370."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238370_verify() {
    V_238370_check
}
