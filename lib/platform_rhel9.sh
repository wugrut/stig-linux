#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/platform_rhel9.sh
# Platform-specific configurations and hooks for Red Hat Enterprise Linux 9.
# ==============================================================================

# Sources parent common definitions
source "${STIG_FRAMEWORK_DIR}/lib/platform_rhel_common.sh"

RHEL9_DEFAULT_AUTHSELECT_PROFILE="sssd"

# RHEL 9 standardizes on drop-in configuration for OpenSSH
rhel9_get_sshd_target_file() {
    if [[ -d "/etc/ssh/sshd_config.d" ]]; then
        echo "/etc/ssh/sshd_config.d/01-stig.conf"
    else
        echo "/etc/ssh/sshd_config"
    fi
}

# Checks current crypto policy setting
rhel9_check_crypto_policy() {
    if command -v update-crypto-policies >/dev/null 2>&1; then
        update-crypto-policies --show 2>/dev/null || echo "UNKNOWN"
    else
        echo "NOT_INSTALLED"
    fi
}
