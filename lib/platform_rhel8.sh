#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/platform_rhel8.sh
# Platform-specific configurations and hooks for Red Hat Enterprise Linux 8.
# ==============================================================================

# Sources parent common definitions
source "${STIG_FRAMEWORK_DIR}/lib/platform_rhel_common.sh"

RHEL8_DEFAULT_AUTHSELECT_PROFILE="sssd"

# Returns target SSH config file (RHEL 8 supports drop-in or main config)
rhel8_get_sshd_target_file() {
    if [[ -d "/etc/ssh/sshd_config.d" ]] && grep -qE "^[[:space:]]*Include[[:space:]]+/etc/ssh/sshd_config.d/\*\.conf" "/etc/ssh/sshd_config" 2>/dev/null; then
        echo "/etc/ssh/sshd_config.d/01-stig.conf"
    else
        echo "/etc/ssh/sshd_config"
    fi
}

# Checks current crypto policy setting
rhel8_check_crypto_policy() {
    if command -v update-crypto-policies >/dev/null 2>&1; then
        update-crypto-policies --show 2>/dev/null || echo "UNKNOWN"
    else
        echo "NOT_INSTALLED"
    fi
}
