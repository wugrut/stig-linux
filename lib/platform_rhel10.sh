#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/platform_rhel10.sh
# Forward-compatible definitions and platform hooks for Red Hat Enterprise Linux 10.
# ==============================================================================

# Sources parent common definitions
source "${STIG_FRAMEWORK_DIR}/lib/platform_rhel_common.sh"

RHEL10_DEFAULT_AUTHSELECT_PROFILE="sssd"

# RHEL 10 uses drop-in directories for all modern services
rhel10_get_sshd_target_file() {
    if [[ -d "/etc/ssh/sshd_config.d" ]]; then
        echo "/etc/ssh/sshd_config.d/01-stig.conf"
    else
        echo "/etc/ssh/sshd_config"
    fi
}

rhel10_check_crypto_policy() {
    if command -v update-crypto-policies >/dev/null 2>&1; then
        update-crypto-policies --show 2>/dev/null || echo "UNKNOWN"
    else
        echo "NOT_INSTALLED"
    fi
}
