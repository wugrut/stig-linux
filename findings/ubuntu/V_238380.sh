#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238380 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must disable the x86 Ctrl-Alt-Delete key sequence.
# Severity: HIGH
# Target OS: ubuntu20
# ==============================================================================

V_238380_meta() {
    cat <<META_EOF
ID=V-238380
TITLE=The Ubuntu operating system must disable the x86 Ctrl-Alt-Delete key sequence.
SEVERITY=HIGH
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=A locally logged-on user who presses Ctrl-Alt-Delete, when at the console, can reboot the system. If accidentally pressed, as could happen in the case of a mixed OS environment, this can create the risk of short-term loss of availability of systems due to unintentional reboot.false
META_EOF
}

V_238380_applicable() {
    return 0
}

V_238380_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system is not configured to reboot the system when Ctrl-Alt-Delete is pressed.

Check that the \"ctrl-alt-del.target\" (otherwise also known as reboot.target) is not active with the following command:

# systemctl status ctrl-alt-del.target
reboot.target - Reboot
 Loaded: loaded (/usr/lib/systemd/system/reboot.target; disabled)
 Active: inactive (dead)
 Docs: man:systemd.special(7)

If the \"ctrl-alt-del.target\" is active, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the system to disable the Ctrl-Alt-Delete sequence for the command line with the following command:

# sudo systemctl mask ctrl-alt-del.target

Reload the daemon to take effect: 

# sudo systemctl daemon-reload
MANUAL_EOF
}

V_238380_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238380_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238380."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238380_verify() {
    V_238380_check
}
