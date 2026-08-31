#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_238249 (Imported from DISA STIG XCCDF)
# Title: The Ubuntu operating system must be configured so that audit configuration files are not write-accessible by unauthorized users.
# Severity: MEDIUM
# Target OS: ubuntu20
# ==============================================================================

V_238249_meta() {
    cat <<META_EOF
ID=V-238249
TITLE=The Ubuntu operating system must be configured so that audit configuration files are not write-accessible by unauthorized users.
SEVERITY=MEDIUM
SUPPORTED_OS=ubuntu20
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=Without the capability to restrict which roles and individuals can select which events are audited, unauthorized personnel may be able to prevent the auditing of critical events. 
 
Misconfigured audits may degrade the system's performance by overwhelming the audit log. Misconfigured audits may also make it more difficult to establish, correlate, and investigate the events relating to an incident or identify those responsible for one.false
META_EOF
}

V_238249_applicable() {
    return 0
}

V_238249_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
Verify that \"/etc/audit/audit.rules\", \"/etc/audit/rules.d/*\", and \"/etc/audit/auditd.conf\" files have a mode of \"0640\" or less permissive by using the following command: 
 
$ sudo ls -al /etc/audit/ /etc/audit/rules.d/ 
 
/etc/audit/: 
 
-rw-r-----   1 root root   804 Nov 25 11:01 auditd.conf 
 
-rw-r-----   1 root root  9128 Dec 27 09:56 audit.rules 
 
-rw-r-----   1 root root  9373 Dec 27 09:56 audit.rules.prev 
 
-rw-r-----   1 root root   127 Feb  7  2018 audit-stop.rules 
 
drwxr-x---   2 root root  4096 Dec 27 09:56 rules.d 
 
/etc/audit/rules.d/: 
 
-rw-r----- 1 root root 10357 Dec 27 09:56 stig.rules 
 
If \"/etc/audit/audit.rule\",\"/etc/audit/rules.d/*\", or \"/etc/audit/auditd.conf\" file have a mode more permissive than \"0640\", this is a finding.

DISA STIG REMEDIATION FIX TEXT:
Configure \"/etc/audit/audit.rules\", \"/etc/audit/rules.d/*\", and \"/etc/audit/auditd.conf\" files to have a mode of \"0640\" by using the following command: 
 
$ sudo chmod -R 0640 /etc/audit/audit*.{rules,conf} /etc/audit/rules.d/*
MANUAL_EOF
}

V_238249_check() {
    echo "${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

V_238249_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ "$is_dry_run" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Manual remediation required for V-238249."
        return 0
    fi

    echo "${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

V_238249_verify() {
    V_238249_check
}
