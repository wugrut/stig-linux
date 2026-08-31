#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/platform_ubuntu_common.sh
# Shared helper functions for Ubuntu / Debian-family distributions.
# ==============================================================================

UBUNTU_SYSCTL_STIG_FILE="/etc/sysctl.d/99-stig.conf"
UBUNTU_SSHD_CONFIG_FILE="/etc/ssh/sshd_config"
UBUNTU_SSHD_CONFIG_DIR="/etc/ssh/sshd_config.d"

# Validates SSH daemon configuration syntax
ubuntu_validate_sshd_config() {
    if command -v sshd >/dev/null 2>&1; then
        sshd -t >/dev/null 2>&1
        return $?
    fi
    return 0
}

# Reloads or restarts SSH service safely after configuration validation
ubuntu_reload_sshd() {
    if ! ubuntu_validate_sshd_config; then
        log_error "ubuntu_common" "sshd config validation failed (sshd -t). Aborting reload."
        return 1
    fi

    # Ubuntu service can be named 'ssh' or 'sshd'
    local svc="ssh"
    if ! systemctl list-unit-files ssh.service >/dev/null 2>&1 && systemctl list-unit-files sshd.service >/dev/null 2>&1; then
        svc="sshd"
    fi

    if systemctl is-active --quiet "${svc}" 2>/dev/null; then
        log_info "ubuntu_common" "Reloading ${svc} daemon..."
        systemctl reload "${svc}" 2>/dev/null || systemctl restart "${svc}" 2>/dev/null || true
    fi
    return 0
}

# Queries if a package is installed via dpkg
ubuntu_is_pkg_installed() {
    local pkg_name="$1"
    dpkg -s "${pkg_name}" 2>/dev/null | grep -q "Status: install ok installed"
}

# Queries systemd service enabled state
ubuntu_is_service_enabled() {
    local svc_name="$1"
    systemctl is-enabled "${svc_name}" >/dev/null 2>&1
}

# Queries systemd service active state
ubuntu_is_service_active() {
    local svc_name="$1"
    systemctl is-active --quiet "${svc_name}" 2>/dev/null
}

# Safely disables and stops a service
ubuntu_disable_service() {
    local svc_name="$1"
    local run_id="${2:-}"
    local finding_id="${3:-}"

    local orig_enabled="unknown"
    local orig_active="unknown"

    if systemctl is-enabled "${svc_name}" >/dev/null 2>&1; then
        orig_enabled="enabled"
    else
        orig_enabled="disabled"
    fi

    if systemctl is-active --quiet "${svc_name}" 2>/dev/null; then
        orig_active="active"
    else
        orig_active="inactive"
    fi

    if [[ -n "${run_id}" ]]; then
        tx_record_service "${run_id}" "${finding_id}" "${svc_name}" "${orig_enabled}" "${orig_active}"
    fi

    systemctl stop "${svc_name}" 2>/dev/null || true
    systemctl disable "${svc_name}" 2>/dev/null || true
    systemctl mask "${svc_name}" 2>/dev/null || true
}

# Sets a persistent sysctl parameter and applies it live
ubuntu_set_sysctl() {
    local key="$1"
    local val="$2"
    local run_id="${3:-}"
    local finding_id="${4:-}"
    local conf_file="${5:-${UBUNTU_SYSCTL_STIG_FILE}}"

    local current_val
    current_val="$(sysctl -n "${key}" 2>/dev/null || echo "unknown")"

    if [[ "${current_val}" == "${val}" ]] && [[ -f "${conf_file}" ]] && grep -qE "^[[:space:]]*${key}[[:space:]]*=[[:space:]]*${val}" "${conf_file}" 2>/dev/null; then
        log_debug "ubuntu_common" "Sysctl '${key}' is already set to '${val}'."
        return 0
    fi

    local backup_path="none"
    if [[ -n "${run_id}" ]]; then
        backup_path="$(create_file_backup "${conf_file}" "${run_id}" "${finding_id}")"
        tx_record_sysctl "${run_id}" "${finding_id}" "${key}" "${current_val}" "${val}" "${conf_file}" "${backup_path}"
    fi

    ensure_dir "$(dirname "${conf_file}")" 0755
    touch "${conf_file}" 2>/dev/null || true

    if grep -qE "^[[:space:]]*${key}[[:space:]]*=" "${conf_file}" 2>/dev/null; then
        sed -i -E "s|^[[:space:]]*${key}[[:space:]]*=.*|${key} = ${val}|" "${conf_file}"
    else
        echo "${key} = ${val}" >> "${conf_file}"
    fi

    sysctl -w "${key}=${val}" >/dev/null 2>&1 || true
}
