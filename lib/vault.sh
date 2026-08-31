#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/vault.sh
# Encrypted snapshot and backup vault subsystem using OpenSSL AES-256-CBC / PBKDF2.
# ==============================================================================

# Vault Configuration
VAULT_ENABLED="${VAULT_ENABLED:-false}"
VAULT_PASSWORD="${VAULT_PASSWORD:-${STIG_VAULT_PASS:-}}"

# Checks if OpenSSL is available for cryptographic vaulting
is_vault_capable() {
    command -v openssl >/dev/null 2>&1
}

# Encrypts a sensitive backup file in-place or to a destination
# Format: vault_encrypt_file <source_file> <dest_encrypted_file> [password]
vault_encrypt_file() {
    local src_file="$1"
    local dest_enc_file="$2"
    local pass="${3:-${VAULT_PASSWORD}}"

    if [[ ! -f "${src_file}" ]]; then
        log_error "vault" "Source file for encryption does not exist: '${src_file}'"
        return 1
    fi

    if [[ -z "${pass}" ]]; then
        log_error "vault" "No vault password provided. Cannot encrypt backup."
        return 1
    fi

    if ! is_vault_capable; then
        log_error "vault" "OpenSSL binary not found. Cannot encrypt backup."
        return 1
    fi

    # Encrypt using AES-256-CBC with PBKDF2 key derivation and salt
    openssl enc -aes-256-cbc -salt -pbkdf2 -in "${src_file}" -out "${dest_enc_file}" -pass "pass:${pass}" 2>/dev/null || {
        log_error "vault" "Encryption failed for '${src_file}'"
        return 1
    }

    chmod 0600 "${dest_enc_file}" 2>/dev/null || true
    log_info "vault" "Encrypted snapshot created: ${dest_enc_file}"
    return 0
}

# Decrypts an encrypted backup file to a plaintext destination
# Format: vault_decrypt_file <source_enc_file> <dest_plaintext_file> [password]
vault_decrypt_file() {
    local src_enc_file="$1"
    local dest_file="$2"
    local pass="${3:-${VAULT_PASSWORD}}"

    if [[ ! -f "${src_enc_file}" ]]; then
        log_error "vault" "Encrypted backup file not found: '${src_enc_file}'"
        return 1
    fi

    if [[ -z "${pass}" ]]; then
        log_error "vault" "No vault password provided. Cannot decrypt backup."
        return 1
    fi

    if ! is_vault_capable; then
        log_error "vault" "OpenSSL binary not found. Cannot decrypt backup."
        return 1
    fi

    openssl enc -d -aes-256-cbc -pbkdf2 -in "${src_enc_file}" -out "${dest_file}" -pass "pass:${pass}" 2>/dev/null || {
        log_error "vault" "Decryption failed for '${src_enc_file}'. Invalid password or corrupted file."
        return 1
    }

    chmod 0600 "${dest_file}" 2>/dev/null || true
    log_debug "vault" "Decrypted snapshot to temporary location: ${dest_file}"
    return 0
}
