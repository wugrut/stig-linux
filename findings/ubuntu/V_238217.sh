#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238217 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must configure the SSH daemon to use FIPS 140-2 approved ciphers to prevent the unauthorized disclosure of information and/or detect changes to information during transmission.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238217_meta() {
    cat <<META_EOF
ID=V-238217
TITLE=The Ubuntu operating system must configure the SSH daemon to use FIPS 140-2 approved ciphers to prevent the unauthorized disclosure of information and/or detect changes to information during transmission.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Without cryptographic integrity protections, information can be altered by unauthorized users without detection.  
 
Remote access (e.g., RDP) is access to DoD nonpublic information systems by an authorized user (or an information system) communicating through an external, non-organization-controlled network. Remote access methods include, for example, dial-up, broadband, and wireless.  
 
Nonlocal maintenance and diagnostic activities are those activities conducted by individuals communicating through a network, either an external network (e.g., the internet) or an internal network.  
 
Local maintenance and diagnostic activities are those activities carried out by individuals physically present at the information system or information system component and not communicating across a network connection.  
 
Encrypting information for transmission protects information from unauthorized disclosure and modification. Cryptographic mechanisms implemented to protect information integrity include, for example, cryptographic hash functions which have common application in digital signatures, checksums, and message authentication codes. 
 
By specifying a cipher list with the order of ciphers being in a \"strongest to weakest\" orientation, the system will automatically attempt to use the strongest cipher for securing SSH connections.

Satisfies: SRG-OS-000424-GPOS-00188, SRG-OS-000033-GPOS-00014, SRG-OS-000394-GPOS-00174false
META_EOF
}

V_238217_applicable() {
    return 0
}

V_238217_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the SSH daemon is configured to only implement FIPS-approved algorithms by running the following command: 
 
$ grep -E 'Ciphers ' /etc/ssh/sshd_config 
 
Ciphers aes256-ctr,aes192-ctr, aes128-ctr 
 
If any ciphers other than \"aes256-ctr\", \"aes192-ctr\", or \"aes128-ctr\" are listed, the order differs from the example above, the \"Ciphers\" keyword is missing, or the returned line is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to allow the SSH daemon to only implement FIPS-approved algorithms. 
 
Add the following line (or modify the line to have the required value) to the \"/etc/ssh/sshd_config\" file (this file may be named differently or be in a different location if using a version of SSH that is provided by a third-party vendor): 
 
Ciphers aes256-ctr,aes192-ctr,aes128-ctr 
 
Restart the SSH daemon for the changes to take effect: 
 
$ sudo systemctl restart sshd.service
MANUAL_EOF
}

V_238217_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238217_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238217."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238217_verify() {
    V_238217_check
}
