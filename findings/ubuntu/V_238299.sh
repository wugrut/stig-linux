#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238299 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must initiate session audits at system start-up.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238299_meta() {
    cat <<META_EOF
ID=V-238299
TITLE=The Ubuntu operating system must initiate session audits at system start-up.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=If auditing is enabled late in the start-up process, the actions of some start-up processes may not be audited. Some audit systems also maintain state information only available if auditing is enabled before a given process is created.false
META_EOF
}

V_238299_applicable() {
    return 0
}

V_238299_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that the Ubuntu operating system enables auditing at system startup.  
 
Verify that the auditing is enabled in grub with the following command: 
 
$ sudo grep \"^\s*linux\" /boot/grub/grub.cfg 
 
linux        /boot/vmlinuz-5.4.0-31-generic root=UUID=74d13bcd-6ebd-4493-b5d2-3ebc37d01702 ro  audit=1 
linux      /boot/vmlinuz-5.4.0-31-generic root=UUID=74d13bcd-6ebd-4493-b5d2-3ebc37d01702 ro recovery nomodeset audit=1 
 
If any linux lines do not contain \"audit=1\", this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to produce audit records at system startup.  
 
Edit the \"/etc/default/grub\" file and add \"audit=1\" to the \"GRUB_CMDLINE_LINUX\" option. 
 
To update the grub config file, run: 
 
$ sudo update-grub
MANUAL_EOF
}

V_238299_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238299_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238299."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238299_verify() {
    V_238299_check
}
