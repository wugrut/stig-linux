#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/os_detect.sh
# Operating system, distribution version, and host identity detection.
# ==============================================================================

# Global exported detection variables
DETECTED_OS_FAMILY="unknown"
DETECTED_OS_NAME="unknown"
DETECTED_OS_VERSION_ID="unknown"
DETECTED_OS_MAJOR="unknown"
DETECTED_OS_TARGET="unknown"
DETECTED_HOSTNAME="unknown"
DETECTED_FQDN="unknown"
DETECTED_KERNEL="unknown"
DETECTED_ARCH="unknown"
IS_SUPPORTED_OS=false

# Reads key-value pairs from os-release without sourcing directly for safety
_read_os_release_val() {
    local key="$1"
    local os_release_file="${2:-/etc/os-release}"

    if [[ ! -f "${os_release_file}" ]]; then
        return 1
    fi

    # Match key="value" or key=value
    grep -E "^${key}=" "${os_release_file}" 2>/dev/null | head -n 1 | sed -E "s/^${key}=\"?([^\"]*)\"?$/\1/"
}

# Main OS detection routine
detect_os() {
    local custom_os_release="${1:-}"
    local os_release_file="/etc/os-release"

    if [[ -n "${custom_os_release}" && -f "${custom_os_release}" ]]; then
        os_release_file="${custom_os_release}"
    elif [[ -n "${STIG_OS_RELEASE_FILE:-}" && -f "${STIG_OS_RELEASE_FILE}" ]]; then
        os_release_file="${STIG_OS_RELEASE_FILE}"
    fi

    local raw_id=""
    local raw_version_id=""
    local raw_name=""
    local raw_id_like=""

    if [[ -f "${os_release_file}" ]]; then
        raw_id="$(_read_os_release_val "ID" "${os_release_file}" || true)"
        raw_version_id="$(_read_os_release_val "VERSION_ID" "${os_release_file}" || true)"
        raw_name="$(_read_os_release_val "NAME" "${os_release_file}" || true)"
        raw_id_like="$(_read_os_release_val "ID_LIKE" "${os_release_file}" || true)"
    elif [[ -f "/etc/redhat-release" ]]; then
        raw_id="rhel"
        raw_name="Red Hat Enterprise Linux"
        raw_version_id="$(grep -oE '[0-9]+(\.[0-9]+)?' /etc/redhat-release | head -n1 || true)"
    fi

    # Normalize ID
    raw_id="$(to_lower "${raw_id}")"
    raw_id_like="$(to_lower "${raw_id_like}")"

    DETECTED_OS_NAME="${raw_name:-Unknown Linux}"
    DETECTED_OS_VERSION_ID="${raw_version_id}"
    DETECTED_OS_MAJOR="${raw_version_id%%.*}"

    # Target Mapping Logic
    case "${raw_id}" in
        rhel|redhat|rocky|almalinux|centos)
            DETECTED_OS_FAMILY="rhel"
            case "${DETECTED_OS_MAJOR}" in
                8)
                    DETECTED_OS_TARGET="rhel8"
                    IS_SUPPORTED_OS=true
                    ;;
                9)
                    DETECTED_OS_TARGET="rhel9"
                    IS_SUPPORTED_OS=true
                    ;;
                10)
                    DETECTED_OS_TARGET="rhel10"
                    IS_SUPPORTED_OS=true
                    ;;
                *)
                    DETECTED_OS_TARGET="rhel_unsupported"
                    IS_SUPPORTED_OS=false
                    ;;
            esac
            ;;
        ubuntu)
            DETECTED_OS_FAMILY="ubuntu"
            case "${raw_version_id}" in
                20.04*|20.04)
                    DETECTED_OS_TARGET="ubuntu20"
                    DETECTED_OS_MAJOR="20"
                    IS_SUPPORTED_OS=true
                    ;;
                22.04*|22.04)
                    DETECTED_OS_TARGET="ubuntu22"
                    DETECTED_OS_MAJOR="22"
                    IS_SUPPORTED_OS=true
                    ;;
                *)
                    DETECTED_OS_TARGET="ubuntu_unsupported"
                    IS_SUPPORTED_OS=false
                    ;;
            esac
            ;;
        debian)
            DETECTED_OS_FAMILY="debian"
            DETECTED_OS_TARGET="debian_unsupported"
            IS_SUPPORTED_OS=false
            ;;
        *)
            # Check ID_LIKE for derivatives
            if [[ "${raw_id_like}" =~ (rhel|fedora|centos) ]]; then
                DETECTED_OS_FAMILY="rhel"
                if [[ "${DETECTED_OS_MAJOR}" =~ ^(8|9|10)$ ]]; then
                    DETECTED_OS_TARGET="rhel${DETECTED_OS_MAJOR}"
                    IS_SUPPORTED_OS=true
                fi
            elif [[ "${raw_id_like}" =~ (ubuntu|debian) ]]; then
                DETECTED_OS_FAMILY="ubuntu"
                if [[ "${raw_version_id}" =~ ^20\.04 ]]; then
                    DETECTED_OS_TARGET="ubuntu20"
                    IS_SUPPORTED_OS=true
                elif [[ "${raw_version_id}" =~ ^22\.04 ]]; then
                    DETECTED_OS_TARGET="ubuntu22"
                    IS_SUPPORTED_OS=true
                fi
            fi
            ;;
    esac

    # Gather host identity metadata
    DETECTED_HOSTNAME="$(hostname -s 2>/dev/null || uname -n || echo "localhost")"
    DETECTED_FQDN="$(hostname -f 2>/dev/null || hostname 2>/dev/null || echo "${DETECTED_HOSTNAME}")"
    DETECTED_KERNEL="$(uname -r 2>/dev/null || echo "unknown")"
    DETECTED_ARCH="$(uname -m 2>/dev/null || echo "unknown")"

    # Environment override for testing or manual specification
    if [[ -n "${STIG_OS_TARGET_OVERRIDE:-}" ]]; then
        DETECTED_OS_TARGET="${STIG_OS_TARGET_OVERRIDE}"
        IS_SUPPORTED_OS=true
        if [[ "${DETECTED_OS_TARGET}" =~ ^rhel ]]; then
            DETECTED_OS_FAMILY="rhel"
        elif [[ "${DETECTED_OS_TARGET}" =~ ^ubuntu ]]; then
            DETECTED_OS_FAMILY="ubuntu"
        fi
    fi
}

# Prints summary of detected OS identity
print_os_summary() {
    log_info "os_detect" "Target OS: ${DETECTED_OS_NAME} (${DETECTED_OS_VERSION_ID}) -> Target ID: [${DETECTED_OS_TARGET}]"
    log_debug "os_detect" "Host: ${DETECTED_FQDN} | Kernel: ${DETECTED_KERNEL} | Arch: ${DETECTED_ARCH}"
    if [[ "${IS_SUPPORTED_OS}" != "true" ]]; then
        log_warn "os_detect" "Detected OS target '${DETECTED_OS_TARGET}' is NOT officially supported in this release."
    fi
}
