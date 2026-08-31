#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238379 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must disable the x86 Ctrl-Alt-Delete key sequence if a graphical user interface is installed.
# Severity: HIGH
# Target OS: ubuntu20
# ==============================================================================

V_238379_meta() {
    cat <<META_EOF
ID=V-238379
TITLE=The Ubuntu operating system must disable the x86 Ctrl-Alt-Delete key sequence if a graphical user interface is installed.
SEVERITY=HIGH
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=A locally logged-on user who presses Ctrl-Alt-Delete, when at the console, can reboot the system. If accidentally pressed, as could happen in the case of a mixed OS environment, this can create the risk of short-term loss of availability of systems due to unintentional reboot. In the graphical environment, risk of unintentional reboot from the Ctrl-Alt-Delete sequence is reduced because the user will be prompted before any action is taken.false
META_EOF
}

V_238379_applicable() {
    return 0
}

V_238379_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system is not configured to reboot the system when Ctrl-Alt-Delete is pressed when using a graphical user interface.

Check that the \"logout\" target is not bound to an action with the following command:

# grep logout /etc/dconf/db/local.d/*

logout=''

If the \"logout\" key is bound to an action, is commented out, or is missing, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the system to disable the Ctrl-Alt-Delete sequence when using a graphical user interface by creating or editing the /etc/dconf/db/local.d/00-disable-CAD file.

Add the setting to disable the Ctrl-Alt-Delete sequence for the graphical user interface:

[org/gnome/settings-daemon/plugins/media-keys]
logout=''

Update the dconf settings:

# dconf update
MANUAL_EOF
}

V_238379_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238379_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238379."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238379_verify() {
    V_238379_check
}
