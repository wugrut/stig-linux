#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238211 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must use strong authenticators in establishing nonlocal maintenance and diagnostic sessions.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238211_meta() {
    cat <<META_EOF
ID=V-238211
TITLE=The Ubuntu operating system must use strong authenticators in establishing nonlocal maintenance and diagnostic sessions.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Nonlocal maintenance and diagnostic activities are those activities conducted by individuals communicating through a network, either an external network (e.g., the internet) or an internal network. Local maintenance and diagnostic activities are those activities carried out by individuals physically present at the information system or information system component and not communicating across a network connection. Typically, strong authentication requires authenticators that are resistant to replay attacks and employ multifactor authentication. Strong authenticators include, for example, PKI where certificates are stored on a token protected by a password, passphrase, or biometric.false
META_EOF
}

V_238211_applicable() {
    return 0
}

V_238211_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system is configured to use strong authenticators in the establishment of nonlocal maintenance and diagnostic maintenance. 
 
Verify that \"UsePAM\" is set to \"yes\" in \"/etc/ssh/sshd_config: 
 
$ grep ^UsePAM /etc/ssh/sshd_config 
 
UsePAM yes 
 
If \"UsePAM\" is not set to \"yes\", this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to use strong authentication when establishing nonlocal maintenance and diagnostic sessions.  
 
Add or modify the following line to /etc/ssh/sshd_config: 
 
UsePAM yes
MANUAL_EOF
}

V_238211_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238211_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238211."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238211_verify() {
    V_238211_check
}
