#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: tools/setup_automation.sh
# One-command installer for automated scheduled STIG audits, remediations & sync.
# Supports: systemd timers (RHEL 8/9/10, Ubuntu 20/22) and standard cron fallbacks.
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export STIG_FRAMEWORK_DIR="${SCRIPT_DIR}"

source "${STIG_FRAMEWORK_DIR}/lib/common.sh"
source "${STIG_FRAMEWORK_DIR}/lib/logging.sh"

require_root "install system automation"

INSTALL_DIR="${1:-/opt/stig-linux}"

log_notice "setup" "======================================================="
log_notice "setup" "Installing STIG Linux Automated Timers & Services"
log_notice "setup" "Target Deployment Path: ${INSTALL_DIR}"
log_notice "setup" "======================================================="

# Step 1: Ensure framework is in target location
if [[ "${SCRIPT_DIR}" != "${INSTALL_DIR}" ]]; then
    log_info "setup" "Synchronizing framework files to ${INSTALL_DIR}..."
    ensure_dir "${INSTALL_DIR}" 0750
    cp -ru "${SCRIPT_DIR}"/* "${INSTALL_DIR}/" 2>/dev/null || cp -r "${SCRIPT_DIR}"/* "${INSTALL_DIR}/"
fi

# Set secure execution permissions
chmod 0750 "${INSTALL_DIR}/main.sh"
chmod -R 0750 "${INSTALL_DIR}/tools/"* 2>/dev/null || true

# Step 2: Install systemd units if systemd is active
if command -v systemctl >/dev/null 2>&1 && [[ -d "/etc/systemd/system" ]]; then
    log_info "setup" "Configuring systemd service and timer units..."

    for unit in stig-audit.service stig-audit.timer stig-sync.service stig-sync.timer; do
        if [[ -f "${INSTALL_DIR}/systemd/${unit}" ]]; then
            # Replace placeholder path with actual install path
            sed "s|/opt/stig-linux|${INSTALL_DIR}|g" "${INSTALL_DIR}/systemd/${unit}" > "/etc/systemd/system/${unit}"
            chmod 0644 "/etc/systemd/system/${unit}"
        fi
    done

    systemctl daemon-reload
    systemctl enable --now stig-audit.timer
    systemctl enable --now stig-sync.timer

    log_notice "setup" "Systemd Timers Enabled Successfully:"
    systemctl list-timers --no-pager | grep -E "(stig-audit|stig-sync)" || true

# Step 3: Fallback to crontab if systemd is not present (e.g. containers)
elif command -v crontab >/dev/null 2>&1; then
    log_info "setup" "Configuring cron schedule in /etc/cron.d/stig-linux..."
    cat <<EOF > /etc/cron.d/stig-linux
# Linux STIG Automation Cron Schedule
SHELL=/bin/bash
PATH=/sbin:/bin:/usr/sbin:/usr/bin

# Daily compliance check at 02:00 UTC
0 2 * * * root ${INSTALL_DIR}/main.sh check >/dev/null 2>&1

# Weekly DISA benchmark sync on Sunday at 03:00 UTC
0 3 * * 0 root ${INSTALL_DIR}/tools/auto_sync.sh >/dev/null 2>&1
EOF
    chmod 0644 /etc/cron.d/stig-linux
    log_notice "setup" "Installed /etc/cron.d/stig-linux cron schedule."
fi

log_notice "setup" "======================================================="
log_notice "setup" "Automation Setup Complete."
log_notice "setup" "Daily audits and weekly DISA syncs are now active in the background."
log_notice "setup" "======================================================="
