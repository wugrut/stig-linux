#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238356 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must, for networked systems, compare internal information system clocks at least every 24 hours with a server which is synchronized to one of the redundant United States Naval Observatory (USNO) time servers, or a time server designated for the appropriate DoD network (NIPRNet/SIPRNet), and/or the Global Positioning System (GPS).
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238356_meta() {
    cat <<META_EOF
ID=V-238356
TITLE=The Ubuntu operating system must, for networked systems, compare internal information system clocks at least every 24 hours with a server which is synchronized to one of the redundant United States Naval Observatory (USNO) time servers, or a time server designated for the appropriate DoD network (NIPRNet/SIPRNet), and/or the Global Positioning System (GPS).
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Inaccurate time stamps make it more difficult to correlate events and can lead to an inaccurate analysis. Determining the correct time a particular event occurred on a system is critical when conducting forensic analysis and investigating system events. Sources outside the configured acceptable allowance (drift) may be inaccurate. 
 
Synchronizing internal information system clocks provides uniformity of time stamps for information systems with multiple system clocks and systems connected over a network. 
 
Organizations should consider endpoints that may not have regular access to the authoritative time server (e.g., mobile, teleworking, and tactical endpoints).false
META_EOF
}

V_238356_applicable() {
    return 0
}

V_238356_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
If the system is not networked, this requirement is Not Applicable. 
 
The system clock must be configured to compare the system clock at least every 24 hours to the authoritative time source. 
 
Check the value of \"maxpoll\" in the \"/etc/chrony/chrony.conf\" file with the following command: 
 
$ sudo  grep  maxpoll /etc/chrony/chrony.conf 
server tick.usno.navy.mil iburst maxpoll 17 
 
If \"maxpoll\" is not set to \"17\" or does not exist, this is a finding. 
 
Verify that the \"chrony.conf\" file is configured to an authoritative DoD time source by running the following command: 
 
$ grep -i server /etc/chrony/chrony.conf 
server tick.usno.navy.mil iburst maxpoll 17 
server tock.usno.navy.mil iburst maxpoll 17 
server ntp2.usno.navy.mil iburst maxpoll 17 
 
If the parameter \"server\" is not set, is not set to an authoritative DoD time source, or is commented out, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
If the system is not networked, this requirement is Not Applicable. 
 
To configure the system clock to compare the system clock at least every 24 hours to the authoritative time source, edit the \"/etc/chrony/chrony.conf\" file. Add or correct the following lines, by replacing \"[source]\" in the following line with an authoritative DoD time source: 
 
server [source] iburst maxpoll = 17 
 
If the \"chrony\" service was running and the value of \"maxpoll\" or \"server\" was updated, the service must be restarted using the following command: 
 
$ sudo systemctl restart chrony.service
MANUAL_EOF
}

V_238356_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238356_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238356."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238356_verify() {
    V_238356_check
}
