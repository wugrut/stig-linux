#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/rollback.sh
# Rollback / backout execution engine with Encrypted Vault and LIFO Journal Support.
# ==============================================================================

# Track any temporary plaintext decrypt files so they are always cleaned up
# even if the script is killed (SIGINT, SIGTERM, or set -e exit)
_ROLLBACK_TMP_FILES=()
_rollback_cleanup_tmps() {
    local f
    for f in "${_ROLLBACK_TMP_FILES[@]:-}"; do
        [[ -f "${f}" ]] && rm -f -- "${f}"
    done
}
trap '_rollback_cleanup_tmps' EXIT INT TERM

    local param_name="$1"
    local payload="$2"
    echo "${payload}" | grep -oE "(^|;)${param_name}=[^;]*" | head -n1 | sed "s/^;*${param_name}=//"
}

execute_rollback() {
    local target_run_id="${1:-}"
    local is_dry_run="${2:-false}"

    if [[ -z "${target_run_id}" ]]; then
        local latest_tx
        latest_tx="$(ls -1t "${TRANSACTION_BASE_DIR}"/*.tx 2>/dev/null | head -n1 || true)"
        if [[ -z "${latest_tx}" ]]; then
            log_error "rollback" "No transaction journals found in '${TRANSACTION_BASE_DIR}'."
            return 1
        fi
        target_run_id="$(basename "${latest_tx}" .tx)"
    fi

    local journal_file="${TRANSACTION_BASE_DIR}/${target_run_id}.tx"
    if [[ ! -f "${journal_file}" ]]; then
        log_error "rollback" "Transaction journal not found for run ID '${target_run_id}'."
        return 1
    fi

    log_notice "rollback" "======================================================="
    log_notice "rollback" "Initiating Rollback for Run: ${target_run_id}"
    log_notice "rollback" "Dry-Run: ${is_dry_run}"
    log_notice "rollback" "======================================================="

    if [[ "${is_dry_run}" != "true" ]]; then
        require_root "rollback"
    fi

    local -a tx_lines=()
    while IFS= read -r line; do
        [[ -z "${line}" || "${line}" =~ ^# ]] && continue
        tx_lines+=("${line}")
    done < "${journal_file}"

    local total_tx="${#tx_lines[@]}"
    if [[ "${total_tx}" -eq 0 ]]; then
        log_warn "rollback" "Journal '${journal_file}' contains no recorded actions."
        return 0
    fi

    local rolled_back=0
    local failed_rollback=0
    local partial_rollback=0

    # LIFO: Process transactions in reverse order
    for (( i=total_tx-1; i>=0; i-- )); do
        local entry="${tx_lines[i]}"
        local tx_id tx_ts finding_id action_type payload
        tx_id="$(echo "${entry}" | cut -f1)"
        tx_ts="$(echo "${entry}" | cut -f2)"
        finding_id="$(echo "${entry}" | cut -f3)"
        action_type="$(echo "${entry}" | cut -f4)"
        payload="$(echo "${entry}" | cut -f5)"

        log_info "rollback" "[${tx_id}] Reversing ${action_type} for ${finding_id}..."

        case "${action_type}" in
            FILE_REPLACE)
                local target_file backup_path orig_sha256 orig_mode orig_owner
                target_file="$(_get_payload_param "target" "${payload}")"
                backup_path="$(_get_payload_param "backup" "${payload}")"
                orig_sha256="$(_get_payload_param "sha256" "${payload}")"
                orig_mode="$(_get_payload_param "mode" "${payload}")"
                orig_owner="$(_get_payload_param "owner" "${payload}")"

                # Check if an encrypted version exists
                if [[ ! -f "${backup_path}" && -f "${backup_path}.enc" ]]; then
                    backup_path="${backup_path}.enc"
                fi

                if [[ "${backup_path}" == "none" || ! -f "${backup_path}" ]]; then
                    if [[ "${backup_path}" == "none" ]]; then
                        log_info "rollback" "Original file did not exist. Action: removing '${target_file}'."
                        if [[ "${is_dry_run}" != "true" ]]; then
                            rm -f "${target_file}" || failed_rollback=$((failed_rollback + 1))
                        fi
                        rolled_back=$((rolled_back + 1))
                    else
                        log_error "rollback" "Backup file '${backup_path}' missing! Cannot restore '${target_file}'."
                        failed_rollback=$((failed_rollback + 1))
                    fi
                else
                    local source_restore_file="${backup_path}"
                    local tmp_decrypted=""

                    # Handle Encrypted Backup Restoration
                    if [[ "${backup_path}" =~ \.enc$ ]]; then
                        source "${STIG_FRAMEWORK_DIR}/lib/vault.sh" 2>/dev/null || true
                        tmp_decrypted="$(mktemp "${STIG_FRAMEWORK_DIR}/state/.dec_tmp_XXXXXX" 2>/dev/null || mktemp)"
                        _ROLLBACK_TMP_FILES+=("${tmp_decrypted}")
                        if ! vault_decrypt_file "${backup_path}" "${tmp_decrypted}"; then
                            log_error "rollback" "Failed to decrypt '${backup_path}'. Aborting file restoration."
                            rm -f "${tmp_decrypted}"
                            failed_rollback=$((failed_rollback + 1))
                            continue
                        fi
                        source_restore_file="${tmp_decrypted}"
                    fi

                    log_info "rollback" "Restoring: ${backup_path} -> ${target_file}"
                    if [[ "${is_dry_run}" != "true" ]]; then
                        safe_replace_file "${source_restore_file}" "${target_file}"
                        if [[ "${orig_mode}" != "unknown" ]]; then
                            chmod "${orig_mode}" "${target_file}" 2>/dev/null || true
                        fi
                        if [[ "${orig_owner}" != "unknown" ]]; then
                            chown "${orig_owner}" "${target_file}" 2>/dev/null || true
                        fi
                    fi

                    if [[ -n "${tmp_decrypted}" && -f "${tmp_decrypted}" ]]; then
                        rm -f "${tmp_decrypted}"
                    fi

                    rolled_back=$((rolled_back + 1))
                fi
                ;;

            SYSCTL)
                local key orig_val new_val conf_file conf_backup
                key="$(_get_payload_param "key" "${payload}")"
                orig_val="$(_get_payload_param "orig_val" "${payload}")"
                new_val="$(_get_payload_param "new_val" "${payload}")"
                conf_file="$(_get_payload_param "conf_file" "${payload}")"
                conf_backup="$(_get_payload_param "conf_backup" "${payload}")"

                log_info "rollback" "Restoring sysctl '${key}' to original value '${orig_val}'"
                if [[ "${is_dry_run}" != "true" ]]; then
                    if [[ -n "${conf_backup}" && -f "${conf_backup}" ]]; then
                        safe_replace_file "${conf_backup}" "${conf_file}"
                    elif [[ -f "${conf_file}" ]]; then
                        sed -i -E "s|^[[:space:]]*${key}[[:space:]]*=.*|# ${key} rolled back|" "${conf_file}" 2>/dev/null || true
                    fi
                    if [[ "${orig_val}" != "unknown" && -n "${orig_val}" ]]; then
                        sysctl -w "${key}=${orig_val}" >/dev/null 2>&1 || true
                    fi
                fi
                rolled_back=$((rolled_back + 1))
                ;;

            SERVICE)
                local service_name orig_enabled orig_active
                service_name="$(_get_payload_param "service" "${payload}")"
                orig_enabled="$(_get_payload_param "orig_enabled" "${payload}")"
                orig_active="$(_get_payload_param "orig_active" "${payload}")"

                log_info "rollback" "Restoring service '${service_name}' (enabled: ${orig_enabled}, active: ${orig_active})"
                if [[ "${is_dry_run}" != "true" ]]; then
                    if [[ "${orig_enabled}" == "enabled" ]]; then
                        systemctl enable "${service_name}" 2>/dev/null || true
                    elif [[ "${orig_enabled}" == "disabled" || "${orig_enabled}" == "masked" ]]; then
                        systemctl disable "${service_name}" 2>/dev/null || true
                    fi

                    if [[ "${orig_active}" == "active" ]]; then
                        systemctl start "${service_name}" 2>/dev/null || true
                    elif [[ "${orig_active}" == "inactive" ]]; then
                        systemctl stop "${service_name}" 2>/dev/null || true
                    fi
                fi
                rolled_back=$((rolled_back + 1))
                ;;

            CHMOD_CHOWN)
                local target_file orig_mode orig_owner orig_group
                target_file="$(_get_payload_param "target" "${payload}")"
                orig_mode="$(_get_payload_param "mode" "${payload}")"
                orig_owner="$(_get_payload_param "owner" "${payload}")"
                orig_group="$(_get_payload_param "group" "${payload}")"

                log_info "rollback" "Restoring permissions on '${target_file}' (mode: ${orig_mode}, owner: ${orig_owner}:${orig_group})"
                if [[ "${is_dry_run}" != "true" ]]; then
                    if [[ -e "${target_file}" ]]; then
                        if [[ "${orig_mode}" != "unknown" ]]; then
                            chmod "${orig_mode}" "${target_file}" 2>/dev/null || true
                        fi
                        if [[ "${orig_owner}" != "unknown" && "${orig_group}" != "unknown" ]]; then
                            chown "${orig_owner}:${orig_group}" "${target_file}" 2>/dev/null || true
                        fi
                    else
                        log_warn "rollback" "Target '${target_file}' does not exist for permission restoration."
                    fi
                fi
                rolled_back=$((rolled_back + 1))
                ;;

            *)
                log_warn "rollback" "Unknown transaction action type '${action_type}'. Marked as partial rollback."
                partial_rollback=$((partial_rollback + 1))
                ;;
        esac
    done

    log_notice "rollback" "======================================================="
    log_notice "rollback" "Rollback Summary: ${rolled_back} reversed, ${failed_rollback} failed, ${partial_rollback} partial."
    log_notice "rollback" "======================================================="

    if [[ "${failed_rollback}" -gt 0 ]]; then
        return 2
    fi
    return 0
}
