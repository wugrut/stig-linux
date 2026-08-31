#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238358 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must notify designated personnel if baseline configurations are changed in an unauthorized manner. The file integrity tool must notify the System Administrator when changes to the baseline configuration or anomalies in the oper
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238358_meta() {
    cat <<META_EOF
ID=V-238358
TITLE=The Ubuntu operating system must notify designated personnel if baseline configurations are changed in an unauthorized manner. The file integrity tool must notify the System Administrator when changes to the baseline configuration or anomalies in the oper
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Unauthorized changes to the baseline configuration could make the system vulnerable to various attacks or allow unauthorized access to the operating system. Changes to operating system configurations can have unintended side effects, some of which may be relevant to security. 
 
Detecting such changes and providing an automated response can help avoid unintended, negative consequences that could ultimately affect the security state of the operating system. The operating system's IMO/ISSO and SAs must be notified via email and/or monitoring system trap when there is an unauthorized modification of a configuration item.false
META_EOF
}

V_238358_applicable() {
    return 0
}

V_238358_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that Advanced Intrusion Detection Environment (AIDE) notifies the System Administrator
 when anomalies in the operation of any security functions are discovered with the following command: 
 
$ grep SILENTREPORTS /etc/default/aide 
 
SILENTREPORTS=no 
 
If SILENTREPORTS is commented out, this is a finding. 
 
If SILENTREPORTS is set to \"yes\", this is a finding. 
 
If SILENTREPORTS is not set to \"no\", this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure the Ubuntu operating system to notify designated personnel if baseline configurations are changed in an unauthorized manner. 
 
Modify the \"SILENTREPORTS\" parameter in the \"/etc/default/aide\" file with a value of \"no\" if it does not already exist.
MANUAL_EOF
}

V_238358_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238358_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238358."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238358_verify() {
    V_238358_check
}
