#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/backup.sh
# Pre-remediation snapshot and backup management subsystem with Vault support.
# ==============================================================================

# Directory where backups are organized per run
BACKUP_BASE_DIR="${BACKUP_BASE_DIR:-${STIG_FRAMEWORK_DIR}/state/backups}"

# Creates a deterministic snapshot of a file prior to modification
# Returns the absolute path of the created backup file on stdout
create_file_backup() {
    local target_file="$1"
    local run_id="$2"
    local finding_id="${3:-common}"

    if [[ ! -e "${target_file}" ]]; then
        log_debug "backup" "Target '${target_file}' does not exist; no file backup created."
        echo "none"
        return 0
    fi

    local run_backup_dir="${BACKUP_BASE_DIR}/${run_id}"
    ensure_dir "${run_backup_dir}" 0700

    # Sanitize file path for use as a flat backup filename
    # e.g., /etc/ssh/sshd_config -> etc__ssh__sshd_config
    local sanitized_name
    sanitized_name="$(echo "${target_file}" | sed 's|^/||; s|/|__|g')"
    local backup_file="${run_backup_dir}/${sanitized_name}.bak"
    local meta_file="${run_backup_dir}/${sanitized_name}.meta"

    # Avoid overwriting initial snapshot if the same file is modified multiple times in one run
    if [[ -f "${backup_file}" || -f "${backup_file}.enc" ]]; then
        if [[ -f "${backup_file}.enc" ]]; then
            echo "${backup_file}.enc"
        else
            echo "${backup_file}"
        fi
        return 0
    fi

    # Copy with attributes preserved
    cp -p "${target_file}" "${backup_file}"
    chmod 0600 "${backup_file}" 2>/dev/null || true

    # Collect file metadata
    local sha256_val
    sha256_val="$(calc_sha256 "${target_file}")"

    local file_mode="unknown"
    local file_owner="unknown"
    local file_group="unknown"

    if command -v stat >/dev/null 2>&1; then
        if stat -c "%a" "${target_file}" >/dev/null 2>&1; then
            file_mode="$(stat -c "%a" "${target_file}")"
            file_owner="$(stat -c "%U" "${target_file}")"
            file_group="$(stat -c "%G" "${target_file}")"
        fi
    fi

    # Optional Vault Encryption for sensitive backup snapshots
    local final_backup_path="${backup_file}"
    local is_encrypted="false"

    if [[ "${VAULT_ENABLED:-false}" == "true" ]]; then
        if source "${STIG_FRAMEWORK_DIR}/lib/vault.sh" 2>/dev/null && is_vault_capable; then
            local enc_path="${backup_file}.enc"
            if vault_encrypt_file "${backup_file}" "${enc_path}"; then
                rm -f "${backup_file}"
                final_backup_path="${enc_path}"
                is_encrypted="true"
            fi
        fi
    fi

    # Write metadata record
    cat <<EOF > "${meta_file}"
ORIGINAL_PATH=${target_file}
BACKUP_PATH=${final_backup_path}
ENCRYPTED=${is_encrypted}
RUN_ID=${run_id}
FINDING_ID=${finding_id}
TIMESTAMP=$(get_iso_timestamp)
SHA256=${sha256_val}
MODE=${file_mode}
OWNER=${file_owner}
GROUP=${file_group}
EOF
    chmod 0600 "${meta_file}" 2>/dev/null || true

    log_info "backup" "Snapshot saved: ${target_file} -> ${final_backup_path} (SHA256: ${sha256_val:0:12}...)"
    echo "${final_backup_path}"
}
