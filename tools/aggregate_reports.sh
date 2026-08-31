#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: tools/aggregate_reports.sh
# Multi-host state aggregator and self-contained interactive visual HTML dashboard.
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export STIG_FRAMEWORK_DIR="${SCRIPT_DIR}"

source "${STIG_FRAMEWORK_DIR}/lib/common.sh"
source "${STIG_FRAMEWORK_DIR}/lib/logging.sh"

HOSTS_DIR="${STIG_FRAMEWORK_DIR}/state/hosts"
RUNS_DIR="${STIG_FRAMEWORK_DIR}/state/runs"
REPORTS_DIR="${STIG_FRAMEWORK_DIR}/reports"

ensure_dir "${REPORTS_DIR}" 0755

HTML_OUT="${REPORTS_DIR}/enterprise_dashboard.html"
CSV_OUT="${REPORTS_DIR}/enterprise_summary.csv"
MD_OUT="${REPORTS_DIR}/enterprise_summary.md"

log_notice "aggregator" "Aggregating multi-host STIG state from '${HOSTS_DIR}'..."

# Collect Host files
host_files=("${HOSTS_DIR}"/*.conf)
if [[ ! -e "${host_files[0]}" ]]; then
    log_warn "aggregator" "No host profiles found in '${HOSTS_DIR}'."
    exit 0
fi

total_hosts="${#host_files[@]}"
total_evaluated_findings=0
total_compliant=0
total_open=0
total_manual=0
total_failed=0

# Prepare CSV output
cat <<EOF > "${CSV_OUT}"
Hostname,FQDN,OSTarget,OSName,Kernel,LastSeen,LastRunID,LastMode,TotalFindings,Compliant,Open,Manual,Failed
EOF

# Parse Hosts
declare -a host_names=()
declare -a host_fqdns=()
declare -a host_targets=()
declare -a host_osnames=()
declare -a host_kernels=()
declare -a host_lastseen=()
declare -a host_runids=()
declare -a host_modes=()
declare -a host_totals=()
declare -a host_comps=()
declare -a host_opens=()
declare -a host_mans=()
declare -a host_fails=()

for h_file in "${HOSTS_DIR}"/*.conf; do
    [[ ! -f "${h_file}" ]] && continue

    h_name="$(grep "^HOSTNAME=" "${h_file}" | cut -d'=' -f2-)"
    h_fqdn="$(grep "^FQDN=" "${h_file}" | cut -d'=' -f2-)"
    h_target="$(grep "^OS_TARGET=" "${h_file}" | cut -d'=' -f2-)"
    h_osname="$(grep "^OS_NAME=" "${h_file}" | cut -d'=' -f2-)"
    h_kernel="$(grep "^KERNEL=" "${h_file}" | cut -d'=' -f2-)"
    h_lastseen="$(grep "^LAST_SEEN=" "${h_file}" | cut -d'=' -f2-)"
    h_runid="$(grep "^LAST_RUN_ID=" "${h_file}" | cut -d'=' -f2-)"
    h_mode="$(grep "^LAST_MODE=" "${h_file}" | cut -d'=' -f2-)"

    # Look up last run metrics
    r_meta="${RUNS_DIR}/${h_runid}.meta"
    f_total=0; f_comp=0; f_open=0; f_man=0; f_fail=0;
    if [[ -f "${r_meta}" ]]; then
        f_total="$(grep "^TOTAL_FINDINGS=" "${r_meta}" | cut -d'=' -f2- || echo 0)"
        c_comp="$(grep "^COUNT_COMPLIANT=" "${r_meta}" | cut -d'=' -f2- || echo 0)"
        c_rem="$(grep "^COUNT_REMEDIATED=" "${r_meta}" | cut -d'=' -f2- || echo 0)"
        f_comp=$((c_comp + c_rem))
        f_open="$(grep "^COUNT_OPEN=" "${r_meta}" | cut -d'=' -f2- || echo 0)"
        f_man="$(grep "^COUNT_MANUAL=" "${r_meta}" | cut -d'=' -f2- || echo 0)"
        f_fail="$(grep "^COUNT_FAILED=" "${r_meta}" | cut -d'=' -f2- || echo 0)"
    fi

    host_names+=("${h_name}")
    host_fqdns+=("${h_fqdn}")
    host_targets+=("${h_target}")
    host_osnames+=("${h_osname}")
    host_kernels+=("${h_kernel}")
    host_lastseen+=("${h_lastseen}")
    host_runids+=("${h_runid}")
    host_modes+=("${h_mode}")
    host_totals+=("${f_total}")
    host_comps+=("${f_comp}")
    host_opens+=("${f_open}")
    host_mans+=("${f_man}")
    host_fails+=("${f_fail}")

    total_evaluated_findings=$((total_evaluated_findings + f_total))
    total_compliant=$((total_compliant + f_comp))
    total_open=$((total_open + f_open))
    total_manual=$((total_manual + f_man))
    total_failed=$((total_failed + f_fail))

    printf "%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n" \
        "$(escape_csv_cell "${h_name}")" \
        "$(escape_csv_cell "${h_fqdn}")" \
        "$(escape_csv_cell "${h_target}")" \
        "$(escape_csv_cell "${h_osname}")" \
        "$(escape_csv_cell "${h_kernel}")" \
        "$(escape_csv_cell "${h_lastseen}")" \
        "$(escape_csv_cell "${h_runid}")" \
        "$(escape_csv_cell "${h_mode}")" \
        "${f_total}" "${f_comp}" "${f_open}" "${f_man}" "${f_fail}" >> "${CSV_OUT}"
done

overall_pct=0
if [[ "${total_evaluated_findings}" -gt 0 ]]; then
    overall_pct=$(( (total_compliant * 100) / total_evaluated_findings ))
fi

# Generate Markdown Summary
cat <<EOF > "${MD_OUT}"
# Enterprise STIG Compliance Assessment Rollup

Generated: $(get_iso_timestamp)

## Global Fleet Metrics
- **Total Registered Hosts**: ${total_hosts}
- **Overall Fleet Technical Compliance**: ${overall_pct}%
- **Total Findings Evaluated**: ${total_evaluated_findings}
- **Compliant / Remediated Rules**: ${total_compliant}
- **Open Non-Compliant Rules**: ${total_open}
- **Manual Reviews Pending**: ${total_manual}
- **Failed Checks**: ${total_failed}

## Managed Host Inventory Status

| Hostname | Target OS | Last Seen | Last Run | Mode | Total Rules | Compliant | Open | Manual |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
EOF

for (( i=0; i<total_hosts; i++ )); do
    cat <<EOF >> "${MD_OUT}"
| **${host_names[i]}** | \`${host_targets[i]}\` | ${host_lastseen[i]} | \`${host_runids[i]}\` | \`${host_modes[i]}\` | ${host_totals[i]} | **${host_comps[i]}** | ${host_opens[i]} | ${host_mans[i]} |
EOF
done

# Generate Interactive Visual HTML Dashboard
cat <<EOF > "${HTML_OUT}"
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Enterprise STIG Compliance Dashboard</title>
<style>
  :root {
    --bg: #0d1117;
    --surface: #161b22;
    --surface-border: #30363d;
    --text-main: #c9d1d9;
    --text-muted: #8b949e;
    --accent-blue: #58a6ff;
    --accent-green: #3fb950;
    --accent-yellow: #d29922;
    --accent-red: #f85149;
    --accent-purple: #bc8cff;
  }
  * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif; }
  body { background: var(--bg); color: var(--text-main); padding: 24px; }
  .container { max-width: 1200px; margin: 0 auto; }
  header { margin-bottom: 24px; border-bottom: 1px solid var(--surface-border); padding-bottom: 16px; display: flex; justify-content: space-between; align-items: center; }
  h1 { font-size: 24px; color: #fff; font-weight: 600; display: flex; align-items: center; gap: 10px; }
  .badge { background: #21262d; border: 1px solid var(--surface-border); padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 600; }
  .grid-kpi { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 16px; margin-bottom: 24px; }
  .kpi-card { background: var(--surface); border: 1px solid var(--surface-border); border-radius: 8px; padding: 18px; }
  .kpi-title { font-size: 13px; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 8px; }
  .kpi-val { font-size: 28px; font-weight: 700; color: #fff; }
  .kpi-val.green { color: var(--accent-green); }
  .kpi-val.red { color: var(--accent-red); }
  .kpi-val.yellow { color: var(--accent-yellow); }
  .card { background: var(--surface); border: 1px solid var(--surface-border); border-radius: 8px; padding: 20px; margin-bottom: 24px; }
  .card-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px; }
  .card-title { font-size: 18px; font-weight: 600; color: #fff; }
  .search-box { background: #0d1117; border: 1px solid var(--surface-border); padding: 8px 14px; border-radius: 6px; color: #fff; font-size: 14px; width: 280px; }
  table { width: 100%; border-collapse: collapse; text-align: left; font-size: 14px; }
  th { background: #21262d; color: var(--text-muted); padding: 10px 12px; font-weight: 600; border-bottom: 1px solid var(--surface-border); }
  td { padding: 12px; border-bottom: 1px solid var(--surface-border); }
  tr:hover td { background: rgba(255,255,255,0.02); }
  .pill { display: inline-block; padding: 2px 8px; border-radius: 4px; font-size: 12px; font-weight: 600; }
  .pill-green { background: rgba(63, 185, 80, 0.15); color: var(--accent-green); border: 1px solid rgba(63, 185, 80, 0.4); }
  .pill-red { background: rgba(248, 81, 73, 0.15); color: var(--accent-red); border: 1px solid rgba(248, 81, 73, 0.4); }
  .pill-yellow { background: rgba(210, 153, 34, 0.15); color: var(--accent-yellow); border: 1px solid rgba(210, 153, 34, 0.4); }
  .progress-bar-bg { background: #21262d; border-radius: 4px; height: 8px; overflow: hidden; width: 100px; display: inline-block; vertical-align: middle; margin-right: 8px; }
  .progress-bar-fill { background: var(--accent-green); height: 100%; }
</style>
</head>
<body>
<div class="container">
  <header>
    <h1>🛡️ Linux STIG Technical Assessment Rollup</h1>
    <span class="badge">Generated: $(get_iso_timestamp)</span>
  </header>

  <div class="grid-kpi">
    <div class="kpi-card">
      <div class="kpi-title">Managed Hosts</div>
      <div class="kpi-val">${total_hosts}</div>
    </div>
    <div class="kpi-card">
      <div class="kpi-title">Fleet Compliance</div>
      <div class="kpi-val green">${overall_pct}%</div>
    </div>
    <div class="kpi-card">
      <div class="kpi-title">Compliant Checks</div>
      <div class="kpi-val green">${total_compliant}</div>
    </div>
    <div class="kpi-card">
      <div class="kpi-title">Open Findings</div>
      <div class="kpi-val red">${total_open}</div>
    </div>
    <div class="kpi-card">
      <div class="kpi-title">Manual Reviews</div>
      <div class="kpi-val yellow">${total_manual}</div>
    </div>
  </div>

  <div class="card">
    <div class="card-header">
      <div class="card-title">Managed Host Fleet Status</div>
      <input type="text" class="search-box" id="hostFilter" placeholder="Filter hosts..." onkeyup="filterTable('hostTable', 'hostFilter')">
    </div>
    <table id="hostTable">
      <thead>
        <tr>
          <th>Hostname</th>
          <th>FQDN</th>
          <th>OS Target</th>
          <th>Kernel</th>
          <th>Last Run</th>
          <th>Compliance</th>
          <th>Rules</th>
        </tr>
      </thead>
      <tbody>
EOF

for (( i=0; i<total_hosts; i++ )); do
    h_pct=0
    if [[ "${host_totals[i]}" -gt 0 ]]; then
        h_pct=$(( (host_comps[i] * 100) / host_totals[i] ))
    fi

    cat <<EOF >> "${HTML_OUT}"
        <tr>
          <td><strong>${host_names[i]}</strong></td>
          <td>${host_fqdns[i]}</td>
          <td><span class="pill pill-green">${host_targets[i]}</span></td>
          <td>${host_kernels[i]}</td>
          <td><code>${host_runids[i]}</code></td>
          <td>
            <div class="progress-bar-bg"><div class="progress-bar-fill" style="width: ${h_pct}%;"></div></div>
            <strong>${h_pct}%</strong>
          </td>
          <td>
            <span class="pill pill-green">${host_comps[i]} pass</span>
            <span class="pill pill-red">${host_opens[i]} open</span>
          </td>
        </tr>
EOF
done

cat <<EOF >> "${HTML_OUT}"
      </tbody>
    </table>
  </div>
</div>

<script>
function filterTable(tableId, inputId) {
  var input = document.getElementById(inputId);
  var filter = input.value.toUpperCase();
  var table = document.getElementById(tableId);
  var tr = table.getElementsByTagName("tr");
  for (var i = 1; i < tr.length; i++) {
    var txtValue = tr[i].textContent || tr[i].innerText;
    if (txtValue.toUpperCase().indexOf(filter) > -1) {
      tr[i].style.display = "";
    } else {
      tr[i].style.display = "none";
    }
  }
}
</script>
</body>
</html>
EOF

log_notice "aggregator" "Generated Enterprise Dashboard at: ${HTML_OUT}"
log_info "aggregator" "Generated Summary CSV: ${CSV_OUT}"
log_info "aggregator" "Generated Summary Markdown: ${MD_OUT}"
