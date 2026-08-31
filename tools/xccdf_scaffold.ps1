# ==============================================================================
# stig-linux :: tools/xccdf_scaffold.ps1
# PowerShell companion for ingesting DISA STIG XCCDF XML on Windows workstations.
# ==============================================================================

param (
    [Parameter(Mandatory=$true)]
    [string]$XmlPath,
    
    [string]$OutputDir = "$PSScriptRoot\..\findings\scaffolded",
    [string]$ManifestOut = "$PSScriptRoot\..\manifests\scaffolded.conf",
    [string]$TargetOs = "common",
    [int]$Limit = 0
)

if (-not (Test-Path $XmlPath)) {
    Write-Error "File not found: $XmlPath"
    exit 1
}

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
New-Item -ItemType Directory -Force -Path (Split-Path $ManifestOut) | Out-Null

Write-Host "[xccdf] Parsing DISA STIG XML: $XmlPath" -ForegroundColor Cyan
[xml]$xmlDoc = Get-Content $XmlPath -Raw

$benchmarkId = $xmlDoc.Benchmark.id
$benchmarkTitle = $xmlDoc.Benchmark.title

Write-Host "[xccdf] Benchmark: $benchmarkId ($benchmarkTitle)" -ForegroundColor Green

$groups = $xmlDoc.Benchmark.Group
Write-Host "[xccdf] Found $($groups.Count) STIG rules in benchmark." -ForegroundColor Yellow

$manifestLines = @(
    "# STIG Benchmark Manifest (Imported from DISA XCCDF)"
    "BENCHMARK_ID=$benchmarkId"
    "BENCHMARK_TITLE=$benchmarkTitle"
    "BENCHMARK_VERSION=V1"
    "BENCHMARK_RELEASE=R1"
    "TARGET_OS=$TargetOs"
    ""
    "[FINDINGS]"
)

$count = 0
foreach ($g in $groups) {
    if ($Limit -gt 0 -and $count -ge $Limit) { break }

    $groupId = $g.id
    $rule = $g.Rule
    $severity = ($rule.severity).ToUpper()
    $title = $rule.title -replace '"', '\"'
    $desc = ($rule.description -replace '<[^>]+>', '') -replace '"', '\"'
    $fix = ($rule.fixtext.'#text' -replace '<[^>]+>', '') -replace '"', '\"'
    $check = ($rule.'check'.'check-content' -replace '<[^>]+>', '') -replace '"', '\"'

    $funcName = $groupId -replace '-', '_'
    $scriptOut = Join-Path $OutputDir "$funcName.sh"

    $scriptContent = @"
#!/usr/bin/env bash
# ==============================================================================
# Finding Module: $funcName (Imported from DISA STIG XCCDF)
# Title: $title
# Severity: $severity
# Target OS: $TargetOs
# ==============================================================================

${funcName}_meta() {
    cat <<META_EOF
ID=$groupId
TITLE=$title
SEVERITY=$severity
SUPPORTED_OS=$TargetOs
ROLLBACK_SUPPORT=partial
REBOOT_REQUIRED=no
SERVICE_RESTART=no
MANUAL_REVIEW=yes
AFFECTED_FILES=manual_review
AFFECTED_SERVICES=none
DESCRIPTION=$desc
META_EOF
}

${funcName}_applicable() {
    return 0
}

${funcName}_manual_note() {
    cat <<MANUAL_EOF
DISA STIG CHECK PROCEDURE:
$check

DISA STIG REMEDIATION FIX TEXT:
$fix
MANUAL_EOF
}

${funcName}_check() {
    echo "`${STATUS_MANUAL}: Review check procedure in manual note."
    return 0
}

${funcName}_apply() {
    local run_id="`${1:-}"
    local is_dry_run="`${2:-false}"

    if [[ "`$is_dry_run" == "true" ]]; then
        echo "`${STATUS_PLANNED}: [Dry-Run] Manual remediation required for $groupId."
        return 0
    fi

    echo "`${STATUS_MANUAL}: Manual remediation required. Consult manual note for fix instructions."
    return 0
}

${funcName}_verify() {
    ${funcName}_check
}
"@

    Set-Content -Path $scriptOut -Value $scriptContent -Encoding UTF8
    $manifestLines += $funcName
    $count++
}

Set-Content -Path $ManifestOut -Value $manifestLines -Encoding UTF8
Write-Host "[xccdf] Successfully generated $count finding scripts in $OutputDir" -ForegroundColor Green
Write-Host "[xccdf] Generated manifest at $ManifestOut" -ForegroundColor Green
