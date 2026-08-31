#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238360 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must be configured to use AppArmor.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238360_meta() {
    cat <<META_EOF
ID=V-238360
TITLE=The Ubuntu operating system must be configured to use AppArmor.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Control of program execution is a mechanism used to prevent execution of unauthorized programs. Some operating systems may provide a capability that runs counter to the mission or provides users with functionality that exceeds mission requirements. This includes functions and services installed at the operating system-level. 
 
Some of the programs, installed by default, may be harmful or may not be necessary to support essential organizational operations (e.g., key missions, functions). Removal of executable programs is not always possible; therefore, establishing a method of preventing program execution is critical to maintaining a secure system baseline. 
 
Methods for complying with this requirement include restricting execution of programs in certain environments, while preventing execution in other environments; or limiting execution of certain program functionality based on organization-defined criteria (e.g., privileges, subnets, sandboxed environments, or roles).

Satisfies: SRG-OS-000368-GPOS-00154, SRG-OS-000312-GPOS-00122, SRG-OS-000312-GPOS-00123, SRG-OS-000312-GPOS-00124, SRG-OS-000324-GPOS-00125, SRG-OS-000370-GPOS-00155false
META_EOF
}

V_238360_applicable() {
    return 0
}

V_238360_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify the operating system prevents program execution in accordance with local policies. 
 
Check that AppArmor is installed and active by running the following command, 
 
$ dpkg -l | grep apparmor 
 
If the \"apparmor\" package is not installed,Â this is a finding. 
 
$ systemctl is-active apparmor.service 
 
active 
 
If \"active\" is not returned, this is a finding. 
 
$ systemctl is-enabled apparmor.service 
 
enabled 
 
If \"enabled\" is not returned, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Install \"AppArmor\" (if it is not installed) with the following command: 
 
$ sudo apt-get install apparmor 
 
$ sudo systemctl enable apparmor.service 
 
Start \"apparmor\" with the following command: 
 
$ sudo systemctl start apparmor.service 
 
Note: AppArmor must have properly configured profiles for applications and home directories. All configurations will be based on the actual system setup and organization and normally are on a per role basis. See the AppArmor documentation for more information on configuring profiles.
MANUAL_EOF
}

V_238360_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238360_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238360."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238360_verify() {
    V_238360_check
}
