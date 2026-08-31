// ==============================================================================
// stig-linux :: web/app.js  v2.0
// Live API-connected frontend controller for STIG Linux Web Console.
// Integrates with the Bash API daemon on port 8086 for real execution.
// ==============================================================================

// ── API Configuration ─────────────────────────────────────────────────────────
let API_BASE = '';
let API_TOKEN = '';
let STATIC_BASE = window.location.origin;

// Load API config from api_config.json (written by web_gui.sh on startup)
async function loadApiConfig() {
  try {
    const r = await fetch('/api_config.json');
    if (r.ok) {
      const cfg = await r.json();
      API_BASE = cfg.api_base || `http://127.0.0.1:8086`;
      API_TOKEN = cfg.token || '';
      STATIC_BASE = cfg.static_base || window.location.origin;
    }
  } catch {
    API_BASE = `http://127.0.0.1:8086`;
  }
}

// ── State ─────────────────────────────────────────────────────────────────────
let currentJobId = null;
let jobPollInterval = null;
let activeSeverityFilter = '';
let authCredentials = { host: '127.0.0.1', user: 'root', method: 'sudo_pass' };
// NOTE: password is never stored in state — only used transiently in API calls

let findingsList = [];
let runHistory = [];

// ── API Helpers ────────────────────────────────────────────────────────────────
async function apiGet(path) {
  try {
    const res = await fetch(`${API_BASE}${path}`, {
      headers: { 'X-STIG-Token': API_TOKEN }
    });
    if (!res.ok) return null;
    return await res.json();
  } catch { return null; }
}

async function apiPost(path, body) {
  try {
    const res = await fetch(`${API_BASE}${path}`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-STIG-Token': API_TOKEN
      },
      body: JSON.stringify(body)
    });
    if (!res.ok) return null;
    return await res.json();
  } catch { return null; }
}

// ── Initialization ─────────────────────────────────────────────────────────────
document.addEventListener('DOMContentLoaded', async () => {
  await loadApiConfig();
  checkApiStatus();
  fetchSystemInfo();
  loadRunHistory();
  loadReports();
  loadExceptions();
  loadDriftRunSelectors();
  populateFindingSelect();

  // Poll API status every 15s
  setInterval(checkApiStatus, 15000);
});

// ── API Status Indicator ───────────────────────────────────────────────────────
async function checkApiStatus() {
  const info = await apiGet('/api/info');
  const dot = document.getElementById('apiDot');
  const txt = document.getElementById('apiStatusText');
  if (info) {
    dot.className = 'api-dot dot-green';
    txt.textContent = 'Online';
    // Update system info from live API
    document.getElementById('sysHostname').textContent = info.hostname || 'localhost';
    document.getElementById('sysTarget').textContent = info.os_target || '—';
    document.getElementById('sysVersion').textContent = 'v' + (info.framework_version || '2.0');
  } else {
    dot.className = 'api-dot dot-red';
    txt.textContent = 'API Offline';
  }
}

async function fetchSystemInfo() {
  const info = await apiGet('/api/info');
  if (!info) return;
  document.getElementById('sysHostname').textContent = info.hostname || 'localhost';
  document.getElementById('sysTarget').textContent = info.os_target || '—';
}

// ── Tab Routing ────────────────────────────────────────────────────────────────
function switchTab(tabName) {
  document.querySelectorAll('.tab-btn').forEach(btn => btn.classList.remove('active'));
  document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));

  const btn = document.getElementById(`tab-btn-${tabName}`);
  if (btn) btn.classList.add('active');
  const content = document.getElementById(`tab-${tabName}`);
  if (content) content.classList.add('active');

  // Refresh relevant tabs on switch
  if (tabName === 'reports') loadReports();
  if (tabName === 'exceptions') loadExceptions();
  if (tabName === 'drift') loadDriftRunSelectors();
}

// ── Run History ────────────────────────────────────────────────────────────────
async function loadRunHistory() {
  const runs = await apiGet('/api/runs');
  const tbody = document.getElementById('recentRunsBody');
  if (!runs || runs.length === 0) {
    tbody.innerHTML = '<tr><td colspan="4" style="color:var(--text-muted);text-align:center;">No runs yet. Execute a scan to get started.</td></tr>';
    return;
  }
  runHistory = runs;
  tbody.innerHTML = runs.slice(0, 10).map(r => `
    <tr>
      <td style="font-family:var(--font-mono);font-size:12px">${r.run_id}</td>
      <td><span class="badge badge-${r.mode === 'check' ? 'info' : r.mode === 'apply' ? 'danger' : 'secondary'}">${r.mode}</span></td>
      <td style="font-size:12px;color:var(--text-muted)">${r.timestamp || '—'}</td>
      <td>
        <button class="btn-sm btn-ghost" onclick="viewRunReport('${r.run_id}')">Report</button>
        <button class="btn-sm btn-secondary" onclick="setDriftFrom('${r.run_id}')">Compare</button>
      </td>
    </tr>
  `).join('');

  // Update KPI from latest run
  if (runs.length > 0) {
    const latestId = runs[0].run_id;
    document.getElementById('kpiLastRun').textContent = latestId.substring(0, 16);
    document.getElementById('kpiLastRunMode').textContent = `Mode: ${runs[0].mode}`;
  }
}

// ── Execute Runner ─────────────────────────────────────────────────────────────
async function executeRunner() {
  const mode = document.getElementById('runModeSelect').value;
  const severity = document.getElementById('runSeveritySelect').value;
  const finding = document.getElementById('runFindingSelect').value;
  const dryRun = document.getElementById('runDryRun').checked;
  const parallel = parseInt(document.getElementById('runParallelSelect').value, 10);

  setConsoleStatus('STARTING', 'badge-warning');
  appendConsole(`\n[${new Date().toISOString()}] Starting execution...\nMode: ${mode} | Dry-Run: ${dryRun} | Severity: ${severity || 'ALL'} | Parallel: ${parallel}\n`);

  const result = await apiPost('/api/run', {
    mode, dry_run: dryRun, severity, finding, parallel
  });

  if (!result || !result.job_id) {
    setConsoleStatus('API OFFLINE', 'badge-danger');
    appendConsole('\n⚠ API daemon not available. Start web_gui.sh to enable live execution.\nRunning in demo mode...\n');
    simulateDemoRun(mode, dryRun);
    return;
  }

  currentJobId = result.job_id;
  document.getElementById('currentJobId').textContent = result.job_id;
  setConsoleStatus('RUNNING', 'badge-success');
  showLiveJobBanner(result.job_id);
  startJobPolling(result.job_id);
}

function startJobPolling(jobId) {
  if (jobPollInterval) clearInterval(jobPollInterval);
  let lastLine = 0;

  jobPollInterval = setInterval(async () => {
    const data = await apiGet(`/api/jobs/${jobId}/log`);
    if (!data) return;

    const lines = (data.output || '').split('\\n');
    if (lines.length > lastLine) {
      const newLines = lines.slice(lastLine).join('\n');
      if (newLines.trim()) appendConsole(newLines);
      lastLine = lines.length;
    }

    if (data.status === 'completed') {
      setConsoleStatus('COMPLETED', 'badge-success');
      hideLiveJobBanner();
      clearInterval(jobPollInterval);
      loadRunHistory();
      loadReports();
    } else if (data.status === 'failed') {
      setConsoleStatus('FAILED', 'badge-danger');
      hideLiveJobBanner();
      clearInterval(jobPollInterval);
    }
  }, 1500);
}

function clearConsole() {
  document.getElementById('consoleOutput').textContent = 'Console cleared.\n';
}

function appendConsole(text) {
  const el = document.getElementById('consoleOutput');
  el.textContent += text + '\n';
  el.scrollTop = el.scrollHeight;
}

function setConsoleStatus(text, cls) {
  const badge = document.getElementById('runStatusBadge');
  badge.textContent = text;
  badge.className = `badge ${cls}`;
}

// ── Quick Run (Dashboard) ──────────────────────────────────────────────────────
function quickRun(type) {
  switchTab('console');
  const modeSelect = document.getElementById('runModeSelect');
  const dryRunCheck = document.getElementById('runDryRun');
  const sevSelect = document.getElementById('runSeveritySelect');

  switch (type) {
    case 'check':
      modeSelect.value = 'check';
      dryRunCheck.checked = false;
      if (activeSeverityFilter) sevSelect.value = activeSeverityFilter;
      break;
    case 'apply_dryrun':
      modeSelect.value = 'apply';
      dryRunCheck.checked = true;
      break;
    case 'apply':
      modeSelect.value = 'apply';
      dryRunCheck.checked = false;
      break;
    case 'review':
      appendConsole('\n[INTERACTIVE REVIEW] Launch from CLI: ./main.sh review\nThe interactive terminal review mode runs in a TTY and cannot be streamed here.\n');
      return;
  }
  executeRunner();
}

function setSeverityFilter(btn, sev) {
  document.querySelectorAll('.sev-btn').forEach(b => b.classList.remove('active'));
  btn.classList.add('active');
  activeSeverityFilter = sev;
}

// ── Live Job Banner ────────────────────────────────────────────────────────────
function showLiveJobBanner(jobId) {
  const banner = document.getElementById('liveJobBanner');
  document.getElementById('liveJobStatus').textContent = `Running job: ${jobId}`;
  banner.style.display = 'flex';
}

function hideLiveJobBanner() {
  document.getElementById('liveJobBanner').style.display = 'none';
}

// ── Reports ────────────────────────────────────────────────────────────────────
async function loadReports() {
  const reports = await apiGet('/api/reports');
  const body = document.getElementById('reportsListBody');

  if (!reports || reports.length === 0) {
    body.innerHTML = '<p style="color:var(--text-muted);text-align:center;padding:40px;">No JSON reports found. Run a scan to generate reports.</p>';
    return;
  }

  body.innerHTML = `
    <table class="data-table">
      <thead><tr><th>Report File</th><th>Size</th><th>Modified</th><th>Actions</th></tr></thead>
      <tbody>
        ${reports.map(r => `
          <tr>
            <td style="font-family:var(--font-mono);font-size:12px">${r.name}</td>
            <td>${(r.size / 1024).toFixed(1)} KB</td>
            <td style="font-size:12px;color:var(--text-muted)">${r.modified || '—'}</td>
            <td>
              <button class="btn-sm btn-primary" onclick="viewReport('${r.name}')">View</button>
              <a class="btn-sm btn-ghost" href="/reports/${r.name}" download>Download</a>
            </td>
          </tr>
        `).join('')}
      </tbody>
    </table>`;
}

async function viewReport(name) {
  const data = await apiGet(`/api/reports/${name}`);
  if (!data) { alert('Could not load report.'); return; }
  const win = window.open('', '_blank');
  win.document.write(`<pre style="background:#0f1117;color:#e2e8f0;padding:24px;font-family:monospace;font-size:13px">${JSON.stringify(data, null, 2)}</pre>`);
}

async function viewRunReport(runId) {
  const data = await apiGet(`/api/reports/${runId}_report.json`);
  if (!data) {
    appendConsole(`\nNo JSON report found for run ${runId}. Run 'main.sh report' to generate one.\n`);
    return;
  }
  const win = window.open('', '_blank');
  win.document.write(`<pre style="background:#0f1117;color:#e2e8f0;padding:24px;font-family:monospace;font-size:13px">${JSON.stringify(data, null, 2)}</pre>`);
}

function generatePoam() {
  const latest = runHistory[0];
  if (!latest) { alert('No runs found. Run a scan first.'); return; }
  appendConsole(`\n[POAM] Generating POA&M for run: ${latest.run_id}\nRun: ./main.sh report --poam --run-id ${latest.run_id}\n`);
  window.open(`/reports/${latest.run_id}_poam.html`, '_blank');
}

function generateCkl() {
  const latest = runHistory[0];
  if (!latest) { alert('No runs found. Run a scan first.'); return; }
  appendConsole(`\n[CKL] Generating STIG Viewer checklist for run: ${latest.run_id}\nRun: ./main.sh report --ckl --run-id ${latest.run_id}\n`);
  window.open(`/reports/${latest.run_id}_checklist.ckl`, '_blank');
}

function exportAnsible() {
  appendConsole('\n[ANSIBLE] Exporting Ansible playbook...\nRun: ./tools/ansible_export.sh rhel9\nOutput: ansible/site.yml, ansible/stig_remediation.yml\n');
}

// ── Drift Analysis ─────────────────────────────────────────────────────────────
async function loadDriftRunSelectors() {
  const runs = await apiGet('/api/runs');
  if (!runs) return;

  const fromSel = document.getElementById('driftFromSelect');
  const toSel = document.getElementById('driftToSelect');
  fromSel.innerHTML = '<option value="">— Select baseline run —</option>';
  toSel.innerHTML = '<option value="">— Latest run —</option>';

  runs.forEach((r, i) => {
    const opt = `<option value="${r.run_id}">${r.run_id} (${r.mode})</option>`;
    fromSel.innerHTML += opt;
    if (i > 0) toSel.innerHTML += opt;
  });
}

function setDriftFrom(runId) {
  switchTab('drift');
  loadDriftRunSelectors().then(() => {
    const fromSel = document.getElementById('driftFromSelect');
    fromSel.value = runId;
  });
}

async function runDriftAnalysis() {
  const fromId = document.getElementById('driftFromSelect').value;
  const toId = document.getElementById('driftToSelect').value;

  if (!fromId) { alert('Select a baseline run to compare from.'); return; }

  const queryStr = toId
    ? `?from=${encodeURIComponent(fromId)}&to=${encodeURIComponent(toId)}`
    : `?from=${encodeURIComponent(fromId)}&to=latest`;

  const data = await apiGet(`/api/drift${queryStr}`);
  if (!data) {
    alert('Drift API not available or runs not found. Ensure the API daemon is running.');
    return;
  }

  renderDriftResults(data);
}

function renderDriftResults(data) {
  const panel = document.getElementById('driftResultsPanel');
  panel.style.display = '';

  const summary = data.summary || {};
  document.getElementById('driftSummaryBadge').textContent =
    `↑${summary.improved || 0} improved  ↓${summary.regressed || 0} regressed  ★${summary.new || 0} new`;

  document.getElementById('driftKpiRow').innerHTML = `
    <div class="drift-kpi improved"><div class="dk-num">${summary.improved || 0}</div><div class="dk-lbl">Improved</div></div>
    <div class="drift-kpi regressed"><div class="dk-num">${summary.regressed || 0}</div><div class="dk-lbl">Regressed</div></div>
    <div class="drift-kpi unchanged"><div class="dk-num">${summary.unchanged || 0}</div><div class="dk-lbl">Unchanged</div></div>
    <div class="drift-kpi new-finding"><div class="dk-num">${summary.new || 0}</div><div class="dk-lbl">New</div></div>
  `;

  const regressions = data.regressions || [];
  document.getElementById('driftRegressions').innerHTML = regressions.length ? `
    <h4 style="color:var(--color-danger);margin:16px 0 8px">⬇ Regressions (${regressions.length})</h4>
    <table class="data-table">
      <thead><tr><th>Finding</th><th>Severity</th><th>Was</th><th>Now</th></tr></thead>
      <tbody>${regressions.map(r => `
        <tr>
          <td style="font-family:var(--font-mono)">${r.id}</td>
          <td><span class="badge badge-sev-${(r.severity||'').toLowerCase()}">${r.severity}</span></td>
          <td><code>${r.from}</code></td>
          <td><code style="color:var(--color-danger)">${r.to}</code></td>
        </tr>
      `).join('')}</tbody>
    </table>` : '<p style="color:var(--color-success);margin:16px 0">✅ No regressions detected!</p>';

  const improvements = data.improvements || [];
  document.getElementById('driftImprovements').innerHTML = improvements.length ? `
    <h4 style="color:var(--color-success);margin:16px 0 8px">⬆ Improvements (${improvements.length})</h4>
    <table class="data-table">
      <thead><tr><th>Finding</th><th>Severity</th><th>Was</th><th>Now</th></tr></thead>
      <tbody>${improvements.map(r => `
        <tr>
          <td style="font-family:var(--font-mono)">${r.id}</td>
          <td><span class="badge badge-sev-${(r.severity||'').toLowerCase()}">${r.severity}</span></td>
          <td><code>${r.from}</code></td>
          <td><code style="color:var(--color-success)">${r.to}</code></td>
        </tr>
      `).join('')}</tbody>
    </table>` : '';
}

// ── Exceptions ─────────────────────────────────────────────────────────────────
async function loadExceptions() {
  const exceptions = await apiGet('/api/exceptions');
  const tbody = document.getElementById('exceptionsTableBody');

  if (!exceptions || exceptions.length === 0) {
    tbody.innerHTML = '<tr><td colspan="6" style="color:var(--text-muted);text-align:center;">No exceptions registered.</td></tr>';
    return;
  }

  const today = new Date().toISOString().split('T')[0];
  tbody.innerHTML = exceptions.map(e => {
    const expired = e.expires !== 'never' && e.expires < today;
    return `
      <tr class="${expired ? 'row-expired' : ''}">
        <td style="font-family:var(--font-mono);font-weight:600">${e.id}</td>
        <td><span class="badge badge-secondary">${e.type}</span></td>
        <td style="${expired ? 'color:var(--color-danger)' : ''}">${e.expires}${expired ? ' ⚠EXPIRED' : ''}</td>
        <td>${e.authorized_by}</td>
        <td style="font-size:12px;color:var(--text-muted)">${e.reason}</td>
        <td><button class="btn-sm btn-ghost" onclick="removeException('${e.id}')">Remove</button></td>
      </tr>`;
  }).join('');
}

function openAddExceptionModal() {
  document.getElementById('addExceptionPanel').style.display = '';
}

function closeAddExceptionPanel() {
  document.getElementById('addExceptionPanel').style.display = 'none';
}

async function submitException() {
  const finding_id = document.getElementById('excFindingId').value.trim();
  const type = document.getElementById('excType').value;
  const reason = document.getElementById('excReason').value.trim();
  const expiry = document.getElementById('excExpiry').value || 'never';
  const auth = document.getElementById('excAuth').value.trim() || 'ISSO';

  if (!finding_id || !reason) { alert('Finding ID and Reason are required.'); return; }

  const result = await apiPost('/api/exceptions', { finding_id, type, reason, expires: expiry, authorized_by: auth });
  if (result && result.status === 'ok') {
    alert(`Exception saved for ${finding_id}`);
    closeAddExceptionPanel();
    loadExceptions();
    document.getElementById('excFindingId').value = '';
    document.getElementById('excReason').value = '';
  } else {
    alert('API not available — run: ./main.sh exceptions to manage waivers via CLI');
  }
}

function removeException(id) {
  alert(`To remove exception for ${id}, edit exceptions.conf directly or run:\n./main.sh exceptions`);
}

// ── Findings Matrix ────────────────────────────────────────────────────────────
function populateFindingSelect() {
  const sel = document.getElementById('runFindingSelect');
  if (!sel) return;
  // Keep default + load from static list until live API has findings endpoint
  sel.innerHTML = '<option value="">— All Benchmark Findings —</option>';
  const demos = ['V_SSH_001','V_SYSCTL_001','V_BANNER_001','V_FILEPERM_001',
                 'V_SVC_001','V_PWQUALITY_001','V_FAILLOCK_001','V_CRYPTO_001'];
  demos.forEach(f => {
    const o = document.createElement('option');
    o.value = f;
    o.textContent = f.replace(/_/g, '-');
    sel.appendChild(o);
  });
}

function filterFindings() {
  const search = (document.getElementById('findingSearch').value || '').toLowerCase();
  const sev = (document.getElementById('severityFilter').value || '').toUpperCase();
  const status = (document.getElementById('statusFilter').value || '').toLowerCase();
  const rows = document.querySelectorAll('#findingsTableBody tr');
  rows.forEach(row => {
    const text = row.textContent.toLowerCase();
    const rowSev = (row.dataset.severity || '').toUpperCase();
    const rowStatus = (row.dataset.status || '').toLowerCase();
    const matchSearch = !search || text.includes(search);
    const matchSev = !sev || rowSev === sev;
    const matchStatus = !status || rowStatus === status;
    row.style.display = matchSearch && matchSev && matchStatus ? '' : 'none';
  });
}

function renderFindingsTable(findings) {
  findingsList = findings;
  const tbody = document.getElementById('findingsTableBody');
  tbody.innerHTML = findings.map(f => {
    const trendIcon = { IMPROVING: '📈', DEGRADING: '📉', STABLE: '→', INSUFFICIENT_DATA: '—' }[f.trend || 'INSUFFICIENT_DATA'];
    return `
      <tr data-severity="${f.severity}" data-status="${f.status}">
        <td style="font-family:var(--font-mono);font-weight:600">${f.id || f.func_id}</td>
        <td><span class="badge badge-sev-${(f.severity||'').toLowerCase()}">${f.severity}</span></td>
        <td><span class="badge badge-status-${f.status}">${f.status}</span></td>
        <td title="${f.details || ''}">${f.title}</td>
        <td>${f.manual === 'yes' ? '⚠' : '✓'}</td>
        <td>${f.rollback === 'yes' ? '✓' : '—'}</td>
        <td style="font-size:16px" title="${f.trend || 'no data'}">${trendIcon}</td>
        <td>
          <button class="btn-sm btn-primary" onclick="runSingleFinding('${f.id || f.func_id}','check')">Check</button>
          <button class="btn-sm btn-warning" onclick="runSingleFinding('${f.id || f.func_id}','apply_dryrun')">Dry-Run</button>
          <button class="btn-sm btn-ghost" onclick="addExceptionFor('${f.id || f.func_id}')">Waive</button>
        </td>
      </tr>`;
  }).join('');
}

function runSingleFinding(findingId, type) {
  switchTab('console');
  document.getElementById('runFindingSelect').value = findingId;
  if (type === 'check') {
    document.getElementById('runModeSelect').value = 'check';
    document.getElementById('runDryRun').checked = false;
  } else {
    document.getElementById('runModeSelect').value = 'apply';
    document.getElementById('runDryRun').checked = true;
  }
  executeRunner();
}

function addExceptionFor(findingId) {
  switchTab('exceptions');
  openAddExceptionModal();
  document.getElementById('excFindingId').value = findingId;
}

// ── Remote Host Management ─────────────────────────────────────────────────────
function remoteRun(target, type) {
  switchTab('console');
  appendConsole(`\n[REMOTE] Target: ${target} | Mode: ${type}\nLaunching remote scan via API...\n`);
  const dryRun = type === 'apply_dryrun';
  const mode = type === 'apply_dryrun' ? 'apply' : type;
  apiPost('/api/run', { mode, dry_run: dryRun, remote: target }).then(result => {
    if (result && result.job_id) {
      currentJobId = result.job_id;
      startJobPolling(result.job_id);
    } else {
      appendConsole(`\nRun remotely via CLI: ./main.sh ${mode} --remote ${target}${dryRun ? ' --dry-run' : ''}\n`);
    }
  });
}

function fleetScan(type) {
  appendConsole(`\n[FLEET] Starting fleet ${type} scan...\nRun via CLI: ./main.sh ${type.replace('_dryrun','')} --fleet hosts.txt\n`);
}

function addRemoteHost() {
  const alias = document.getElementById('newHostAlias').value.trim();
  const target = document.getElementById('newHostTarget').value.trim();
  if (!alias || !target) { alert('Alias and SSH target are required.'); return; }
  alert(`Host "${alias}" (${target}) added!\n\nTo persist hosts, add to a hosts.txt file for fleet scanning:\n./main.sh check --fleet hosts.txt`);
}

// ── Auth Modal ─────────────────────────────────────────────────────────────────
function openAuthModal() {
  document.getElementById('modalAuthHost').value = authCredentials.host;
  document.getElementById('modalAuthUser').value = authCredentials.user;
  document.getElementById('modalAuthPass').value = '';
  document.getElementById('modalAuthMethod').value = authCredentials.method;
  document.getElementById('authModal').classList.add('active');
}

function closeAuthModal() {
  document.getElementById('authModal').classList.remove('active');
  // Zero out password field on close
  document.getElementById('modalAuthPass').value = '';
}

function saveAuthCredentials() {
  authCredentials.host = document.getElementById('modalAuthHost').value;
  authCredentials.user = document.getElementById('modalAuthUser').value;
  authCredentials.method = document.getElementById('modalAuthMethod').value;
  // Password intentionally not stored in state
  document.getElementById('sysAuthUser').textContent = authCredentials.user;
  closeAuthModal();
}

function togglePasswordVisibility(fieldId) {
  const field = document.getElementById(fieldId);
  field.type = field.type === 'password' ? 'text' : 'password';
}

// ── Rollback & Transactions ────────────────────────────────────────────────────
function renderTransactionsTable() {
  const tbody = document.getElementById('transactionsTableBody');
  if (!runHistory || runHistory.length === 0) return;
  tbody.innerHTML = runHistory.slice(0, 5).map(r => `
    <tr>
      <td style="font-family:var(--font-mono);font-size:12px">${r.run_id}</td>
      <td style="font-size:12px">${r.timestamp || '—'}</td>
      <td>${document.getElementById('sysHostname').textContent}</td>
      <td style="color:var(--text-muted)">—</td>
      <td>—</td>
      <td>
        <button class="btn-sm btn-danger" onclick="doRollback('${r.run_id}')">Rollback</button>
      </td>
    </tr>
  `).join('');
}

function doRollback(runId) {
  if (!confirm(`Roll back run ${runId}? This will restore pre-change file backups.`)) return;
  switchTab('console');
  appendConsole(`\n[ROLLBACK] Initiating rollback for run: ${runId}\nRun: ./main.sh rollback --run-id ${runId}\n`);
  apiPost('/api/run', { mode: 'rollback', run_id: runId, dry_run: false }).then(result => {
    if (result && result.job_id) startJobPolling(result.job_id);
    else appendConsole('Rollback triggered via CLI. Check main.sh rollback output.\n');
  });
}

// ── Automation ─────────────────────────────────────────────────────────────────
function triggerAutomationPipeline() {
  switchTab('console');
  appendConsole('\n[AUTO SYNC] Triggering full automation pipeline...\nRun: ./tools/auto_sync.sh\n');
  apiPost('/api/run', { mode: 'check', dry_run: true }).then(r => {
    if (r && r.job_id) startJobPolling(r.job_id);
  });
}

function installAutomationTimers() {
  appendConsole('\n[TIMERS] Install systemd timers:\nsudo ./tools/setup_automation.sh\n');
}

// ── Demo Mode (when API is offline) ───────────────────────────────────────────
function simulateDemoRun(mode, dryRun) {
  setConsoleStatus('RUNNING (DEMO)', 'badge-warning');
  const lines = [
    `[${new Date().toISOString()}] stig-linux v2.0 starting...`,
    `Mode: ${mode} | Dry-Run: ${dryRun}`,
    'OS Detection: RHEL 9.3 (rhel9)',
    'Loading manifest: rhel9_stig_v1r4.conf (8 findings)',
    'Exceptions: 0 active waivers',
    '---',
    '[V-SSH-001] Disable Remote SSH Root Login (HIGH)',
    '  -> Result: compliant - PermitRootLogin is set to no.',
    '[V-SYSCTL-001] IPv4 Packet Forwarding (MEDIUM)',
    '  -> Result: compliant - net.ipv4.ip_forward = 0',
    '[V-BANNER-001] System Warning Banner (MEDIUM)',
    '  -> Result: compliant - /etc/issue configured',
    '[V-PWQUALITY-001] Password Complexity (HIGH)',
    '  -> Result: open - minlen is 8 (Expected: 14)',
    '[V-FAILLOCK-001] Account Lockout (HIGH)',
    '  -> Result: open - deny threshold not enforced',
    '---',
    'Compliance: 6/8 (75%) | Open: 2 | Accepted Risk: 0',
    `Reports generated in reports/`,
    `Run ID: ${new Date().toISOString().replace(/[-:T]/g,'_').substring(0,16)}`
  ];

  let i = 0;
  const interval = setInterval(() => {
    if (i >= lines.length) {
      setConsoleStatus('COMPLETED (DEMO)', 'badge-success');
      clearInterval(interval);
      return;
    }
    appendConsole(lines[i++]);
  }, 200);
}
