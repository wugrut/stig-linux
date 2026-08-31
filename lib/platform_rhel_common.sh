#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/platform_rhel_common.sh
# Shared helper functions for RHEL-family distributions (RHEL 8, 9, 10, Rocky, Alma, CentOS).
# ==============================================================================

# RHEL Sysctl persistent file
RHEL_SYSCTL_STIG_FILE="/etc/sysctl.d/99-stig.conf"
RHEL_SSHD_CONFIG_FILE="/etc/ssh/sshd_config"
RHEL_SSHD_CONFIG_DIR="/etc/ssh/sshd_config.d"

# Validates SSH daemon configuration syntax
rhel_validate_sshd_config() {
    if command -v sshd >/dev/null 2>&1; then
        sshd -t >/dev/null 2>&1
        return $?
    fi
    return 0
}

# Reloads or restarts SSH service safely after configuration validation
rhel_reload_sshd() {
    if ! rhel_validate_sshd_config; then
        log_error "rhel_common" "sshd config validation failed (sshd -t). Aborting sshd reload."
        return 1
    fi

    if systemctl is-active --quiet sshd 2>/dev/null; then
        log_info "rhel_common" "Reloading sshd daemon..."
        systemctl reload sshd 2>/dev/null || systemctl restart sshd 2>/dev/null || true
    fi
    return 0
}

# Queries if a package is installed via RPM
rhel_is_pkg_installed() {
    local pkg_name="$1"
    rpm -q "${pkg_name}" >/dev/null 2>&1
}

# Queries systemd service enabled state
rhel_is_service_enabled() {
    local svc_name="$1"
    systemctl is-enabled "${svc_name}" >/dev/null 2>&1
}

# Queries systemd service active state
rhel_is_service_active() {
    local svc_name="$1"
    systemctl is-active --quiet "${svc_name}" 2>/dev/null
}

# Safely disables and stops a service
rhel_disable_service() {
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
rhel_set_sysctl() {
    local key="$1"
    local val="$2"
    local run_id="${3:-}"
    local finding_id="${4:-}"
    local conf_file="${5:-${RHEL_SYSCTL_STIG_FILE}}"

    local current_val
    current_val="$(sysctl -n "${key}" 2>/dev/null || echo "unknown")"

    if [[ "${current_val}" == "${val}" ]] && [[ -f "${conf_file}" ]] && grep -qE "^[[:space:]]*${key}[[:space:]]*=[[:space:]]*${val}" "${conf_file}" 2>/dev/null; then
        log_debug "rhel_common" "Sysctl '${key}' is already set to '${val}'."
        return 0
    fi

    local backup_path="none"
    if [[ -n "${run_id}" ]]; then
        backup_path="$(create_file_backup "${conf_file}" "${run_id}" "${finding_id}")"
        tx_record_sysctl "${run_id}" "${finding_id}" "${key}" "${current_val}" "${val}" "${conf_file}" "${backup_path}"
    fi

    ensure_dir "$(dirname "${conf_file}")" 0755
    touch "${conf_file}" 2>/dev/null || true

    # Update or append key=val
    if grep -qE "^[[:space:]]*${key}[[:space:]]*=" "${conf_file}" 2>/dev/null; then
        sed -i -E "s|^[[:space:]]*${key}[[:space:]]*=.*|${key} = ${val}|" "${conf_file}"
    else
        echo "${key} = ${val}" >> "${conf_file}"
    fi

    # Apply live
    sysctl -w "${key}=${val}" >/dev/null 2>&1 || true
}
