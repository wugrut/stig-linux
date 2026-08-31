#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238368 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must implement non-executable data to protect its memory from unauthorized code execution.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238368_meta() {
    cat <<META_EOF
ID=V-238368
TITLE=The Ubuntu operating system must implement non-executable data to protect its memory from unauthorized code execution.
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

V_238368_applicable() {
    return 0
}

V_238368_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the NX (no-execution) bit flag is set on the system with the following commands: 
 
$ dmesg | grep -i \"execute disable\" 
[    0.000000] NX (Execute Disable) protection: active 
 
If \"dmesg\" does not show \"NX (Execute Disable) protection: active\", check the cpuinfo settings with the following command:  
 
$ grep flags /proc/cpuinfo | grep -w nx | sort -u 
flags       : fpu vme de pse tsc ms nx rdtscp lm constant_tsc 
 
If \"flags\" does not contain the \"nx\" flag, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to enable NX. 
 
If \"nx\" is not showing up in \"/proc/cpuinfo\", and the system's BIOS setup configuration permits toggling the No Execution bit, set it to \"enable\".
MANUAL_EOF
}

V_238368_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238368_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238368."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238368_verify() {
    V_238368_check
}
