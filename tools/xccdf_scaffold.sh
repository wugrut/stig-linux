#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: tools/xccdf_scaffold.sh
# Ingests DISA STIG XCCDF XML benchmarks and auto-scaffolds finding shell modules.
# Requires: Pure Bash, awk, sed, grep (Zero Python / Zero jq / Zero xmlstarlet).
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export STIG_FRAMEWORK_DIR="${SCRIPT_DIR}"

source "${STIG_FRAMEWORK_DIR}/lib/common.sh"
source "${STIG_FRAMEWORK_DIR}/lib/logging.sh"

show_usage() {
    cat <<EOF
${CLR_BOLD}DISA STIG XCCDF Benchmark Scaffolder${CLR_RESET}
Usage: $(basename "$0") <PATH_TO_XCCDF_XML> [OPTIONS]

${CLR_BOLD}OPTIONS:${CLR_RESET}
  -o, --output-dir <dir>  Target output directory for findings (Default: findings/scaffolded)
  -m, --manifest <file>   Target manifest file to generate (Default: manifests/scaffolded.conf)
  -t, --target-os <os>    Target OS identifier (e.g. rhel8, rhel9, ubuntu20, ubuntu22)
  -l, --limit <num>       Limit number of findings to generate (Default: unlimited)
  -h, --help              Show this help message

${CLR_BOLD}EXAMPLE:${CLR_RESET}
  ./tools/xccdf_scaffold.sh /path/to/U_CAN_Ubuntu_20-04_LTS_STIG_V1R2_Manual-xccdf.xml \\
      --target-os ubuntu20 --output-dir findings/ubuntu --limit 10
EOF
}

XCCDF_FILE=""
OUTPUT_DIR="${STIG_FRAMEWORK_DIR}/findings/scaffolded"
MANIFEST_OUT="${STIG_FRAMEWORK_DIR}/manifests/scaffolded.conf"
TARGET_OS="common"
LIMIT=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        -o|--output-dir)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        -m|--manifest)
            MANIFEST_OUT="$2"
            shift 2
            ;;
        -t|--target-os)
            TARGET_OS="$2"
            shift 2
            ;;
        -l|--limit)
            LIMIT="$2"
            shift 2
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        -*)
            log_error "xccdf" "Unknown option: $1"
            show_usage
            exit 1
            ;;
        *)
            if [[ -z "${XCCDF_FILE}" ]]; then
                XCCDF_FILE="$1"
                shift
            else
                log_error "xccdf" "Unexpected argument: $1"
                exit 1
            fi
            ;;
    esac
done

if [[ -z "${XCCDF_FILE}" || ! -f "${XCCDF_FILE}" ]]; then
    log_error "xccdf" "Valid XCCDF XML benchmark file required."
    show_usage
    exit 1
fi

ensure_dir "${OUTPUT_DIR}" 0755
ensure_dir "$(dirname "${MANIFEST_OUT}")" 0755

log_notice "xccdf" "Parsing XCCDF XML: ${XCCDF_FILE}"
log_info "xccdf" "Output directory: ${OUTPUT_DIR}"

# Extract Benchmark metadata
BENCHMARK_TITLE="$(grep -m 1 "<Benchmark" "${XCCDF_FILE}" -A 5 | grep "<title" | sed -E 's/.*<title[^>]*>([^<]*)<\/title>.*/\1/' || echo "Imported STIG Benchmark")"
BENCHMARK_ID="$(grep -m 1 "<Benchmark" "${XCCDF_FILE}" | sed -E 's/.*id="([^"]*)".*/\1/' || echo "BENCHMARK-IMPORTED")"

# Stream parse <Group> blocks using awk
TMP_DIR="$(mktemp -d "${STIG_FRAMEWORK_DIR}/state/tmp_xccdf_XXXXXX" 2>/dev/null || mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

awk '
BEGIN {
    in_group = 0;
    group_id = "";
    title = "";
    severity = "medium";
    desc = "";
    fixtext = "";
    checktext = "";
    count = 0;
}

/<Group id="V-/ {
    in_group = 1;
    match($0, /id="([^"]+)"/, arr);
    group_id = arr[1];
    gsub(/[^a-zA-Z0-9_-]/, "", group_id);
    title = "";
    severity = "medium";
    desc = "";
    fixtext = "";
    checktext = "";
    next;
}

in_group && /<Rule / {
    match($0, /severity="([^"]+)"/, arr);
    if (arr[1] != "") severity = arr[1];
}

in_group && /<title>/ {
    match($0, /<title>([^<]+)<\/title>/, arr);
    if (arr[1] != "") title = arr[1];
}

in_group && /<description>/ {
    desc_line = $0;
    gsub(/<[^>]+>/, "", desc_line);
    desc = desc_line;
}

in_group && /<fixtext/ {
    fix_line = $0;
    gsub(/<[^>]+>/, "", fix_line);
    fixtext = fix_line;
}

in_group && /<check-content>/ {
    chk_line = $0;
    gsub(/<[^>]+>/, "", chk_line);
    checktext = chk_line;
}

in_group && /<\/Group>/ {
    if (group_id != "") {
        count++;
        out_file = sprintf("%s/%s.raw", tmp_dir, group_id);
        printf "ID=%s\nSEVERITY=%s\nTITLE=%s\nDESC=%s\nFIX=%s\nCHECK=%s\n", group_id, toupper(severity), title, desc, fixtext, checktext > out_file;
        close(out_file);
    }
    in_group = 0;
    group_id = "";
}
' tmp_dir="${TMP_DIR}" "${XCCDF_FILE}"

raw_files=("${TMP_DIR}"/*.raw)
total_parsed="${#raw_files[@]}"

if [[ ! -e "${raw_files[0]}" ]]; then
    log_warn "xccdf" "No <Group id=\"V-...\"> findings matched in '${XCCDF_FILE}'."
    exit 0
fi

log_info "xccdf" "Extracted ${total_parsed} raw findings from benchmark."

# Initialize Manifest output
cat <<EOF > "${MANIFEST_OUT}"
# STIG Benchmark Manifest (Auto-Generated from XCCDF)
BENCHMARK_ID=${BENCHMARK_ID}
BENCHMARK_TITLE=${BENCHMARK_TITLE}
BENCHMARK_VERSION=V1
BENCHMARK_RELEASE=R1
TARGET_OS=${TARGET_OS}

[FINDINGS]
EOF

generated_count=0

for r_file in "${TMP_DIR}"/*.raw; do
    [[ ! -f "${r_file}" ]] && continue
    if [[ "${LIMIT}" -gt 0 && "${generated_count}" -ge "${LIMIT}" ]]; then
        break
    fi

    v_id="$(grep "^ID=" "${r_file}" | cut -d'=' -f2-)"
    v_sev="$(grep "^SEVERITY=" "${r_file}" | cut -d'=' -f2-)"
    v_title="$(grep "^TITLE=" "${r_file}" | cut -d'=' -f2- | sed 's/"/\\"/g')"
    v_desc="$(grep "^DESC=" "${r_file}" | cut -d'=' -f2- | sed 's/"/\\"/g')"
    v_fix="$(grep "^FIX=" "${r_file}" | cut -d'=' -f2- | sed 's/"/\\"/g')"
    v_check="$(grep "^CHECK=" "${r_file}" | cut -d'=' -f2- | sed 's/"/\\"/g')"

    # Clean function and file name (V-238200 -> V_238200)
    func_name="${v_id//-/_}"
    script_out="${OUTPUT_DIR}/${func_name}.sh"

    cat <<EOF > "${script_out}"
#!/usr/bin/env bash
# ==============================================================================
# Finding Module: ${func_name} (Auto-scaffolded from DISA STIG XCCDF)
# Title: ${v_title}
# Severity: ${v_sev}
# Target OS: ${TARGET_OS}
# ==============================================================================

${func_name}_meta() {
    cat <<META_EOF
ID=${v_id}
TITLE=${v_title}
SEVERITY=${v_sev}
SUPPORTED_OS=${TARGET_OS}
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=${v_desc}
META_EOF
}

${func_name}_applicable() {
    # Verify prerequisites for target system
    return 0
}

${func_name}_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
${v_check}

DISA STIG REMEDIATION FIX TEXT:
${v_fix}
MANUAL_EOF
}

${func_name}_check() {
    # TODO: Implement automated compliance logic based on DISA check text
    # Defaulting to MANUAL review until automated test is customized
    echo "\${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

${func_name}_apply() {
    local run_id="\${1:-}"
    local is_dry_run="\${2:-false}"

    if [[ "\${is_dry_run}" == "true" ]]; then
        echo "\${STATUS_PLANNED}: [Dry-Run] Manual remediation required: ${v_title}"
        return 0
    fi

    echo "\${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

${func_name}_verify() {
    ${func_name}_check
}
EOF
    chmod 0755 "${script_out}"
    echo "${func_name}" >> "${MANIFEST_OUT}"
    generated_count=$((generated_count + 1))
done

log_notice "xccdf" "Successfully scaffolded ${generated_count} finding modules in '${OUTPUT_DIR}'"
log_notice "xccdf" "Generated manifest at '${MANIFEST_OUT}'"
