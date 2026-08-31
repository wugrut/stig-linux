#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238363 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must implement NIST FIPS-validated cryptography  to protect classified information and for the following: to provision digital signatures, to generate cryptographic hashes, and to protect unclassified information requiring confidentiality and cryptographic protection in accordance with applicable federal laws, Executive Orders, directives, policies, regulations, and standards.
# Severity: HIGH
# Target OS: ubuntu20
# ==============================================================================

V_238363_meta() {
    cat <<META_EOF
ID=V-238363
TITLE=The Ubuntu operating system must implement NIST FIPS-validated cryptography  to protect classified information and for the following: to provision digital signatures, to generate cryptographic hashes, and to protect unclassified information requiring confidentiality and cryptographic protection in accordance with applicable federal laws, Executive Orders, directives, policies, regulations, and standards.
SEVERITY=HIGH
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Use of weak or untested encryption algorithms undermines the purposes of utilizing encryption to protect data. The operating system must implement cryptographic modules adhering to the higher standards approved by the federal government since this provides assurance they have been tested and validated.

Satisfies: SRG-OS-000396-GPOS-00176, SRG-OS-000478-GPOS-00223false
META_EOF
}

V_238363_applicable() {
    return 0
}

V_238363_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the system is configured to run in FIPS mode with the following command: 
 
$ grep -i 1 /proc/sys/crypto/fips_enabled 
1 
 
If a value of \"1\" is not returned, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the system to run in FIPS mode. Add \"fips=1\" to the kernel parameter during the Ubuntu operating systems install. 
 
Enabling a FIPS mode on a pre-existing system involves a number of modifications to the Ubuntu operating system. Refer to the Ubuntu Server 18.04 FIPS 140-2 security policy document for instructions.  
 
A subscription to the \"Ubuntu Advantage\" plan is required in order to obtain the FIPS Kernel cryptographic modules and enable FIPS.
MANUAL_EOF
}

V_238363_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238363_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238363."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238363_verify() {
    V_238363_check
}
