#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238219 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must be configured so that remote X connections are disabled, unless to fulfill documented and validated mission requirements.
# Severity: HIGH
# Target OS: ubuntu20
# ==============================================================================

V_238219_meta() {
    cat <<META_EOF
ID=V-238219
TITLE=The Ubuntu operating system must be configured so that remote X connections are disabled, unless to fulfill documented and validated mission requirements.
SEVERITY=HIGH
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=The security risk of using X11 forwarding is that the client's X11 display server may be exposed to attack when the SSH client requests forwarding.  A System Administrator may have a stance in which they want to protect clients that may expose themselves to attack by unwittingly requesting X11 forwarding, which can warrant a ''no'' setting. 
 
X11 forwarding should be enabled with caution. Users with the ability to bypass file permissions on the remote host (for the user's X11 authorization database) can access the local X11 display through the forwarded connection. An attacker may then be able to perform activities such as keystroke monitoring if the ForwardX11Trusted option is also enabled. 
 
If X11 services are not required for the system's intended function, they should be disabled or restricted as appropriate to the systemâ€™s needs.false
META_EOF
}

V_238219_applicable() {
    return 0
}

V_238219_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that X11Forwarding is disabled with the following command: 
 
$ grep -i x11forwarding /etc/ssh/sshd_config | grep -v \"^#\" 
 
X11Forwarding no 
 
If the \"X11Forwarding\" keyword is set to \"yes\" and is not documented with the Information System Security Officer (ISSO) as an operational requirement or is missing, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Edit the \"/etc/ssh/sshd_config\" file to uncomment or add the line for the \"X11Forwarding\" keyword and set its value to \"no\" (this file may be named differently or be in a different location if using a version of SSH that is provided by a third-party vendor): 
 
X11Forwarding no 
 
Restart the SSH daemon for the changes to take effect: 
 
$ sudo systemctl restart sshd.service
MANUAL_EOF
}

V_238219_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238219_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238219."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238219_verify() {
    V_238219_check
}
