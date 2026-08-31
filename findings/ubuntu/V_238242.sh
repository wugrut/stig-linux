#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238242 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must generate audit records for all account creations, modifications, disabling, and termination events that affect /etc/opasswd.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238242_meta() {
    cat <<META_EOF
ID=V-238242
TITLE=The Ubuntu operating system must generate audit records for all account creations, modifications, disabling, and termination events that affect /etc/opasswd.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Once an attacker establishes access to a system, the attacker often attempts to create a persistent method of reestablishing access. One way to accomplish this is for the attacker to create an account. Auditing account creation actions provides logging that can be used for forensic purposes. 
 
To address access requirements, many operating systems may be integrated with enterprise level authentication/access/auditing mechanisms that meet or exceed access control policy requirements. 

Satisfies: SRG-OS-000004-GPOS-00004, SRG-OS-000239-GPOS-00089, SRG-OS-000240-GPOS-00090, SRG-OS-000241-GPOS-00091, SRG-OS-000303-GPOS-00120, SRG-OS-000458-GPOS-00203, SRG-OS-000476-GPOS-00221false
META_EOF
}

V_238242_applicable() {
    return 0
}

V_238242_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system generates audit records for all account creations, modifications, disabling, and termination events that affect \"/etc/security/opasswd\". 
 
Check the currently configured audit rules with the following command: 
 
$ sudo auditctl -l | grep opasswd 
 
-w /etc/security/opasswd -p wa -k usergroup_modification 
 
If the command does not return a line that matches the example or the line is commented out, this is a finding. 
 
Note: The \"-k\" allows for specifying an arbitrary identifier, and the string after it does not need to match the example output above.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to generate audit records for all account creations, modifications, disabling, and termination events that affect \"/etc/security/opasswd\". 
 
Add or update the following rule to \"/etc/audit/rules.d/stig.rules\": 
 
-w /etc/security/opasswd -p wa -k usergroup_modification 
  
To reload the rules file, issue the following command: 
 
$ sudo augenrules --load
MANUAL_EOF
}

V_238242_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238242_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238242."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238242_verify() {
    V_238242_check
}
