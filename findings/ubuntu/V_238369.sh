#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238369 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must implement address space layout randomization to protect its memory from unauthorized code execution.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238369_meta() {
    cat <<META_EOF
ID=V-238369
TITLE=The Ubuntu operating system must implement address space layout randomization to protect its memory from unauthorized code execution.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Some adversaries launch attacks with the intent of executing code in non-executable regions of memory or in memory locations that are prohibited. Security safeguards employed to protect memory include, for example, data execution prevention and address space layout randomization. Data execution prevention safeguards can either be hardware-enforced or software-enforced with hardware providing the greater strength of mechanism. 
 
Examples of attacks are buffer overflow attacks.false
META_EOF
}

V_238369_applicable() {
    return 0
}

V_238369_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system implements address space layout randomization (ASLR) with the following command: 
 
$ sudo sysctl kernel.randomize_va_space 
 
kernel.randomize_va_space = 2 
 
If nothing is returned, verify the kernel parameter \"randomize_va_space\" is set to \"2\" with the following command: 
 
$ cat /proc/sys/kernel/randomize_va_space 
 
2 
 
If \"kernel.randomize_va_space\" is not set to \"2\", this is a finding. 
 
Verify that a saved value of the \"kernel.randomize_va_space\" variable is not defined. 
 
$ sudo egrep -R \"^kernel.randomize_va_space=[^2]\" /etc/sysctl.conf /etc/sysctl.d 
 
If this returns a result, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Remove the \"kernel.randomize_va_space\" entry found in the \"/etc/sysctl.conf\" file or any file located in the \"/etc/sysctl.d/\" directory. 
 
After the line has been removed, the kernel settings from all system configuration files must be reloaded before any of the changes will take effect. Run the following command to reload all of the kernel system configuration files: 
 
$ sudo sysctl --system
MANUAL_EOF
}

V_238369_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238369_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238369."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238369_verify() {
    V_238369_check
}
