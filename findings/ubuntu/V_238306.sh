#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238306 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system audit event multiplexor must be configured to off-load audit logs onto a different system or storage media from the system being audited.
# Severity: LOW
# Target OS: ubuntu20
# ==============================================================================

V_238306_meta() {
    cat <<META_EOF
ID=V-238306
TITLE=The Ubuntu operating system audit event multiplexor must be configured to off-load audit logs onto a different system or storage media from the system being audited.
SEVERITY=LOW
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Information stored in one location is vulnerable to accidental or incidental deletion or alteration. 
 
Off-loading is a common process in information systems with limited audit storage capacity.

Satisfies: SRG-OS-000342-GPOS-00133, SRG-OS-000479-GPOS-00224false
META_EOF
}

V_238306_applicable() {
    return 0
}

V_238306_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the audit event multiplexor is configured to offload audit records to a different system or storage media from the system being audited. 
 
Check that audisp-remote plugin is installed: 
 
$ sudo dpkg -s audispd-plugins 
 
If status is \"not installed\", this is a finding. 
 
Check that the records are being offloaded to a remote server with the following command: 
 
$ sudo grep -i active /etc/audisp/plugins.d/au-remote.conf 
 
active = yes 
 
If \"active\" is not set to \"yes\", or the line is commented out, this is a finding. 
 
Check that audisp-remote plugin is configured to send audit logs to a different system: 
 
$ sudo grep -i ^remote_server /etc/audisp/audisp-remote.conf  
 
remote_server = 192.168.122.126 
 
If the \"remote_server\" parameter is not set, is set with a local address, or is set with an invalid address, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the audit event multiplexor to offload audit records to a different system or storage media from the system being audited. 
 
Install the audisp-remote plugin: 
 
$ sudo apt-get install audispd-plugins -y 
 
Set the audisp-remote plugin as active by editing the \"/etc/audisp/plugins.d/au-remote.conf\" file: 
 
$ sudo sed -i -E 's/active\s*=\s*no/active = yes/' /etc/audisp/plugins.d/au-remote.conf 
 
Set the address of the remote machine by editing the \"/etc/audisp/audisp-remote.conf\" file: 
 
$ sudo sed -i -E 's/(remote_server\s*=).*/\1 /' /etc/audisp/audisp-remote.conf 
 
where  must be substituted by the address of the remote server receiving the audit log. 
 
Make the audit service reload its configuration files: 
 
$ sudo systemctl restart auditd.service
MANUAL_EOF
}

V_238306_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238306_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238306."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238306_verify() {
    V_238306_check
}
