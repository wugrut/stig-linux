#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/poam.sh
# Plan of Action & Milestones (POA&M) generator.
# Produces DoD-compatible POA&M in CSV and HTML formats for eMASS import
# and executive reporting.
# ==============================================================================

RUNS_STATE_DIR="${RUNS_STATE_DIR:-${STIG_FRAMEWORK_DIR}/state/runs}"
REPORTS_DIR="${REPORTS_DIR:-${STIG_FRAMEWORK_DIR}/reports}"

# Default POA&M configuration (override via env vars)
POAM_SYSTEM_NAME="${POAM_SYSTEM_NAME:-UNDEFINED SYSTEM}"
POAM_RESPONSIBLE_ENTITY="${POAM_RESPONSIBLE_ENTITY:-System Owner}"
POAM_POC_NAME="${POAM_POC_NAME:-ISSO}"
POAM_POC_EMAIL="${POAM_POC_EMAIL:-isso@agency.gov}"
POAM_DEFAULT_DAYS_HIGH="${POAM_DEFAULT_DAYS_HIGH:-30}"
POAM_DEFAULT_DAYS_MEDIUM="${POAM_DEFAULT_DAYS_MEDIUM:-90}"
POAM_DEFAULT_DAYS_LOW="${POAM_DEFAULT_DAYS_LOW:-180}"

# Maps severity to CAT level (DISA convention)
_poam_cat_level() {
    case "$(echo "$1" | tr '[:lower:]' '[:upper:]')" in
        HIGH)   echo "CAT I" ;;
        MEDIUM) echo "CAT II" ;;
        LOW)    echo "CAT III" ;;
        *)      echo "CAT II" ;;
    esac
}

# Calculates scheduled completion date based on severity
_poam_completion_date() {
    local severity="$1"
    local days
    case "$(echo "${severity}" | tr '[:lower:]' '[:upper:]')" in
        HIGH)   days="${POAM_DEFAULT_DAYS_HIGH}" ;;
        MEDIUM) days="${POAM_DEFAULT_DAYS_MEDIUM}" ;;
        LOW)    days="${POAM_DEFAULT_DAYS_LOW}" ;;
        *)      days="${POAM_DEFAULT_DAYS_MEDIUM}" ;;
    esac
    # Pure bash date arithmetic (compatible without GNU date -d)
    date -u -d "+${days} days" +"%Y-%m-%d" 2>/dev/null || \
        date -u -v+${days}d +"%Y-%m-%d" 2>/dev/null || \
        echo "TBD"
}

# Determines POA&M status from finding status
_poam_status() {
    local finding_status="$1"
    case "${finding_status}" in
        compliant|remediated) echo "Completed" ;;
        accepted_risk)        echo "Risk Accepted" ;;
        not_applicable)       echo "Not Applicable" ;;
        manual)               echo "Ongoing" ;;
        open|failed)          echo "Ongoing" ;;
        planned)              echo "Planned" ;;
        *)                    echo "Ongoing" ;;
    esac
}

# Generates a DoD-compatible POA&M CSV file from a run's TSV data
# Usage: generate_poam_csv <run_id>
generate_poam_csv() {
    local run_id="${1:-$(ls -1t "${RUNS_STATE_DIR}"/*.meta 2>/dev/null | head -n1 | xargs basename .meta 2>/dev/null)}"

    if [[ -z "${run_id}" ]]; then
        log_error "poam" "No run ID specified and no runs found in state/runs/"
        return 1
    fi

    local tsv_file="${RUNS_STATE_DIR}/${run_id}.tsv"
    local meta_file="${RUNS_STATE_DIR}/${run_id}.meta"

    if [[ ! -f "${tsv_file}" ]]; then
        log_error "poam" "Run TSV not found: ${tsv_file}"
        return 1
    fi

    ensure_dir "${REPORTS_DIR}" 0755
    local poam_file="${REPORTS_DIR}/${run_id}_poam.csv"

    # Read run metadata
    local hostname benchmark mode start_ts
    hostname="$(grep "^HOSTNAME=" "${meta_file}" 2>/dev/null | cut -d= -f2 || echo "unknown")"
    benchmark="$(grep "^BENCHMARK_ID=" "${meta_file}" 2>/dev/null | cut -d= -f2 || echo "unknown")"
    mode="$(grep "^MODE=" "${meta_file}" 2>/dev/null | cut -d= -f2 || echo "check")"
    start_ts="$(grep "^START_TIMESTAMP=" "${meta_file}" 2>/dev/null | cut -d= -f2 || echo "unknown")"

    # Write CSV header (eMASS-compatible POA&M columns)
    cat > "${poam_file}" <<EOF
POAM_ID,System_Name,Control_Identifier,Finding_ID,Weakness_Name,CAT_Level,Asset,Status,Scheduled_Completion_Date,Responsible_Entity,POC_Name,POC_Email,Milestone,Source_Benchmark,Assessment_Date,Hostname,Severity,Details
EOF

    local seq=1
    while IFS=$'\t' read -r fid title sev status manual rollback details; do
        [[ "${fid}" == "FINDING_ID" ]] && continue
        [[ -z "${fid}" ]] && continue

        # Only include open/manual/failed/accepted_risk in the POA&M
        case "${status}" in
            compliant|remediated|not_applicable|unsupported) continue ;;
        esac

        local cat_level comp_date poam_status
        cat_level="$(_poam_cat_level "${sev}")"
        comp_date="$(_poam_completion_date "${sev}")"
        poam_status="$(_poam_status "${status}")"

        local week_ms="Verify ${fid} remediation and re-run compliance check"

        printf '%s,"%s","%s","%s","%s","%s","%s","%s","%s","%s","%s","%s","%s","%s","%s","%s","%s","%s"\n' \
            "POAM-$(printf '%04d' ${seq})" \
            "$(escape_csv_cell "${POAM_SYSTEM_NAME}")" \
            "" \
            "$(escape_csv_cell "${fid}")" \
            "$(escape_csv_cell "${title}")" \
            "${cat_level}" \
            "$(escape_csv_cell "${hostname}")" \
            "${poam_status}" \
            "${comp_date}" \
            "$(escape_csv_cell "${POAM_RESPONSIBLE_ENTITY}")" \
            "$(escape_csv_cell "${POAM_POC_NAME}")" \
            "$(escape_csv_cell "${POAM_POC_EMAIL}")" \
            "$(escape_csv_cell "${week_ms}")" \
            "$(escape_csv_cell "${benchmark}")" \
            "${start_ts}" \
            "$(escape_csv_cell "${hostname}")" \
            "${sev}" \
            "$(escape_csv_cell "${details}")" >> "${poam_file}"

        seq=$((seq + 1))
    done < "${tsv_file}"

    log_notice "poam" "POA&M CSV generated: ${poam_file} ($(( seq - 1 )) open items)"
    echo "${poam_file}"
}

# Generates a styled HTML POA&M report
# Usage: generate_poam_html <run_id>
generate_poam_html() {
    local run_id="${1:-$(ls -1t "${RUNS_STATE_DIR}"/*.meta 2>/dev/null | head -n1 | xargs basename .meta 2>/dev/null)}"

    if [[ -z "${run_id}" ]]; then
        log_error "poam" "No run ID specified and no runs found."
        return 1
    fi

    local tsv_file="${RUNS_STATE_DIR}/${run_id}.tsv"
    local meta_file="${RUNS_STATE_DIR}/${run_id}.meta"

    if [[ ! -f "${tsv_file}" ]]; then
        log_error "poam" "Run TSV not found: ${tsv_file}"
        return 1
    fi

    ensure_dir "${REPORTS_DIR}" 0755
    local html_file="${REPORTS_DIR}/${run_id}_poam.html"

    local hostname benchmark start_ts operator
    hostname="$(grep "^HOSTNAME=" "${meta_file}" 2>/dev/null | cut -d= -f2 || echo "unknown")"
    benchmark="$(grep "^BENCHMARK_ID=" "${meta_file}" 2>/dev/null | cut -d= -f2 || echo "unknown")"
    start_ts="$(grep "^START_TIMESTAMP=" "${meta_file}" 2>/dev/null | cut -d= -f2 || echo "unknown")"
    operator="$(grep "^OPERATOR=" "${meta_file}" 2>/dev/null | cut -d= -f2 || echo "unknown")"

    cat > "${html_file}" <<'HTMLEOF'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>POA&M Report</title>
<style>
  body { font-family: 'Segoe UI', Arial, sans-serif; background: #0f1117; color: #e2e8f0; margin: 0; padding: 24px; }
  h1 { color: #60a5fa; border-bottom: 2px solid #1e3a5f; padding-bottom: 12px; }
  .meta-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px; margin: 20px 0; }
  .meta-card { background: #1e2130; border: 1px solid #2d3748; border-radius: 8px; padding: 12px; }
  .meta-label { font-size: 11px; color: #94a3b8; text-transform: uppercase; letter-spacing: 0.05em; }
  .meta-value { font-size: 14px; font-weight: 600; color: #e2e8f0; margin-top: 4px; }
  table { width: 100%; border-collapse: collapse; margin-top: 24px; font-size: 13px; }
  th { background: #1e3a5f; color: #93c5fd; padding: 10px 12px; text-align: left; border-bottom: 2px solid #2563eb; }
  td { padding: 9px 12px; border-bottom: 1px solid #1e2130; vertical-align: top; }
  tr:hover td { background: #1a2235; }
  .cat1 { color: #f87171; font-weight: 700; }
  .cat2 { color: #fb923c; font-weight: 600; }
  .cat3 { color: #facc15; }
  .status-ongoing { color: #f87171; }
  .status-planned { color: #60a5fa; }
  .status-accepted { color: #a78bfa; }
  .disclaimer { background: #1e2130; border-left: 4px solid #f59e0b; padding: 12px 16px; margin: 20px 0; font-size: 12px; color: #94a3b8; }
  .export-btn { background: #2563eb; color: white; border: none; padding: 10px 20px; border-radius: 6px; cursor: pointer; margin: 8px 4px; font-size: 13px; }
  .export-btn:hover { background: #1d4ed8; }
</style>
</head>
<body>
<h1>📋 Plan of Action &amp; Milestones (POA&amp;M)</h1>
HTMLEOF

    cat >> "${html_file}" <<HTMLEOF
<div class="meta-grid">
  <div class="meta-card"><div class="meta-label">System / Asset</div><div class="meta-value">${hostname}</div></div>
  <div class="meta-card"><div class="meta-label">Benchmark</div><div class="meta-value">${benchmark}</div></div>
  <div class="meta-card"><div class="meta-label">Assessment Date</div><div class="meta-value">${start_ts}</div></div>
  <div class="meta-card"><div class="meta-label">Operator</div><div class="meta-value">${operator}</div></div>
  <div class="meta-card"><div class="meta-label">Run ID</div><div class="meta-value" style="font-family:monospace">${run_id}</div></div>
  <div class="meta-card"><div class="meta-label">System Name</div><div class="meta-value">${POAM_SYSTEM_NAME}</div></div>
</div>
<div class="disclaimer">
  <strong>⚠ OFFICIAL USE ONLY:</strong> This POA&amp;M was auto-generated by the stig-linux technical assessment engine and does not constitute a formal accreditation artifact until reviewed and signed by the ISSO and AO. Validate all findings before importing to eMASS.
</div>
<button class="export-btn" onclick="window.print()">🖨 Print / Export PDF</button>
<table>
<thead>
  <tr>
    <th>POA&amp;M ID</th>
    <th>Finding ID</th>
    <th>CAT</th>
    <th>Weakness</th>
    <th>Status</th>
    <th>Scheduled Completion</th>
    <th>Responsible</th>
    <th>Milestone</th>
  </tr>
</thead>
<tbody>
HTMLEOF

    local seq=1
    while IFS=$'\t' read -r fid title sev status manual rollback details; do
        [[ "${fid}" == "FINDING_ID" ]] && continue
        [[ -z "${fid}" ]] && continue
        case "${status}" in
            compliant|remediated|not_applicable|unsupported) continue ;;
        esac

        local cat_level comp_date poam_status cat_class status_class
        cat_level="$(_poam_cat_level "${sev}")"
        comp_date="$(_poam_completion_date "${sev}")"
        poam_status="$(_poam_status "${status}")"

        case "${cat_level}" in
            "CAT I")   cat_class="cat1" ;;
            "CAT II")  cat_class="cat2" ;;
            "CAT III") cat_class="cat3" ;;
            *)         cat_class="" ;;
        esac

        case "${poam_status}" in
            Ongoing)       status_class="status-ongoing" ;;
            Planned)       status_class="status-planned" ;;
            "Risk Accepted") status_class="status-accepted" ;;
            *)             status_class="" ;;
        esac

        cat >> "${html_file}" <<ROWEOF
  <tr>
    <td style="font-family:monospace">POAM-$(printf '%04d' ${seq})</td>
    <td style="font-family:monospace;font-weight:600">${fid}</td>
    <td class="${cat_class}">${cat_level}</td>
    <td>${title}</td>
    <td class="${status_class}">${poam_status}</td>
    <td>${comp_date}</td>
    <td>${POAM_RESPONSIBLE_ENTITY}</td>
    <td style="color:#94a3b8;font-size:12px">Verify and remediate ${fid}</td>
  </tr>
ROWEOF
        seq=$((seq + 1))
    done < "${tsv_file}"

    cat >> "${html_file}" <<'HTMLEOF'
</tbody>
</table>
</body>
</html>
HTMLEOF

    log_notice "poam" "POA&M HTML report generated: ${html_file}"
    echo "${html_file}"
}
