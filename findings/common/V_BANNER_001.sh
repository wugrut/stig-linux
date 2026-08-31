#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_BANNER_001
# Title: Configure Warning Banner in /etc/issue and /etc/issue.net
# Target OS: RHEL 8/9/10, Ubuntu 20.04/22.04
# ==============================================================================

V_BANNER_001_meta() {
    cat <<EOF
ID=V-BANNER-001
TITLE=Configure Standard System Warning Banner
SEVERITY=MEDIUM
SUPPORTED_OS=rhel8,rhel9,rhel10,ubuntu20,ubuntu22
ROLLBACK_SUPPORT=yes
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=no
AFFECTED_FILES=/etc/issue,/etc/issue.net
AFFECTED_SERVICES=none
DESCRIPTION=The system must display an approved standard warning banner before granting local or remote access.
EOF
}

V_BANNER_001_applicable() {
    return 0
}

_v_banner_001_expected_text() {
    cat <<'BANNER_EOF'
You are accessing a U.S. Government (USG) Information System (IS) that is provided for USG-authorized use only.
By using this IS (which includes any device attached to this IS), you consent to the following conditions:
- The USG routinely intercepts and monitors communications on this IS for purposes including, but not limited to, penetration testing, COMSEC monitoring, network defense, quality control, and employee misconduct investigations.
- At any time, the USG may inspect and seize data stored on this IS.
- Communications using, or data stored on, this IS are not private, are subject to routine monitoring, interception, and search, and may be disclosed or used for any USG-authorized purpose.
- This IS includes security measures (e.g., authentication and access controls) to protect USG interests--not for your personal benefit or privacy.
- Notwithstanding the above, using this IS does not constitute consent to PM, LE or CI investigative searching or monitoring of the content of privileged communications, or work product, related to personal representation or services by attorneys, psychotherapists, or clergy, and their assistants. Such communications and work product are private and confidential. See User Agreement for details.
BANNER_EOF
}

V_BANNER_001_check() {
    local issue_compliant=false
    local issue_net_compliant=false

    if [[ -f "/etc/issue" ]] && grep -qi "authorized use only" "/etc/issue" 2>/dev/null && ! grep -qE "(\\v|\\r|\\m|\\s|\\n)" "/etc/issue" 2>/dev/null; then
        issue_compliant=true
    fi

    if [[ -f "/etc/issue.net" ]] && grep -qi "authorized use only" "/etc/issue.net" 2>/dev/null && ! grep -qE "(\\v|\\r|\\m|\\s|\\n)" "/etc/issue.net" 2>/dev/null; then
        issue_net_compliant=true
    fi

    if [[ "${issue_compliant}" == "true" && "${issue_net_compliant}" == "true" ]]; then
        echo "${STATUS_COMPLIANT}: Warning banner configured in /etc/issue and /etc/issue.net without OS escape sequences."
        return 0
    fi

    echo "${STATUS_OPEN}: Warning banner missing or contains OS release leaks (issue: ${issue_compliant}, issue.net: ${issue_net_compliant})."
    return 0
}

V_BANNER_001_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    log_info "V_BANNER_001" "Updating /etc/issue and /etc/issue.net warning banners"

    if [[ "${is_dry_run}" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Would backup and replace /etc/issue and /etc/issue.net with authorized banner text."
        return 0
    fi

    local banner_text
    banner_text="$(_v_banner_001_expected_text)"

    for target in "/etc/issue" "/etc/issue.net"; do
        local backup_path="none"
        if [[ -f "${target}" ]]; then
            backup_path="$(create_file_backup "${target}" "${run_id}" "V_BANNER_001")"
            local orig_sha orig_mode orig_owner
            orig_sha="$(calc_sha256 "${target}")"
            orig_mode="$(stat -c "%a" "${target}" 2>/dev/null || echo "0644")"
            orig_owner="$(stat -c "%u:%g" "${target}" 2>/dev/null || echo "0:0")"
            tx_record_file "${run_id}" "V_BANNER_001" "${target}" "${backup_path}" "${orig_sha}" "${orig_mode}" "${orig_owner}"
        fi

        echo "${banner_text}" > "${target}"
        chmod 0644 "${target}"
        chown root:root "${target}" 2>/dev/null || true
    done

    echo "${STATUS_REMEDIATED}: Configured warning banner in /etc/issue and /etc/issue.net."
    return 0
}

V_BANNER_001_verify() {
    V_BANNER_001_check
}
