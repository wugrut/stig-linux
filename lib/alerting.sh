#!/usr/bin/env bash
# ==============================================================================
# stig-linux :: lib/alerting.sh
# Multi-channel alerting subsystem — dispatches notifications on key events
# to webhooks (Slack/Teams/generic), email (sendmail/mail), and custom scripts.
#
# Configuration via environment variables:
#   STIG_ALERT_WEBHOOK    — HTTP(S) webhook URL for JSON POST notifications
#   STIG_ALERT_EMAIL      — Email address for alerts (requires sendmail or mail)
#   STIG_ALERT_SCRIPT     — Path to custom script called with event args
#   STIG_ALERT_THRESHOLD  — Compliance % below which a compliance_drop alert fires
#   STIG_ALERT_ON_SUCCESS — Set to "true" to also alert on clean/passing runs
# ==============================================================================

STIG_ALERT_WEBHOOK="${STIG_ALERT_WEBHOOK:-}"
STIG_ALERT_EMAIL="${STIG_ALERT_EMAIL:-}"
STIG_ALERT_SCRIPT="${STIG_ALERT_SCRIPT:-}"
STIG_ALERT_THRESHOLD="${STIG_ALERT_THRESHOLD:-75}"
STIG_ALERT_ON_SUCCESS="${STIG_ALERT_ON_SUCCESS:-false}"

# Alert event types
readonly ALERT_SCAN_COMPLETE="scan_complete"
readonly ALERT_NEW_CAT1="new_cat1_finding"
readonly ALERT_COMPLIANCE_DROP="compliance_drop"
readonly ALERT_REMEDIATION_FAILED="remediation_failed"
readonly ALERT_SYNC_COMPLETE="stig_sync_complete"

# Core alert dispatcher
# Usage: send_alert <event_type> <title> <message> [<severity>] [<json_extras>]
send_alert() {
    local event_type="$1"
    local title="$2"
    local message="$3"
    local severity="${4:-INFO}"
    local json_extras="${5:-}"

    local ts
    ts="$(get_iso_timestamp)"
    local hostname="${DETECTED_HOSTNAME:-$(hostname -s 2>/dev/null || echo localhost)}"

    log_debug "alerting" "Dispatching alert: event=${event_type} severity=${severity}"

    # Build the common JSON payload
    local payload
    payload="$(printf '{"event":"%s","title":"%s","message":"%s","severity":"%s","host":"%s","timestamp":"%s","framework_version":"%s"%s}' \
        "$(json_escape "${event_type}")" \
        "$(json_escape "${title}")" \
        "$(json_escape "${message}")" \
        "$(json_escape "${severity}")" \
        "$(json_escape "${hostname}")" \
        "${ts}" \
        "${STIG_FRAMEWORK_VERSION:-unknown}" \
        "${json_extras:+,${json_extras}}")"

    local dispatched=false

    # 1. Webhook dispatch (Slack/Teams/generic)
    if [[ -n "${STIG_ALERT_WEBHOOK}" ]]; then
        _alert_send_webhook "${payload}" "${title}" "${message}" "${severity}" && dispatched=true
    fi

    # 2. Email dispatch
    if [[ -n "${STIG_ALERT_EMAIL}" ]]; then
        _alert_send_email "${title}" "${message}" "${severity}" "${ts}" && dispatched=true
    fi

    # 3. Custom script dispatch
    if [[ -n "${STIG_ALERT_SCRIPT}" && -x "${STIG_ALERT_SCRIPT}" ]]; then
        "${STIG_ALERT_SCRIPT}" "${event_type}" "${title}" "${message}" "${severity}" "${ts}" && dispatched=true
    fi

    if [[ "${dispatched}" != "true" ]]; then
        log_debug "alerting" "No alert channels configured (set STIG_ALERT_WEBHOOK, STIG_ALERT_EMAIL, or STIG_ALERT_SCRIPT)"
    fi
}

# Sends a webhook POST — auto-detects Slack vs Teams vs generic based on URL
_alert_send_webhook() {
    local payload="$1"
    local title="$2"
    local message="$3"
    local severity="$4"

    if ! command -v curl > /dev/null 2>&1; then
        log_warn "alerting" "curl not available — webhook alert skipped."
        return 1
    fi

    local webhook_payload="${payload}"

    # Slack-compatible formatting (if URL contains slack.com or hooks.slack)
    if [[ "${STIG_ALERT_WEBHOOK}" =~ hooks\.slack\.com|slack\.com ]]; then
        local color="#0070f3"
        case "${severity}" in
            CRITICAL|HIGH) color="#ef4444" ;;
            WARNING)       color="#f59e0b" ;;
            SUCCESS)       color="#10b981" ;;
        esac
        webhook_payload="$(printf '{"attachments":[{"color":"%s","title":"%s","text":"%s","footer":"stig-linux | %s"}]}' \
            "${color}" \
            "$(json_escape "${title}")" \
            "$(json_escape "${message}")" \
            "$(json_escape "${DETECTED_HOSTNAME:-localhost}")")"
    fi

    # Microsoft Teams adaptive card (if URL contains webhook.office.com)
    if [[ "${STIG_ALERT_WEBHOOK}" =~ webhook\.office\.com ]]; then
        webhook_payload="$(printf '{"@type":"MessageCard","@context":"http://schema.org/extensions","themeColor":"0078D7","summary":"%s","sections":[{"activityTitle":"%s","activityText":"%s"}]}' \
            "$(json_escape "${title}")" \
            "$(json_escape "${title}")" \
            "$(json_escape "${message}")")"
    fi

    curl -sS -X POST \
        -H "Content-Type: application/json" \
        --max-time 10 \
        --retry 2 \
        -d "${webhook_payload}" \
        "${STIG_ALERT_WEBHOOK}" > /dev/null 2>&1 || {
        log_warn "alerting" "Webhook delivery failed to: ${STIG_ALERT_WEBHOOK}"
        return 1
    }

    log_debug "alerting" "Webhook alert delivered: ${STIG_ALERT_WEBHOOK}"
    return 0
}

# Sends email via sendmail or mail
_alert_send_email() {
    local subject="$1"
    local body="$2"
    local severity="$3"
    local ts="$4"

    local full_subject="[stig-linux] [${severity}] ${subject}"
    local full_body="$(printf 'STIG Linux Alert\n\nEvent: %s\nSeverity: %s\nHost: %s\nTimestamp: %s\n\n%s\n\n---\nstig-linux automated assessment framework' \
        "${subject}" "${severity}" "${DETECTED_HOSTNAME:-localhost}" "${ts}" "${body}")"

    if command -v sendmail > /dev/null 2>&1; then
        printf 'To: %s\nSubject: %s\n\n%s\n' \
            "${STIG_ALERT_EMAIL}" "${full_subject}" "${full_body}" \
            | sendmail -t 2>/dev/null || {
            log_warn "alerting" "sendmail delivery failed."
            return 1
        }
    elif command -v mail > /dev/null 2>&1; then
        echo "${full_body}" | mail -s "${full_subject}" "${STIG_ALERT_EMAIL}" 2>/dev/null || {
            log_warn "alerting" "mail delivery failed."
            return 1
        }
    else
        log_warn "alerting" "No email MTA found (sendmail/mail). Email alert skipped."
        return 1
    fi

    log_debug "alerting" "Email alert sent to: ${STIG_ALERT_EMAIL}"
    return 0
}

# Convenience: fire scan_complete alert with compliance statistics
# Usage: alert_scan_complete <run_id> <mode> <total> <compliant> <open> <failed>
alert_scan_complete() {
    local run_id="$1"
    local mode="$2"
    local total="${3:-0}"
    local compliant="${4:-0}"
    local open="${5:-0}"
    local failed="${6:-0}"

    local pct=0
    [[ ${total} -gt 0 ]] && pct=$(( (compliant * 100) / total ))

    local severity="SUCCESS"
    local title="STIG Scan Complete — ${pct}% Compliant"
    local msg="Run ${run_id}: ${mode} on ${DETECTED_HOSTNAME:-localhost}. ${compliant}/${total} compliant, ${open} open, ${failed} failed."

    # Check compliance threshold
    if [[ ${pct} -lt ${STIG_ALERT_THRESHOLD} ]]; then
        severity="WARNING"
        title="⚠ STIG Compliance Below Threshold — ${pct}% (Threshold: ${STIG_ALERT_THRESHOLD}%)"
        send_alert "${ALERT_COMPLIANCE_DROP}" "${title}" "${msg}" "WARNING" \
            "\"compliance_pct\":${pct},\"threshold\":${STIG_ALERT_THRESHOLD}"
    fi

    if [[ ${failed} -gt 0 ]]; then
        severity="HIGH"
        send_alert "${ALERT_REMEDIATION_FAILED}" "Remediation Failures Detected" \
            "${failed} finding(s) failed to remediate on ${DETECTED_HOSTNAME:-localhost}." "HIGH" \
            "\"failed_count\":${failed}"
    fi

    if [[ "${STIG_ALERT_ON_SUCCESS}" == "true" || "${severity}" != "SUCCESS" ]]; then
        send_alert "${ALERT_SCAN_COMPLETE}" "${title}" "${msg}" "${severity}" \
            "\"total\":${total},\"compliant\":${compliant},\"open\":${open},\"failed\":${failed},\"pct\":${pct}"
    fi
}

# Fires an alert for any new CAT I (HIGH severity) open findings
# Usage: alert_new_cat1_findings <finding_ids_array_name>
alert_new_cat1_findings() {
    local -n _cat1_ids="$1"

    if [[ ${#_cat1_ids[@]} -eq 0 ]]; then
        return 0
    fi

    local ids_str="${_cat1_ids[*]}"
    send_alert "${ALERT_NEW_CAT1}" \
        "🔴 New CAT I Findings Detected on ${DETECTED_HOSTNAME:-localhost}" \
        "The following HIGH severity findings are open: ${ids_str}" \
        "CRITICAL" \
        "\"cat1_findings\":\"${ids_str}\",\"count\":${#_cat1_ids[@]}"
}
