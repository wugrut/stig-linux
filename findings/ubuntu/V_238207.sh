#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238207 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must automatically terminate a user session after inactivity timeouts have expired.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238207_meta() {
    cat <<META_EOF
ID=V-238207
TITLE=The Ubuntu operating system must automatically terminate a user session after inactivity timeouts have expired.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Automatic session termination addresses the termination of user-initiated logical sessions in contrast to the termination of network connections that are associated with communications sessions (i.e., network disconnect). A logical session (for local, network, and remote access) is initiated whenever a user (or process acting on behalf of a user) accesses an organizational information system. Such user sessions can be terminated (and thus terminate user access) without terminating network sessions. 
 
Session termination terminates all processes associated with a user's logical session except those processes that are specifically created by the user (i.e., session owner) to continue after the session is terminated. 
 
Conditions or trigger events requiring automatic session termination can include, for example, organization-defined periods of user inactivity, targeted responses to certain types of incidents, and time-of-day restrictions on information system use. 
 
This capability is typically reserved for specific operating system functionality where the system owner, data owner, or organization requires additional assurance.false
META_EOF
}

V_238207_applicable() {
    return 0
}

V_238207_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the operating system automatically terminates a user session after inactivity timeouts have expired. 
 
Check that \"TMOUT\" environment variable is set in the \"/etc/bash.bashrc\" file or in any file inside the \"/etc/profile.d/\" directory by performing the following command: 
 
$ grep -E \"\bTMOUT=[0-9]+\" /etc/bash.bashrc /etc/profile.d/* 
 
TMOUT=600 
 
If \"TMOUT\" is not set, or if the value is \"0\" or is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the operating system to automatically terminate a user session after inactivity timeouts have expired or at shutdown. 
 
Create the file \"/etc/profile.d/99-terminal_tmout.sh\" file if it does not exist. 
 
Modify or append the following line in the \"/etc/profile.d/99-terminal_tmout.sh \" file: 
 
TMOUT=600 
 
This will set a timeout value of 10 minutes for all future sessions. 
 
To set the timeout for the current sessions, execute the following command over the terminal session: 
 
$ export TMOUT=600
MANUAL_EOF
}

V_238207_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238207_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238207."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238207_verify() {
    V_238207_check
}
