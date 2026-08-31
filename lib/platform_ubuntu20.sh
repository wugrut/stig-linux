#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/platform_ubuntu20.sh
# Platform-specific configurations and hooks for Ubuntu 20.04 LTS.
# ==============================================================================

# Sources parent common definitions
source "${STIG_FRAMEWORK_DIR}/lib/platform_ubuntu_common.sh"

# Ubuntu 20.04 primarily configures /etc/ssh/sshd_config directly
ubuntu20_get_sshd_target_file() {
    if [[ -d "/etc/ssh/sshd_config.d" ]] && grep -qE "^[[:space:]]*Include[[:space:]]+/etc/ssh/sshd_config.d/\*\.conf" "/etc/ssh/sshd_config" 2>/dev/null; then
        echo "/etc/ssh/sshd_config.d/01-stig.conf"
    else
        echo "/etc/ssh/sshd_config"
    fi
}
