#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238301 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must configure audit tools to be owned by root.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238301_meta() {
    cat <<META_EOF
ID=V-238301
TITLE=The Ubuntu operating system must configure audit tools to be owned by root.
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

V_238301_applicable() {
    return 0
}

V_238301_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system configures the audit tools to be owned by root to prevent any unauthorized access. 
 
Check the ownership by running the following command: 
 
$ stat -c \"%n %U\" /sbin/auditctl /sbin/aureport /sbin/ausearch /sbin/autrace /sbin/auditd /sbin/audispd /sbin/augenrules 
 
/sbin/auditctl root 
/sbin/aureport root 
/sbin/ausearch root 
/sbin/autrace root 
/sbin/auditd root 
/sbin/audispd root 
/sbin/augenrules root 
 
If any of the audit tools are not owned by root, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the audit tools on the Ubuntu operating system to be protected from unauthorized access by setting the file owner as  root using the following command: 
 
$ sudo chown root [audit_tool] 
 
Replace \"[audit_tool]\" with each audit tool not owned by root.
MANUAL_EOF
}

V_238301_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238301_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238301."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238301_verify() {
    V_238301_check
}
