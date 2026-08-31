#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238220 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system SSH daemon must prevent remote hosts from connecting to the proxy display.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238220_meta() {
    cat <<META_EOF
ID=V-238220
TITLE=The Ubuntu operating system SSH daemon must prevent remote hosts from connecting to the proxy display.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=When X11 forwarding is enabled, there may be additional exposure to the server and client displays if the sshd proxy display is configured to listen on the wildcard address.  By default, sshd binds the forwarding server to the loopback address and sets the hostname part of the DISPLAY environment variable to localhost. This prevents remote hosts from connecting to the proxy display.false
META_EOF
}

V_238220_applicable() {
    return 0
}

V_238220_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the SSH daemon prevents remote hosts from connecting to the proxy display. 
 
Check the SSH X11UseLocalhost setting with the following command: 
 
$ sudo grep -i x11uselocalhost /etc/ssh/sshd_config 
X11UseLocalhost yes 
 
If the \"X11UseLocalhost\" keyword is set to \"no\", is missing, or is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the SSH daemon to prevent remote hosts from connecting to the proxy display. 
 
Edit the \"/etc/ssh/sshd_config\" file to uncomment or add the line for the \"X11UseLocalhost\" keyword and set its value to \"yes\" (this file may be named differently or be in a different location if using a version of SSH that is provided by a third-party vendor): 
 
X11UseLocalhost yes 
 
Restart the SSH daemon for the changes to take effect: 
 
$ sudo systemctl restart sshd.service
MANUAL_EOF
}

V_238220_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238220_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238220."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238220_verify() {
    V_238220_check
}
