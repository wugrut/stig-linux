#!/usr/bin/env bash
# ==============================================================================
# Finding Module: V_CRYPTO_001 (RHEL)
# Title: System Cryptographic Policy Configuration (FIPS / DEFAULT)
# Target OS: RHEL 8, 9, 10
# ==============================================================================

V_CRYPTO_001_meta() {
    cat <<EOF
ID=V-CRYPTO-001
TITLE=Verify System-Wide Cryptographic Policy
SEVERITY=HIGH
SUPPORTED_OS=rhel8,rhel9,rhel10
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=/etc/crypto-policies/config,/etc/crypto-policies/state/current
AFFECTED_SERVICES=none
DESCRIPTION=The RHEL system-wide crypto policy must be set to FIPS or DEFAULT (with SHA1 disabled on RHEL 9+) in accordance with DoD and organizational requirements.
EOF
}

V_CRYPTO_001_applicable() {
    [[ "${DETECTED_OS_FAMILY}" == "rhel" ]]
}

V_CRYPTO_001_manual_note() {
    cat <<EOF
MANUAL AUDIT PROCEDURE:
1. Run: update-crypto-policies --show
2. Verify policy is set to 'FIPS' or 'DEFAULT'.
3. If specific legacy algorithms are required by system mission requirements, ensure an approved formal policy exception is documented.
EOF
}

V_CRYPTO_001_check() {
    if ! command -v update-crypto-policies >/dev/null 2>&1; then
        echo "${STATUS_MANUAL}: crypto-policies tool not installed; verify manually."
        return 0
    fi

    local current_policy
    current_policy="$(update-crypto-policies --show 2>/dev/null || echo "UNKNOWN")"

    case "${current_policy}" in
        FIPS*|DEFAULT*)
            echo "${STATUS_COMPLIANT}: System crypto policy is active: ${current_policy}."
            return 0
            ;;
        LEGACY*|FUTURE*)
            echo "${STATUS_MANUAL}: Non-standard crypto policy active: '${current_policy}'. Requires manual security officer review."
            return 0
            ;;
        *)
            echo "${STATUS_OPEN}: Crypto policy is '${current_policy}' (Expected: FIPS or DEFAULT)."
            return 0
            ;;
    esac
}

V_CRYPTO_001_apply() {
    local run_id="${1:-}"
    local is_dry_run="${2:-false}"

    # As this is marked MANUAL_REVIEW=yes and can disrupt network crypto, check if automated apply is allowed
    log_warn "V_CRYPTO_001" "System crypto policy changes may impact SSH and TLS ciphers."

    if [[ "${is_dry_run}" == "true" ]]; then
        echo "${STATUS_PLANNED}: [Dry-Run] Would execute 'update-crypto-policies --set DEFAULT'."
        return 0
    fi

    local current_policy
    current_policy="$(update-crypto-policies --show 2>/dev/null || echo "UNKNOWN")"
    tx_record_file "${run_id}" "V_CRYPTO_001" "/etc/crypto-policies/config" "none" "none" "0644" "0:0"

    update-crypto-policies --set DEFAULT >/dev/null 2>&1 || {
        echo "${STATUS_FAILED}: Failed to update crypto policy."
        return 1
    }

    echo "${STATUS_REMEDIATED}: Set system crypto policy to DEFAULT (previous was: ${current_policy})."
    return 0
}

V_CRYPTO_001_verify() {
    V_CRYPTO_001_check
}
