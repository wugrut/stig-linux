#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/platform_ubuntu22.sh
# Platform-specific configurations and hooks for Ubuntu 22.04 LTS.
# ==============================================================================

# Sources parent common definitions
source "${STIG_FRAMEWORK_DIR}/lib/platform_ubuntu_common.sh"

# Ubuntu 22.04 enables /etc/ssh/sshd_config.d/*.conf by default
ubuntu22_get_sshd_target_file() {
    if [[ -d "/etc/ssh/sshd_config.d" ]]; then
        echo "/etc/ssh/sshd_config.d/01-stig.conf"
    else
        echo "/etc/ssh/sshd_config"
    fi
}
