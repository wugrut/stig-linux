#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238309 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must generate audit records for privileged activities, nonlocal maintenance, diagnostic sessions and other system-level access.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238309_meta() {
    cat <<META_EOF
ID=V-238309
TITLE=The Ubuntu operating system must generate audit records for privileged activities, nonlocal maintenance, diagnostic sessions and other system-level access.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=If events associated with nonlocal administrative access or diagnostic sessions are not logged, a major tool for assessing and investigating attacks would not be available. 
 
This requirement addresses auditing-related issues associated with maintenance tools used specifically for diagnostic and repair actions on organizational information systems. 
 
Nonlocal maintenance and diagnostic activities are those activities conducted by individuals communicating through a network, either an external network (e.g., the internet) or an internal network. Local maintenance and diagnostic activities are those activities carried out by individuals physically present at the information system or information system component and not communicating across a network connection. 
 
This requirement applies to hardware/software diagnostic test equipment or tools. This requirement does not cover hardware/software components that may support information system maintenance, yet are a part of the system, for example, the software implementing \"ping,\" \"ls,\" \"ipconfig,\" or the hardware and software implementing the monitoring port of an Ethernet switch.

Satisfies: SRG-OS-000392-GPOS-00172, SRG-OS-000471-GPOS-00215false
META_EOF
}

V_238309_applicable() {
    return 0
}

V_238309_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the Ubuntu operating system audits activities performed during nonlocal maintenance and diagnostic sessions. 
 
Check the currently configured audit rules with the following command: 
 
$ sudo auditctl -l | grep sudo.log 
 
-w /var/log/sudo.log -p wa -k maintenance 
 
If the command does not return lines that match the example or the lines are commented out, this is a finding. 
 
Note: The \"-k\" allows for specifying an arbitrary identifier, and the string after it does not need to match the example output above.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to audit activities performed during nonlocal maintenance and diagnostic sessions. 
 
Add or update the following rules in the \"/etc/audit/rules.d/stig.rules\" file: 
 
-w /var/log/sudo.log -p wa -k maintenance 
  
To reload the rules file, issue the following command: 
 
$ sudo augenrules --load
MANUAL_EOF
}

V_238309_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238309_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238309."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238309_verify() {
    V_238309_check
}
