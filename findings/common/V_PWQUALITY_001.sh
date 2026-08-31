#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_PWQUALITY_001
# Title: Configure Password Complexity Requirements (/etc/security/pwquality.conf)
# Target OS: RHEL 8/9/10, Ubuntu 20.04/22.04
# ==============================================================================

V_PWQUALITY_001_meta() {
    cat <<EOF
ID=V-PWQUALITY-001
TITLE=Configure Password Complexity and Minimum Length
SEVERITY=HIGH
SUPPORTED_OS=rhel8,rhel9,rhel10,ubuntu20,ubuntu22
ROLLBACK_SUPPORT=yes
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=no
AFFECTED_FILES=/etc/security/pwquality.conf,/etc/security/pwquality.conf.d/01-stig.conf
AFFECTED_SERVICES=none
DESCRIPTION=Enforce password complexity standards: minlen=14, dcredit=-1, ucredit=-1, lcredit=-1, ocredit=-1, difok=8, enforce_for_root.
EOF
}

V_PWQUALITY_001_applicable() {
    [[ -f "/etc/security/pwquality.conf" ]] || [[ -d "/etc/security/pwquality.conf.d" ]] || command -v pwscore >/dev/null 2>&1
}

_v_pwquality_001_get_target() {
    if [[ -d "/etc/security/pwquality.conf.d" ]]; then
        echo "/etc/security/pwquality.conf.d/01-stig.conf"
    else
        echo "/etc/security/pwquality.conf"
    fi
}

V_PWQUALITY_001_check() {
    local target_file
    target_file="$(_v_pwquality_001_get_target)"

    if [[ ! -f "/etc/security/pwquality.conf" && ! -d "/etc/security/pwquality.conf.d" ]]; then
        echo "${STATUS_NOT_APPLICABLE}: libpwquality configuration not present on system."
        return 0
    fi

    # Read active key-values across pwquality configs
    local minlen dcredit ucredit lcredit ocredit difok
    minlen="$(grep -rhE "^[[:space:]]*minlen[[:space:]]*=" /etc/security/pwquality.conf /etc/security/pwquality.conf.d/*.conf 2>/dev/null | tail -n1 | awk -F'=' '{print $2}' | xargs || echo "unset")"
    dcredit="$(grep -rhE "^[[:space:]]*dcredit[[:space:]]*=" /etc/security/pwquality.conf /etc/security/pwquality.conf.d/*.conf 2>/dev/null | tail -n1 | awk -F'=' '{print $2}' | xargs || echo "unset")"
    ucredit="$(grep -rhE "^[[:space:]]*ucredit[[:space:]]*=" /etc/security/pwquality.conf /etc/security/pwquality.conf.d/*.conf 2>/dev/null | tail -n1 | awk -F'=' '{print $2}' | xargs || echo "unset")"
    lcredit="$(grep -rhE "^[[:space:]]*lcredit[[:space:]]*=" /etc/security/pwquality.conf /etc/security/pwquality.conf.d/*.conf 2>/dev/null | tail -n1 | awk -F'=' '{print $2}' | xargs || echo "unset")"
    ocredit="$(grep -rhE "^[[:space:]]*ocredit[[:space:]]*=" /etc/security/pwquality.conf /etc/security/pwquality.conf.d/*.conf 2>/dev/null | tail -n1 | awk -F'=' '{print $2}' | xargs || echo "unset")"

    if [[ "${minlen}" -ge 14 2>/dev/null ]] && [[ "${dcredit}" -le -1 2>/dev/null ]] && [[ "${ucredit}" -le -1 2>/dev/null ]] && [[ "${lcredit}" -le -1 2>/dev/null ]] && [[ "${ocredit}" -le -1 2>/dev/null ]]; then
        echo "${STATUS_COMPLIANT}: pwquality complexity parameters are strictly configured (minlen: ${minlen})."
        return 0
    fi

    echo "${STATUS_OPEN}: Inadequate password complexity (minlen: ${minlen}, dcredit: ${dcredit}, ucredit: ${ucredit}, lcredit: ${lcredit}, ocredit: ${ocredit})."
    return 0
}

V_PWQUALITY_001_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"
    local target_file
    target_file="$(_v_pwquality_001_get_target)"

    log_info "V_PWQUALITY_001" "Configuring password complexity parameters in ${target_file}"

    if [[ "${is_dry_run}" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Would write minlen=14, dcredit=-1, ucredit=-1, lcredit=-1, ocredit=-1, difok=8 to ${target_file}."
        return 0
    fi

    local backup_path="none"
    if [[ -f "${target_file}" ]]; then
        backup_path="$(create_file_backup "${target_file}" "${run_id}" "V_PWQUALITY_001")"
        local orig_sha orig_mode orig_owner
        orig_sha="$(calc_sha256 "${target_file}")"
        orig_mode="$(stat -c "%a" "${target_file}" 2>/dev/null || echo "0644")"
        orig_owner="$(stat -c "%u:%g" "${target_file}" 2>/dev/null || echo "0:0")"
        tx_record_file "${run_id}" "V_PWQUALITY_001" "${target_file}" "${backup_path}" "${orig_sha}" "${orig_mode}" "${orig_owner}"
    fi

    ensure_dir "$(dirname "${target_file}")" 0755

    cat <<EOF > "${target_file}"
# STIG Password Quality Configuration
minlen = 14
dcredit = -1
ucredit = -1
lcredit = -1
ocredit = -1
difok = 8
minclass = 4
maxrepeat = 3
maxclassrepeat = 4
enforce_for_root
EOF
    chmod 0644 "${target_file}"
    chown root:root "${target_file}" 2>/dev/null || true

    echo "${STATUS_REMEDIATED}: Configured strict pwquality rules in ${target_file}."
    return 0
}

V_PWQUALITY_001_verify() {
    V_PWQUALITY_001_check
}
