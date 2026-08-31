#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238212 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must immediately terminate all network connections associated with SSH traffic after a period of inactivity.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238212_meta() {
    cat <<META_EOF
ID=V-238212
TITLE=The Ubuntu operating system must immediately terminate all network connections associated with SSH traffic after a period of inactivity.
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
 
This capability is typically reserved for specific Ubuntu operating system functionality where the system owner, data owner, or organization requires additional assurance.false
META_EOF
}

V_238212_applicable() {
    return 0
}

V_238212_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that all network connections associated with SSH traffic automatically terminate after a period of inactivity. 
 
Verify the \"ClientAliveCountMax\" variable is set in the \"/etc/ssh/sshd_config\" file by performing the following command: 
 
$ sudo grep -i clientalivecountmax /etc/ssh/sshd_config 
 
ClientAliveCountMax  1 
 
If \"ClientAliveCountMax\" is not set, is not set to \"1\", or is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to automatically terminate inactive SSH sessions after a period of inactivity. 
 
Modify or append the following line in the \"/etc/ssh/sshd_config\" file, replacing \"[Count]\" with a value of 1: 
 
ClientAliveCountMax 1 
 
Restart the SSH daemon for the changes to take effect: 
 
$ sudo systemctl restart sshd.service
MANUAL_EOF
}

V_238212_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238212_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238212."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238212_verify() {
    V_238212_check
}
