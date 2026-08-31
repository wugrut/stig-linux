#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238206 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must ensure only users who need access to security functions are part of sudo group.
# Severity: HIGH
# Target OS: ubuntu20
# ==============================================================================

V_238206_meta() {
    cat <<META_EOF
ID=V-238206
TITLE=The Ubuntu operating system must ensure only users who need access to security functions are part of sudo group.
SEVERITY=HIGH
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=An isolation boundary provides access control and protects the integrity of the hardware, software, and firmware that perform security functions. 
 
Security functions are the hardware, software, and/or firmware of the information system responsible for enforcing the system security policy and supporting the isolation of code and data on which the protection is based. Operating systems implement code separation (i.e., separation of security functions from nonsecurity functions) in a number of ways, including through the provision of security kernels via processor rings or processor modes. For non-kernel code, security function isolation is often achieved through file system protections that serve to protect the code on disk and address space protections that protect executing code. 
 
Developers and implementers can increase the assurance in security functions by employing well-defined security policy models; structured, disciplined, and rigorous hardware and software development techniques; and sound system/security engineering principles. Implementation may include isolation of memory space and libraries.  
 
The Ubuntu operating system restricts access to security functions through the use of access control mechanisms and by implementing least privilege capabilities.false
META_EOF
}

V_238206_applicable() {
    return 0
}

V_238206_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the sudo group has only members who should have access to security functions.  
 
$ grep sudo /etc/group 
 
sudo:x:27:foo 
 
If the sudo group contains users not needing access to security functions, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the sudo group with only members requiring access to security functions. 
 
To remove a user from the sudo group, run: 
 
$ sudo gpasswd -d  sudo
MANUAL_EOF
}

V_238206_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238206_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238206."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238206_verify() {
    V_238206_check
}
