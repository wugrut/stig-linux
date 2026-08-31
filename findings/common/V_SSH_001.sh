#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_SSH_001
# Title: Disable SSH Root Login (PermitRootLogin no)
# Target OS: RHEL 8/9/10, Ubuntu 20.04/22.04
# ==============================================================================

V_SSH_001_meta() {
    cat <<EOF
ID=V-SSH-001
TITLE=Disable Remote SSH Root Login
SEVERITY=HIGH
SUPPORTED_OS=rhel8,rhel9,rhel10,ubuntu20,ubuntu22
ROLLBACK_SUPPORT=yes
REBOOT_REQUIRED=no
SERVICE_RESTART=yes
MANUAL_REVIEW=no
AFFECTED_FILES=/etc/ssh/sshd_config,/etc/ssh/sshd_config.d/01-stig.conf
AFFECTED_SERVICES=sshd,ssh
DESCRIPTION=PermitRootLogin must be configured to 'no' to prevent direct remote root authentication over SSH.
EOF
}

V_SSH_001_applicable() {
    # Applicable if openssh-server / sshd binary exists on host
    if command -v sshd >/dev/null 2>&1 || [[ -f "/etc/ssh/sshd_config" ]]; then
        return 0
    fi
    return 1
}

_v_ssh_001_get_config_file() {
    if [[ "${DETECTED_OS_FAMILY}" == "rhel" ]]; then
        case "${DETECTED_OS_TARGET}" in
            rhel8)  rhel8_get_sshd_target_file ;;
            rhel9)  rhel9_get_sshd_target_file ;;
            rhel10) rhel10_get_sshd_target_file ;;
            *)      echo "/etc/ssh/sshd_config" ;;
        esac
    elif [[ "${DETECTED_OS_FAMILY}" == "ubuntu" ]]; then
        case "${DETECTED_OS_TARGET}" in
            ubuntu20) ubuntu20_get_sshd_target_file ;;
            ubuntu22) ubuntu22_get_sshd_target_file ;;
            *)        echo "/etc/ssh/sshd_config" ;;
        esac
    else
        echo "/etc/ssh/sshd_config"
    fi
}

V_SSH_001_check() {
    local cfg_file
    cfg_file="$(_v_ssh_001_get_config_file)"

    if [[ ! -f "${cfg_file}" && ! -f "/etc/ssh/sshd_config" ]]; then
        echo "${STATUS_NOT_APPLICABLE}: SSH configuration file not found."
        return 0
    fi

    # Check effective setting in configuration files
    # STIG requires PermitRootLogin no (case-insensitive)
    local match=""
    if [[ -d "/etc/ssh/sshd_config.d" ]]; then
        match="$(grep -rEih "^[[:space:]]*PermitRootLogin[[:space:]]+no" /etc/ssh/sshd_config /etc/ssh/sshd_config.d/*.conf 2>/dev/null | tail -n1 || true)"
    else
        match="$(grep -Eih "^[[:space:]]*PermitRootLogin[[:space:]]+no" /etc/ssh/sshd_config 2>/dev/null | tail -n1 || true)"
    fi

    # Check if there is an explicit prohibited setting (e.g. PermitRootLogin yes)
    local bad_match=""
    if [[ -d "/etc/ssh/sshd_config.d" ]]; then
        bad_match="$(grep -rEih "^[[:space:]]*PermitRootLogin[[:space:]]+(yes|prohibit-password|without-password)" /etc/ssh/sshd_config /etc/ssh/sshd_config.d/*.conf 2>/dev/null | tail -n1 || true)"
    else
        bad_match="$(grep -Eih "^[[:space:]]*PermitRootLogin[[:space:]]+(yes|prohibit-password|without-password)" /etc/ssh/sshd_config 2>/dev/null | tail -n1 || true)"
    fi

    if [[ -n "${match}" && -z "${bad_match}" ]]; then
        echo "${STATUS_COMPLIANT}: PermitRootLogin is set to 'no'."
        return 0
    fi

    echo "${STATUS_OPEN}: PermitRootLogin is not set to 'no' (Found: '${bad_match:-default/unset}')."
    return 0
}

V_SSH_001_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"
    local cfg_file
    cfg_file="$(_v_ssh_001_get_config_file)"

    log_info "V_SSH_001" "Configuring PermitRootLogin no in '${cfg_file}'"

    if [[ "${is_dry_run}" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Would set PermitRootLogin no in ${cfg_file} and reload sshd."
        return 0
    fi

    # Snapshot current file
    local backup_path="none"
    if [[ -f "${cfg_file}" ]]; then
        backup_path="$(create_file_backup "${cfg_file}" "${run_id}" "V_SSH_001")"
        local orig_sha orig_mode orig_owner
        orig_sha="$(calc_sha256 "${cfg_file}")"
        orig_mode="$(stat -c "%a" "${cfg_file}" 2>/dev/null || echo "0600")"
        orig_owner="$(stat -c "%u:%g" "${cfg_file}" 2>/dev/null || echo "0:0")"
        tx_record_file "${run_id}" "V_SSH_001" "${cfg_file}" "${backup_path}" "${orig_sha}" "${orig_mode}" "${orig_owner}"
    fi

    ensure_dir "$(dirname "${cfg_file}")" 0755
    touch "${cfg_file}" 2>/dev/null || true

    # Clean existing PermitRootLogin directives from target config and set new
    if grep -qE "^[[:space:]]*#?[[:space:]]*PermitRootLogin" "${cfg_file}" 2>/dev/null; then
        sed -i -E "s|^[[:space:]]*#?[[:space:]]*PermitRootLogin.*|PermitRootLogin no|" "${cfg_file}"
    else
        echo "PermitRootLogin no" >> "${cfg_file}"
    fi
    chmod 0600 "${cfg_file}" 2>/dev/null || true

    # Safe validation and reload
    if [[ "${DETECTED_OS_FAMILY}" == "rhel" ]]; then
        rhel_reload_sshd || log_warn "V_SSH_001" "Could not reload sshd."
    elif [[ "${DETECTED_OS_FAMILY}" == "ubuntu" ]]; then
        ubuntu_reload_sshd || log_warn "V_SSH_001" "Could not reload sshd."
    fi

    echo "${STATUS_REMEDIATED}: Set PermitRootLogin no in ${cfg_file}."
    return 0
}

V_SSH_001_verify() {
    V_SSH_001_check
}
