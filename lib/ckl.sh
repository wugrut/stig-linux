#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/ckl.sh
# DISA STIG Viewer 2 Checklist (.ckl) XML export.
# Generates a pre-filled .ckl file from run state data for import into
# STIG Viewer 2 and eMASS.
# ==============================================================================

RUNS_STATE_DIR="${RUNS_STATE_DIR:-${STIG_FRAMEWORK_DIR}/state/runs}"
REPORTS_DIR="${REPORTS_DIR:-${STIG_FRAMEWORK_DIR}/reports}"

# Maps finding status to STIG Viewer STATUS values
_ckl_status() {
    case "$1" in
        compliant|remediated) echo "NotAFinding" ;;
        not_applicable)       echo "Not_Applicable" ;;
        open|failed)          echo "Open" ;;
        manual)               echo "Not_Reviewed" ;;
        accepted_risk)        echo "Not_Applicable" ;;
        *)                    echo "Not_Reviewed" ;;
    esac
}

# Maps severity to STIG Viewer severity override
_ckl_severity() {
    case "$(echo "$1" | tr '[:lower:]' '[:upper:]')" in
        HIGH)   echo "high" ;;
        MEDIUM) echo "medium" ;;
        LOW)    echo "low" ;;
        *)      echo "medium" ;;
    esac
}

# Escapes a string for XML embedding
_xml_escape() {
    local s="$1"
    s="${s//&/&amp;}"
    s="${s//</&lt;}"
    s="${s//>/&gt;}"
    s="${s//\"/&quot;}"
    s="${s//\'/&apos;}"
    printf '%s' "${s}"
}

# Generates a STIG Viewer 2 compatible .ckl XML checklist
# Usage: generate_ckl <run_id> [<benchmark_title>]
generate_ckl() {
    local run_id="${1:-$(ls -1t "${RUNS_STATE_DIR}"/*.meta 2>/dev/null | head -n1 | xargs -I{} basename {} .meta 2>/dev/null)}"
    local benchmark_title="${2:-Linux STIG Benchmark}"

    if [[ -z "${run_id}" ]]; then
        log_error "ckl" "No run ID specified and no runs found."
        return 1
    fi

    local tsv_file="${RUNS_STATE_DIR}/${run_id}.tsv"
    local meta_file="${RUNS_STATE_DIR}/${run_id}.meta"

    if [[ ! -f "${tsv_file}" ]]; then
        log_error "ckl" "Run TSV not found: ${tsv_file}"
        return 1
    fi

    ensure_dir "${REPORTS_DIR}" 0755
    local ckl_file="${REPORTS_DIR}/${run_id}_checklist.ckl"

    # Read metadata
    local hostname fqdn os_name os_version benchmark_id
    hostname="$(grep "^HOSTNAME=" "${meta_file}" 2>/dev/null | cut -d= -f2 || echo "unknown")"
    fqdn="$(grep "^FQDN=" "${meta_file}" 2>/dev/null | cut -d= -f2 || echo "unknown")"
    os_name="$(grep -E "^(OS_NAME|DETECTED_OS_NAME)=" "${meta_file}" 2>/dev/null | head -n1 | cut -d= -f2 || echo "Linux")"
    os_version="$(grep "^OS_VERSION_ID=" "${meta_file}" 2>/dev/null | cut -d= -f2 || echo "unknown")"
    benchmark_id="$(grep "^BENCHMARK_ID=" "${meta_file}" 2>/dev/null | cut -d= -f2 || echo "STIG")"

    local gen_ts
    gen_ts="$(get_iso_timestamp)"

    # Write CKL XML header and asset info
    cat > "${ckl_file}" <<XMLEOF
<?xml version="1.0" encoding="UTF-8"?>
<!--DISA STIG Viewer :: stig-linux generated checklist-->
<!--Run ID: ${run_id} | Generated: ${gen_ts}-->
<CHECKLIST>
  <ASSET>
    <ROLE>None</ROLE>
    <ASSET_TYPE>Computing</ASSET_TYPE>
    <HOST_NAME>$(_xml_escape "${hostname}")</HOST_NAME>
    <HOST_IP></HOST_IP>
    <HOST_MAC></HOST_MAC>
    <HOST_FQDN>$(_xml_escape "${fqdn}")</HOST_FQDN>
    <TECH_AREA></TECH_AREA>
    <TARGET_KEY></TARGET_KEY>
    <WEB_OR_DATABASE>false</WEB_OR_DATABASE>
    <WEB_DB_SITE></WEB_DB_SITE>
    <WEB_DB_INSTANCE></WEB_DB_INSTANCE>
  </ASSET>
  <STIGS>
    <iSTIG>
      <STIG_INFO>
        <SI_DATA>
          <SID_NAME>version</SID_NAME>
          <SID_DATA>1</SID_DATA>
        </SI_DATA>
        <SI_DATA>
          <SID_NAME>classification</SID_NAME>
          <SID_DATA>UNCLASSIFIED</SID_DATA>
        </SI_DATA>
        <SI_DATA>
          <SID_NAME>customname</SID_NAME>
          <SID_DATA></SID_DATA>
        </SI_DATA>
        <SI_DATA>
          <SID_NAME>stigid</SID_NAME>
          <SID_DATA>$(_xml_escape "${benchmark_id}")</SID_DATA>
        </SI_DATA>
        <SI_DATA>
          <SID_NAME>description</SID_NAME>
          <SID_DATA>$(_xml_escape "${benchmark_title}")</SID_DATA>
        </SI_DATA>
        <SI_DATA>
          <SID_NAME>filename</SID_NAME>
          <SID_DATA>${run_id}_checklist.ckl</SID_DATA>
        </SI_DATA>
        <SI_DATA>
          <SID_NAME>releaseinfo</SID_NAME>
          <SID_DATA>stig-linux automated assessment</SID_DATA>
        </SI_DATA>
        <SI_DATA>
          <SID_NAME>title</SID_NAME>
          <SID_DATA>$(_xml_escape "${benchmark_title}")</SID_DATA>
        </SI_DATA>
        <SI_DATA>
          <SID_NAME>uuid</SID_NAME>
          <SID_DATA>${run_id}</SID_DATA>
        </SI_DATA>
        <SI_DATA>
          <SID_NAME>notice</SID_NAME>
          <SID_DATA>terms-of-use</SID_DATA>
        </SI_DATA>
        <SI_DATA>
          <SID_NAME>source</SID_NAME>
          <SID_DATA>STIG.DOD.MIL</SID_DATA>
        </SI_DATA>
      </STIG_INFO>
XMLEOF

    # Write each finding as a VULN block
    while IFS=$'\t' read -r fid title sev status manual rollback details; do
        [[ "${fid}" == "FINDING_ID" ]] && continue
        [[ -z "${fid}" ]] && continue

        local ckl_status ckl_sev safe_title safe_details safe_fid vuln_num
        ckl_status="$(_ckl_status "${status}")"
        ckl_sev="$(_ckl_severity "${sev}")"
        safe_title="$(_xml_escape "${title}")"
        safe_details="$(_xml_escape "${details}")"
        safe_fid="$(_xml_escape "${fid}")"
        # Extract numeric part of finding ID for VULN_NUM
        vuln_num="$(echo "${fid}" | grep -oE '[0-9]+' | tail -n1 || echo "0")"

        cat >> "${ckl_file}" <<VULNEOF
      <VULN>
        <STIG_DATA>
          <VULN_ATTRIBUTE>Vuln_Num</VULN_ATTRIBUTE>
          <ATTRIBUTE_DATA>V-${vuln_num}</ATTRIBUTE_DATA>
        </STIG_DATA>
        <STIG_DATA>
          <VULN_ATTRIBUTE>Severity</VULN_ATTRIBUTE>
          <ATTRIBUTE_DATA>${ckl_sev}</ATTRIBUTE_DATA>
        </STIG_DATA>
        <STIG_DATA>
          <VULN_ATTRIBUTE>Group_Title</VULN_ATTRIBUTE>
          <ATTRIBUTE_DATA>${safe_fid}</ATTRIBUTE_DATA>
        </STIG_DATA>
        <STIG_DATA>
          <VULN_ATTRIBUTE>Rule_Title</VULN_ATTRIBUTE>
          <ATTRIBUTE_DATA>${safe_title}</ATTRIBUTE_DATA>
        </STIG_DATA>
        <STIG_DATA>
          <VULN_ATTRIBUTE>Documentable</VULN_ATTRIBUTE>
          <ATTRIBUTE_DATA>false</ATTRIBUTE_DATA>
        </STIG_DATA>
        <STATUS>${ckl_status}</STATUS>
        <FINDING_DETAILS>${safe_details}</FINDING_DETAILS>
        <COMMENTS>Auto-assessed by stig-linux ${STIG_FRAMEWORK_VERSION} on ${gen_ts}</COMMENTS>
        <SEVERITY_OVERRIDE></SEVERITY_OVERRIDE>
        <SEVERITY_JUSTIFICATION></SEVERITY_JUSTIFICATION>
      </VULN>
VULNEOF
    done < "${tsv_file}"

    # Close XML
    cat >> "${ckl_file}" <<'XMLEOF'
    </iSTIG>
  </STIGS>
</CHECKLIST>
XMLEOF

    log_notice "ckl" "STIG Viewer .ckl checklist generated: ${ckl_file}"
    echo "${ckl_file}"
}
