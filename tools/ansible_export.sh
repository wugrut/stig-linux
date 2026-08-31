#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: tools/ansible_export.sh
# Generates an Ansible YAML playbook from stig-linux finding modules.
# The playbook uses shell tasks to apply the same remediations as main.sh apply.
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export STIG_FRAMEWORK_DIR="${SCRIPT_DIR}"

source "${STIG_FRAMEWORK_DIR}/lib/common.sh"
source "${STIG_FRAMEWORK_DIR}/lib/logging.sh"
source "${STIG_FRAMEWORK_DIR}/lib/manifest.sh"
source "${STIG_FRAMEWORK_DIR}/lib/os_detect.sh"

OUTPUT_DIR="${STIG_FRAMEWORK_DIR}/ansible"
TARGET_OS="${1:-rhel9}"
MANIFEST_OVERRIDE="${2:-}"

show_usage() {
    cat <<EOF
${CLR_BOLD}STIG Linux → Ansible Playbook Exporter${CLR_RESET}
Usage: $(basename "$0") [TARGET_OS] [MANIFEST_FILE]

${CLR_BOLD}ARGUMENTS:${CLR_RESET}
  TARGET_OS        OS target to export for (default: rhel9)
                   Options: rhel8, rhel9, rhel10, ubuntu20, ubuntu22
  MANIFEST_FILE    Path to manifest .conf file (optional, auto-detected)

${CLR_BOLD}OUTPUT:${CLR_RESET}
  ansible/site.yml             — Main playbook entry point
  ansible/stig_remediation.yml — All remediation tasks grouped by severity
  ansible/inventory.yml        — Sample inventory template

${CLR_BOLD}USAGE WITH ANSIBLE:${CLR_RESET}
  ansible-playbook -i ansible/inventory.yml ansible/site.yml --ask-become-pass
  ansible-playbook -i ansible/inventory.yml ansible/site.yml --check  # dry-run
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -h|--help) show_usage; exit 0 ;;
        rhel8|rhel9|rhel10|ubuntu20|ubuntu22) TARGET_OS="$1"; shift ;;
        *.conf) MANIFEST_OVERRIDE="$1"; shift ;;
        *) shift ;;
    esac
done

log_notice "ansible" "======================================================="
log_notice "ansible" "STIG Linux → Ansible Playbook Export"
log_notice "ansible" "Target OS: ${TARGET_OS}"
log_notice "ansible" "======================================================="

# Detect or load OS-specific platform libs
export DETECTED_OS_TARGET="${TARGET_OS}"
export DETECTED_OS_FAMILY="rhel"
[[ "${TARGET_OS}" =~ ^ubuntu ]] && export DETECTED_OS_FAMILY="ubuntu"

# Load manifest
local_manifest="${MANIFEST_OVERRIDE}"
if [[ -z "${local_manifest}" ]]; then
    case "${TARGET_OS}" in
        rhel8)    local_manifest="${STIG_FRAMEWORK_DIR}/manifests/rhel8_stig_v1r13.conf" ;;
        rhel9)    local_manifest="${STIG_FRAMEWORK_DIR}/manifests/rhel9_stig_v1r4.conf" ;;
        rhel10)   local_manifest="${STIG_FRAMEWORK_DIR}/manifests/rhel10_stig_v1r1.conf" ;;
        ubuntu20) local_manifest="${STIG_FRAMEWORK_DIR}/manifests/ubuntu20_stig_v1r1.conf" ;;
        ubuntu22) local_manifest="${STIG_FRAMEWORK_DIR}/manifests/ubuntu22_stig_v1r1.conf" ;;
    esac
fi

load_manifest "${local_manifest}" || {
    log_error "ansible" "Could not load manifest for ${TARGET_OS}"
    exit 1
}

ensure_dir "${OUTPUT_DIR}" 0755

# ── Generate site.yml ──────────────────────────────────────────────────────────
cat > "${OUTPUT_DIR}/site.yml" <<YAML
---
# stig-linux :: Ansible Entry Point
# Generated: $(get_iso_timestamp)
# Target OS: ${TARGET_OS} | Benchmark: ${MANIFEST_BENCHMARK_ID:-unknown}
#
# Usage:
#   ansible-playbook -i inventory.yml site.yml --ask-become-pass
#   ansible-playbook -i inventory.yml site.yml --check   # dry-run

- name: STIG Linux Compliance Remediation
  hosts: stig_targets
  become: true
  gather_facts: true
  vars:
    stig_dry_run: false
    stig_benchmark: "${MANIFEST_BENCHMARK_ID:-unknown}"
    stig_target_os: "${TARGET_OS}"

  pre_tasks:
    - name: Verify target OS compatibility
      assert:
        that:
          - ansible_os_family is defined
        fail_msg: "Cannot determine OS family. Ensure gather_facts is enabled."
      tags: [always]

  roles: []

  tasks:
    - name: Include STIG remediation tasks
      ansible.builtin.include_tasks: stig_remediation.yml
      tags: [stig, remediation]

  post_tasks:
    - name: Display remediation summary
      ansible.builtin.debug:
        msg: "STIG remediation tasks completed for {{ inventory_hostname }}"
      tags: [always]
YAML

log_info "ansible" "Generated: ansible/site.yml"

# ── Generate stig_remediation.yml ─────────────────────────────────────────────
cat > "${OUTPUT_DIR}/stig_remediation.yml" <<YAML
---
# stig-linux :: STIG Remediation Tasks
# Generated: $(get_iso_timestamp)
# Benchmark: ${MANIFEST_BENCHMARK_ID:-unknown} | Target: ${TARGET_OS}
# Total Findings: ${#MANIFEST_FINDINGS[@]}
#
# These tasks are auto-generated from the stig-linux finding modules.
# Review each task's 'when' condition and adapt for your environment.
# Tasks use 'check_mode' to respect Ansible --check (dry-run) flag.

YAML

# Process each finding and generate an Ansible task block
high_count=0
med_count=0
low_count=0

for fid in "${MANIFEST_FINDINGS[@]}"; do
    # Resolve and source the finding module to get metadata
    local_sanitized="${fid//-/_}"
    local_script=""

    for search_dir in \
        "${STIG_FRAMEWORK_DIR}/findings/${DETECTED_OS_FAMILY}" \
        "${STIG_FRAMEWORK_DIR}/findings/${TARGET_OS}" \
        "${STIG_FRAMEWORK_DIR}/findings/common"; do
        if [[ -f "${search_dir}/${local_sanitized}.sh" ]]; then
            local_script="${search_dir}/${local_sanitized}.sh"
            break
        fi
    done

    if [[ -z "${local_script}" ]]; then
        # Emit a placeholder task for unknown findings
        cat >> "${OUTPUT_DIR}/stig_remediation.yml" <<YAML
- name: "PLACEHOLDER: ${fid} (module not found)"
  ansible.builtin.debug:
    msg: "Finding ${fid} has no automation module — manual review required."
  tags: [stig, manual, ${fid}]

YAML
        continue
    fi

    # Source module to get metadata
    (
        # Source in subshell to avoid namespace pollution
        source "${STIG_FRAMEWORK_DIR}/lib/common.sh" > /dev/null 2>&1 || true
        source "${local_script}" > /dev/null 2>&1 || true
        meta_func="${local_sanitized}_meta"
        if declare -F "${meta_func}" > /dev/null 2>&1; then
            "${meta_func}"
        fi
    ) > /tmp/.stig_ansible_meta_$$ 2>/dev/null || true

    local_title=""
    local_sev="MEDIUM"
    local_affected_files=""
    local_affected_svcs=""
    local_manual="no"
    local_reboot="no"

    while IFS='=' read -r key val; do
        case "${key}" in
            TITLE)            local_title="${val}" ;;
            SEVERITY)         local_sev="${val}" ;;
            AFFECTED_FILES)   local_affected_files="${val}" ;;
            AFFECTED_SERVICES) local_affected_svcs="${val}" ;;
            MANUAL_REVIEW)    local_manual="${val}" ;;
            REBOOT_REQUIRED)  local_reboot="${val}" ;;
        esac
    done < /tmp/.stig_ansible_meta_$$
    rm -f /tmp/.stig_ansible_meta_$$

    local_title="${local_title:-${fid}}"

    # Count by severity
    case "${local_sev}" in
        HIGH)   high_count=$((high_count + 1)) ;;
        MEDIUM) med_count=$((med_count + 1)) ;;
        LOW)    low_count=$((low_count + 1)) ;;
    esac

    # Emit task block
    cat >> "${OUTPUT_DIR}/stig_remediation.yml" <<YAML
# ── ${fid} ── Severity: ${local_sev} ─────────────────────────────────────────
- name: "[${local_sev}] ${local_title}"
  ansible.builtin.shell: |
    # stig-linux finding: ${fid}
    # Run the stig-linux engine for this specific finding
    {{ stig_framework_path | default('/opt/stig-linux') }}/main.sh apply \\
      --finding ${fid} \\
      {{ '--dry-run' if stig_dry_run else '' }} \\
      --quiet
  register: stig_${local_sanitized}_result
  changed_when: "'remediated' in stig_${local_sanitized}_result.stdout"
  failed_when: stig_${local_sanitized}_result.rc not in [0, 1]
  become: true
  tags: [stig, ${local_sev,,}, ${fid}]
YAML

    # Optionally notify a handler to restart services
    if [[ -n "${local_affected_svcs}" && "${local_affected_svcs}" != "none" ]]; then
        local_svc_first="${local_affected_svcs%%,*}"
        cat >> "${OUTPUT_DIR}/stig_remediation.yml" <<YAML
  notify: Reload ${local_svc_first}
YAML
    fi

    # Reboot handler annotation
    if [[ "${local_reboot}" == "yes" ]]; then
        cat >> "${OUTPUT_DIR}/stig_remediation.yml" <<YAML
  # NOTE: This finding may require a reboot to take full effect
YAML
    fi

    cat >> "${OUTPUT_DIR}/stig_remediation.yml" <<YAML

YAML
done

log_info "ansible" "Generated remediation tasks: HIGH=${high_count} MEDIUM=${med_count} LOW=${low_count}"

# ── Generate inventory.yml ─────────────────────────────────────────────────────
cat > "${OUTPUT_DIR}/inventory.yml" <<YAML
---
# stig-linux :: Ansible Inventory Template
# Edit this file to add your target hosts.

all:
  children:
    stig_targets:
      vars:
        ansible_user: root
        # Or use sudo:
        # ansible_user: stig_admin
        # ansible_become: true
        # ansible_become_method: sudo
        stig_dry_run: false
        stig_framework_path: /opt/stig-linux
      hosts:
        # Add your target hosts here:
        # host01:
        #   ansible_host: 10.0.1.10
        # host02:
        #   ansible_host: 10.0.1.11
        localhost:
          ansible_connection: local
YAML

log_info "ansible" "Generated: ansible/inventory.yml"

# ── Generate README ────────────────────────────────────────────────────────────
cat > "${OUTPUT_DIR}/README.md" <<MD
# stig-linux Ansible Integration

Auto-generated Ansible playbook for **${TARGET_OS}** — Benchmark: \`${MANIFEST_BENCHMARK_ID:-unknown}\`

## Files

| File | Purpose |
|---|---|
| \`site.yml\` | Main playbook entry point |
| \`stig_remediation.yml\` | All ${#MANIFEST_FINDINGS[@]} STIG remediation tasks |
| \`inventory.yml\` | Target host inventory template |

## Usage

\`\`\`bash
# Dry-run (check mode)
ansible-playbook -i inventory.yml site.yml --check --ask-become-pass

# Apply all remediations
ansible-playbook -i inventory.yml site.yml --ask-become-pass

# Apply only HIGH severity
ansible-playbook -i inventory.yml site.yml --tags HIGH --ask-become-pass

# Apply single finding
ansible-playbook -i inventory.yml site.yml --tags V_SSH_001 --ask-become-pass
\`\`\`

## Prerequisites

- Ansible 2.12+ installed on control node
- Target hosts must have stig-linux deployed to \`/opt/stig-linux\` (or set \`stig_framework_path\`)
- SSH access to target hosts
MD

log_notice "ansible" "======================================================="
log_notice "ansible" "Ansible export complete → ${OUTPUT_DIR}/"
log_notice "ansible" "Findings: ${#MANIFEST_FINDINGS[@]} (H=${high_count} M=${med_count} L=${low_count})"
log_notice "ansible" "Run: ansible-playbook -i ansible/inventory.yml ansible/site.yml --check"
log_notice "ansible" "======================================================="
