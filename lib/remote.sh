#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/remote.sh
# Agentless SSH remote scanning and remediation transport layer.
# Packages the framework and executes it on target hosts via SSH.
# ==============================================================================

# SSH connection defaults
REMOTE_SSH_PORT="${REMOTE_SSH_PORT:-22}"
REMOTE_SSH_KEY="${REMOTE_SSH_KEY:-}"
REMOTE_SSH_TIMEOUT="${REMOTE_SSH_TIMEOUT:-15}"
REMOTE_SSH_CONTROL_DIR="${STIG_FRAMEWORK_DIR}/state/.ssh_ctl"
REMOTE_DEPLOY_PATH="${REMOTE_DEPLOY_PATH:-/tmp/.stig_remote_$$}"

# Build the base SSH options array (no password here — use key or ssh-agent)
_remote_ssh_opts() {
    local host_spec="$1"
    local opts=(
        -o "StrictHostKeyChecking=accept-new"
        -o "ConnectTimeout=${REMOTE_SSH_TIMEOUT}"
        -o "BatchMode=yes"
        -o "ControlMaster=auto"
        -o "ControlPersist=60s"
        -o "ControlPath=${REMOTE_SSH_CONTROL_DIR}/%r@%h:%p"
        -p "${REMOTE_SSH_PORT}"
    )
    if [[ -n "${REMOTE_SSH_KEY}" ]]; then
        opts+=(-i "${REMOTE_SSH_KEY}")
    fi
    echo "${opts[@]}"
}

# Ensures the SSH multiplexing control socket directory exists
_remote_ensure_ctl_dir() {
    ensure_dir "${REMOTE_SSH_CONTROL_DIR}" 0700
}

# Test SSH connectivity to a remote host
# Usage: remote_test_connection <user@host>
remote_test_connection() {
    local host_spec="$1"
    _remote_ensure_ctl_dir
    local opts
    IFS=' ' read -r -a opts <<< "$(_remote_ssh_opts "${host_spec}")"
    ssh "${opts[@]}" "${host_spec}" "echo ok" > /dev/null 2>&1
}

# Executes a command string on a remote host and returns its stdout
# Usage: remote_exec <user@host> <command_string>
remote_exec() {
    local host_spec="$1"
    shift
    local cmd="$*"
    _remote_ensure_ctl_dir
    local opts
    IFS=' ' read -r -a opts <<< "$(_remote_ssh_opts "${host_spec}")"
    ssh "${opts[@]}" "${host_spec}" "${cmd}" 2>/dev/null
}

# Copies a local file or directory to the remote host
# Usage: remote_copy_to <user@host> <local_path> <remote_path>
remote_copy_to() {
    local host_spec="$1"
    local local_path="$2"
    local remote_path="$3"
    _remote_ensure_ctl_dir
    local opts
    IFS=' ' read -r -a opts <<< "$(_remote_ssh_opts "${host_spec}")"
    scp -r "${opts[@]}" "${local_path}" "${host_spec}:${remote_path}" > /dev/null 2>&1
}

# Retrieves a file from the remote host to a local destination
# Usage: remote_copy_from <user@host> <remote_path> <local_path>
remote_copy_from() {
    local host_spec="$1"
    local remote_path="$2"
    local local_path="$3"
    _remote_ensure_ctl_dir
    local opts
    IFS=' ' read -r -a opts <<< "$(_remote_ssh_opts "${host_spec}")"
    scp -r "${opts[@]}" "${host_spec}:${remote_path}" "${local_path}" > /dev/null 2>&1
}

# Packages the stig-linux framework and deploys it to a remote host
# Returns the remote deployment path on stdout
remote_deploy_framework() {
    local host_spec="$1"
    local deploy_dir="${REMOTE_DEPLOY_PATH}"

    log_info "remote" "Packaging framework for remote deployment to ${host_spec}..."

    # Create a minimal bundle: lib/, findings/, manifests/, main.sh, VERSION
    local bundle_tmp
    bundle_tmp="$(mktemp -d)"
    trap 'rm -rf "${bundle_tmp}"' RETURN

    cp -r \
        "${STIG_FRAMEWORK_DIR}/lib" \
        "${STIG_FRAMEWORK_DIR}/findings" \
        "${STIG_FRAMEWORK_DIR}/manifests" \
        "${STIG_FRAMEWORK_DIR}/main.sh" \
        "${STIG_FRAMEWORK_DIR}/VERSION" \
        "${bundle_tmp}/"

    # Optionally include exceptions.conf if present
    if [[ -f "${STIG_FRAMEWORK_DIR}/exceptions.conf" ]]; then
        cp "${STIG_FRAMEWORK_DIR}/exceptions.conf" "${bundle_tmp}/"
    fi

    # Deploy the bundle to the remote host
    log_info "remote" "Deploying to ${host_spec}:${deploy_dir}..."
    remote_exec "${host_spec}" "mkdir -p '${deploy_dir}' && chmod 700 '${deploy_dir}'"
    remote_copy_to "${host_spec}" "${bundle_tmp}/." "${deploy_dir}"
    remote_exec "${host_spec}" "chmod +x '${deploy_dir}/main.sh'"

    log_info "remote" "Framework deployed to ${host_spec}:${deploy_dir}"
    echo "${deploy_dir}"
}

# Cleans up the deployed framework from a remote host
remote_cleanup() {
    local host_spec="$1"
    local deploy_dir="${2:-${REMOTE_DEPLOY_PATH}}"
    log_debug "remote" "Cleaning up remote deployment at ${host_spec}:${deploy_dir}"
    remote_exec "${host_spec}" "rm -rf '${deploy_dir}'" 2>/dev/null || true
}

# Executes a full STIG scan on a remote host and fetches results back
# Usage: remote_scan_host <user@host> <mode> <dry_run> [<finding_id>] [<severity_filter>]
remote_scan_host() {
    local host_spec="$1"
    local mode="${2:-check}"
    local is_dry_run="${3:-true}"
    local finding_filter="${4:-}"
    local severity_filter="${5:-}"

    log_notice "remote" "======================================================"
    log_notice "remote" "Remote STIG Scan: ${host_spec} [Mode: ${mode}]"
    log_notice "remote" "Dry-Run: ${is_dry_run} | Severity: ${severity_filter:-ALL}"
    log_notice "remote" "======================================================"

    # Test connectivity first
    if ! remote_test_connection "${host_spec}"; then
        log_error "remote" "Cannot connect to ${host_spec}. Check SSH key, port, and host availability."
        return 1
    fi
    log_info "remote" "SSH connection verified: ${host_spec}"

    # Deploy framework
    local remote_dir
    remote_dir="$(remote_deploy_framework "${host_spec}")"
    trap "remote_cleanup '${host_spec}' '${remote_dir}'" RETURN

    # Build remote command
    local remote_cmd="'${remote_dir}/main.sh' ${mode}"
    [[ "${is_dry_run}" == "true" ]] && remote_cmd+=" --dry-run"
    [[ -n "${finding_filter}" ]] && remote_cmd+=" --finding '${finding_filter}'"
    [[ -n "${severity_filter}" ]] && remote_cmd+=" --severity '${severity_filter}'"
    remote_cmd+=" --quiet"

    # Build sudo wrapper if credentials are configured
    local exec_cmd="${remote_cmd}"
    if [[ -n "${STIG_SUDO_PASS:-}" ]]; then
        # Inject password via env var on remote (safer than argument)
        exec_cmd="STIG_SUDO_PASS='${STIG_SUDO_PASS}' ${remote_cmd}"
    fi

    log_info "remote" "Executing on ${host_spec}: ${mode} mode..."

    # Execute and capture output + exit code
    local remote_exit=0
    local remote_output
    remote_output="$(remote_exec "${host_spec}" "bash -c ${exec_cmd@Q}" 2>&1)" || remote_exit=$?

    # Stream output to local console
    echo "${remote_output}"

    # Retrieve generated reports if run was not dry-run
    if [[ "${is_dry_run}" != "true" ]]; then
        local remote_reports_dir="${remote_dir}/reports"
        local local_remote_results="${STIG_FRAMEWORK_DIR}/reports/remote_${host_spec//[^a-zA-Z0-9_-]/_}"
        ensure_dir "${local_remote_results}" 0755
        log_info "remote" "Fetching reports from ${host_spec}..."
        remote_copy_from "${host_spec}" "${remote_reports_dir}/." "${local_remote_results}" 2>/dev/null || true
        log_info "remote" "Remote reports saved to: ${local_remote_results}"
    fi

    log_notice "remote" "======================================================"
    log_notice "remote" "Remote scan complete: ${host_spec} (exit: ${remote_exit})"
    log_notice "remote" "======================================================"
    return ${remote_exit}
}

# Scans multiple hosts from a hosts file (one user@host per line)
# Usage: remote_scan_fleet <hosts_file> <mode> <dry_run>
remote_scan_fleet() {
    local hosts_file="$1"
    local mode="${2:-check}"
    local is_dry_run="${3:-true}"

    if [[ ! -f "${hosts_file}" ]]; then
        log_error "remote" "Fleet hosts file not found: '${hosts_file}'"
        return 1
    fi

    local fleet_pass=0
    local fleet_fail=0

    while IFS= read -r host_line || [[ -n "${host_line}" ]]; do
        # Strip comments and blank lines
        host_line="${host_line%%#*}"
        host_line="${host_line//[[:space:]]/}"
        [[ -z "${host_line}" ]] && continue

        log_notice "remote" "--- Fleet Host: ${host_line} ---"
        if remote_scan_host "${host_line}" "${mode}" "${is_dry_run}"; then
            fleet_pass=$((fleet_pass + 1))
        else
            fleet_fail=$((fleet_fail + 1))
            log_warn "remote" "Scan failed for host: ${host_line}"
        fi
    done < "${hosts_file}"

    log_notice "remote" "Fleet scan complete: ${fleet_pass} succeeded, ${fleet_fail} failed."
    [[ ${fleet_fail} -eq 0 ]]
}
