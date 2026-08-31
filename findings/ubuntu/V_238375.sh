#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238375 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must disable all wireless network adapters.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238375_meta() {
    cat <<META_EOF
ID=V-238375
TITLE=The Ubuntu operating system must disable all wireless network adapters.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Without protection of communications with wireless peripherals, confidentiality and integrity may be compromised because unprotected communications can be intercepted and either read, altered, or used to compromise the operating system. 
 
This requirement applies to wireless peripheral technologies (e.g., wireless mice, keyboards, displays, etc.) used with an operating system. Wireless peripherals (e.g., Wi-Fi/Bluetooth/IR Keyboards, Mice, and Pointing Devices and Near Field Communications [NFC]) present a unique challenge by creating an open, unsecured port on a computer. Wireless peripherals must meet DoD requirements for wireless data transmission and be approved for use by the AO. Even though some wireless peripherals, such as mice and pointing devices, do not ordinarily carry information that need to be protected, modification of communications with these wireless peripherals may be used to compromise the operating system. Communication paths outside the physical protection of a controlled boundary are exposed to the possibility of interception and modification. 
 
Protecting the confidentiality and integrity of communications with wireless peripherals can be accomplished by physical means (e.g., employing physical barriers to wireless radio frequencies) or by logical means (e.g., employing cryptographic techniques). If physical means of protection are employed, then logical means (cryptography) do not have to be employed, and vice versa. If the wireless peripheral is only passing telemetry data, encryption of the data may not be required.false
META_EOF
}

V_238375_applicable() {
    return 0
}

V_238375_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Note: This requirement is Not Applicable for systems that do not have physical wireless network radios. 
 
Verify that there are no wireless interfaces configured on the system with the following command: 
 
$ ls -L -d /sys/class/net/*/wireless | xargs dirname | xargs basename 
 
If a wireless interface is configured and has not been documented and approved by the ISSO, this is a finding.

DISA STIG REMEDIATION FIX TEXT:
List all the wireless interfaces with the following command: 
 
$ ls -L -d /sys/class/net/*/wireless | xargs dirname | xargs basename 
 
For each interface, configure the system to disable wireless network interfaces with the following command: 
 
$ sudo ifdown  
 
For each interface listed, find their respective module with the following command: 
 
$ basename $(readlink -f /sys/class/net//device/driver) 
 
where  must be substituted by the actual interface name. 
 
Create a file in the \"/etc/modprobe.d\" directory and for each module, add the following line: 
 
install  /bin/true 
 
For each module from the system, execute the  following command to remove it: 
 
$ sudo modprobe -r 
MANUAL_EOF
}

V_238375_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238375_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238375."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238375_verify() {
    V_238375_check
}
