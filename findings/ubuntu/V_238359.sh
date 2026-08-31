#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238359 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system's Advance Package Tool (APT) must be configured to prevent the installation of patches, service packs, device drivers, or Ubuntu operating system components without verification they have been digitally signed using a certificate that is recognized and approved by the organization.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238359_meta() {
    cat <<META_EOF
ID=V-238359
TITLE=The Ubuntu operating system's Advance Package Tool (APT) must be configured to prevent the installation of patches, service packs, device drivers, or Ubuntu operating system components without verification they have been digitally signed using a certificate that is recognized and approved by the organization.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Changes to any software components can have significant effects on the overall security of the operating system. This requirement ensures the software has not been tampered with and that it has been provided by a trusted vendor. 
 
Accordingly, patches, service packs, device drivers, or operating system components must be signed with a certificate recognized and approved by the organization. 
 
Verifying the authenticity of the software prior to installation validates the integrity of the patch or upgrade received from a vendor. This ensures the software has not been tampered with and that it has been provided by a trusted vendor. Self-signed certificates are disallowed by this requirement. The operating system should not have to verify the software again. This requirement does not mandate DoD certificates for this purpose; however, the certificate used to verify the software must be from an approved CA.false
META_EOF
}

V_238359_applicable() {
    return 0
}

V_238359_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that APT is configured to prevent the installation of patches, service packs, device drivers, or Ubuntu operating system components without verification they have been digitally signed using a certificate that is recognized and approved by the organization. 
 
Check that the \"AllowUnauthenticated\" variable is not set at all or is set to \"false\" with the following command: 
 
$ grep AllowUnauthenticated /etc/apt/apt.conf.d/* 
/etc/apt/apt.conf.d/01-vendor-Ubuntu:APT::Get::AllowUnauthenticated \"false\"; 
 
If any of the files returned from the command with \"AllowUnauthenticated\" are set to \"true\", this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure APT to prevent the installation of patches, service packs, device drivers, or Ubuntu operating system components without verification they have been digitally signed using a certificate that is recognized and approved by the organization. 
 
Remove/update any APT configuration files that contain the variable \"AllowUnauthenticated\" to \"false\", or remove \"AllowUnauthenticated\" entirely from each file. Below is an example of setting the \"AllowUnauthenticated\" variable to \"false\": 
 
APT::Get::AllowUnauthenticated \"false\";
MANUAL_EOF
}

V_238359_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238359_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238359."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238359_verify() {
    V_238359_check
}
