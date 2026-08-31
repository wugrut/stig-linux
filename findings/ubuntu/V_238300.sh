#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238300 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must configure audit tools with a mode of 0755 or less permissive.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238300_meta() {
    cat <<META_EOF
ID=V-238300
TITLE=The Ubuntu operating system must configure audit tools with a mode of 0755 or less permissive.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Protecting audit information also includes identifying and protecting the tools used to view and manipulate log data. Therefore, protecting audit tools is necessary to prevent unauthorized operation on audit information. 
 
Operating systems providing tools to interface with audit information will leverage user permissions and roles identifying the user accessing the tools and the corresponding rights the user enjoys in order to make access decisions regarding the access to audit tools. 
 
Audit tools include, but are not limited to, vendor-provided and open source audit tools needed to successfully view and manipulate audit information system activity and records. Audit tools include custom queries and report generators.

Satisfies: SRG-OS-000256-GPOS-00097, SRG-OS-000257-GPOS-00098false
META_EOF
}

V_238300_applicable() {
    return 0
}

V_238300_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system configures the audit tools to have a file permission of 0755 or less to prevent unauthorized access by running the following command: 
 
$ stat -c \"%n %a\" /sbin/auditctl /sbin/aureport /sbin/ausearch /sbin/autrace /sbin/auditd /sbin/audispd /sbin/augenrules 
 
/sbin/auditctl 755 
/sbin/aureport 755 
/sbin/ausearch 755 
/sbin/autrace 755 
/sbin/auditd 755 
/sbin/audispd 755 
/sbin/augenrules 755 
 
If any of the audit tools have a mode more permissive than 0755, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the audit tools on the Ubuntu operating system to be protected from unauthorized access by setting the correct permissive mode using the following command: 
 
$ sudo chmod 0755 [audit_tool] 
 
Replace \"[audit_tool]\" with the audit tool that does not have the correct permissions.
MANUAL_EOF
}

V_238300_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238300_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238300."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238300_verify() {
    V_238300_check
}
