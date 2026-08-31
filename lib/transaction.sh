#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/transaction.sh
# Transaction recording subsystem for state mutations and rollback journals.
# ==============================================================================

TRANSACTION_BASE_DIR="${TRANSACTION_BASE_DIR:-${STIG_FRAMEWORK_DIR}/state/transactions}"

# Initializes transaction journal for a given run
init_transaction_journal() {
    local run_id="$1"
    local journal_file="${TRANSACTION_BASE_DIR}/${run_id}.tx"
    ensure_dir "${TRANSACTION_BASE_DIR}" 0700

    if [[ ! -f "${journal_file}" ]]; then
        cat <<EOF > "${journal_file}"
# STIG Remediation Transaction Journal
# Run ID: ${run_id}
# Created: $(get_iso_timestamp)
# Target Host: ${DETECTED_HOSTNAME:-localhost}
# Target OS: ${DETECTED_OS_TARGET:-unknown}
# Format: TX_ID | TIMESTAMP | FINDING_ID | ACTION_TYPE | PAYLOAD_KV
EOF
        chmod 0600 "${journal_file}" 2>/dev/null || true
    fi
}

# Appends a transaction record to the journal
# Format: record_transaction <run_id> <finding_id> <action_type> <payload_kv...>
record_transaction() {
    local run_id="$1"
    local finding_id="$2"
    local action_type="$3"
    shift 3
    local payload="$*"

    local journal_file="${TRANSACTION_BASE_DIR}/${run_id}.tx"
    init_transaction_journal "${run_id}"

    local tx_seq
    tx_seq="$(grep -vc "^#" "${journal_file}" 2>/dev/null || echo 0)"
    tx_seq=$((tx_seq + 1))

    local ts
    ts="$(get_iso_timestamp)"

    # Write tab-separated transaction record
    printf "TX_%04d\t%s\t%s\t%s\t%s\n" \
        "${tx_seq}" "${ts}" "${finding_id}" "${action_type}" "${payload}" >> "${journal_file}"

    log_debug "tx" "Recorded transaction TX_${tx_seq} [${action_type}] for ${finding_id}"
}

# Transaction helper for File Modifications
tx_record_file() {
    local run_id="$1"
    local finding_id="$2"
    local target_file="$3"
    local backup_path="$4"
    local orig_sha256="${5:-none}"
    local orig_mode="${6:-unknown}"
    local orig_owner="${7:-unknown}"

    local payload="target=${target_file};backup=${backup_path};sha256=${orig_sha256};mode=${orig_mode};owner=${orig_owner}"
    record_transaction "${run_id}" "${finding_id}" "FILE_REPLACE" "${payload}"
}

# Transaction helper for Sysctl Modifications
tx_record_sysctl() {
    local run_id="$1"
    local finding_id="$2"
    local key="$3"
    local orig_val="$4"
    local new_val="$5"
    local conf_file="${6:-/etc/sysctl.d/99-stig.conf}"
    local conf_backup="${7:-none}"

    local payload="key=${key};orig_val=${orig_val};new_val=${new_val};conf_file=${conf_file};conf_backup=${conf_backup}"
    record_transaction "${run_id}" "${finding_id}" "SYSCTL" "${payload}"
}

# Transaction helper for Service State Modifications
tx_record_service() {
    local run_id="$1"
    local finding_id="$2"
    local service_name="$3"
    local orig_enabled="${4:-unknown}"
    local orig_active="${5:-unknown}"

    local payload="service=${service_name};orig_enabled=${orig_enabled};orig_active=${orig_active}"
    record_transaction "${run_id}" "${finding_id}" "SERVICE" "${payload}"
}

# Transaction helper for File Permissions / Ownership
tx_record_perm() {
    local run_id="$1"
    local finding_id="$2"
    local target_file="$3"
    local orig_mode="$4"
    local orig_owner="$5"
    local orig_group="$6"

    local payload="target=${target_file};orig_mode=${orig_mode};orig_owner=${orig_owner};orig_group=${orig_group}"
    record_transaction "${run_id}" "${finding_id}" "CHMOD_CHOWN" "${payload}"
}
