#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238324 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must monitor remote access methods.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238324_meta() {
    cat <<META_EOF
ID=V-238324
TITLE=The Ubuntu operating system must monitor remote access methods.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Remote access services, such as those providing remote access to network devices and information systems, which lack automated monitoring capabilities, increase risk and make remote user access management difficult at best. 
 
Remote access is access to DoD nonpublic information systems by an authorized user (or an information system) communicating through an external, non-organization-controlled network. Remote access methods include, for example, dial-up, broadband, and wireless. 
 
Automated monitoring of remote access sessions allows organizations to detect cyber attacks and also ensure ongoing compliance with remote access policies by auditing connection activities of remote access capabilities, such as Remote Desktop Protocol (RDP), on a variety of information system components (e.g., servers, workstations, notebook computers, smartphones, and tablets).false
META_EOF
}

V_238324_applicable() {
    return 0
}

V_238324_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that the Ubuntu operating system monitors all remote access methods. 
 
Check that remote access methods are being logged by running the following command: 
 
$  grep -E -r '^(auth,authpriv\.\*|daemon\.\*)' /etc/rsyslog.* 
/etc/rsyslog.d/50-default.conf:auth,authpriv.*                        /var/log/auth.log 
/etc/rsyslog.d/50-default.conf:daemon.notice                        /var/log/messages 
 
If \"auth.*\", \"authpriv.*\", or \"daemon.*\" are not configured to be logged in at least one of the config files, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to monitor all remote access methods by adding the following lines to the \"/etc/rsyslog.d/50-default.conf\" file: 
 
auth.*,authpriv.* /var/log/secure 
daemon.notice /var/log/messages 
 
For the changes to take effect, restart the \"rsyslog\" service with the following command: 
 
$ sudo systemctl restart rsyslog.service
MANUAL_EOF
}

V_238324_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238324_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238324."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238324_verify() {
    V_238324_check
}
