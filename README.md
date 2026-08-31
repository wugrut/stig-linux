# Linux STIG Remediation Management Framework (`stig-linux`)

A modular, defensible, and zero-dependency Bash automation framework designed for local assessment, remediation, verification, and reverse-order rollback of DISA Security Technical Implementation Guide (STIG) baselines across enterprise Linux distributions.

---

## 1. Project Overview & Key Features

`stig-linux` is engineered for Linux system administrators, security engineers, and ISSOs who require reliable, auditable, and easily customizable STIG compliance automation without the operational complexity, bloat, or attack surface of heavy external dependencies (such as Python virtual environments, Node.js, or external agent daemons).

### Key Architectural Capabilities
- **Zero External Dependencies**: Implemented in pure, defensive Bash (`set -euo pipefail`) using POSIX standard userland tools (`awk`, `sed`, `grep`, `stat`, `sha256sum`, `diff`, `systemctl`, `openssl`). Does **not** require Python or `jq`.
- **Targeted Distribution Abstraction**: Shared core logic is cleanly separated from distribution-specific implementations (e.g. RHEL 8 vs. RHEL 9/10 crypto policies and `authselect`; Ubuntu 20.04 vs. 22.04 OpenSSH drop-in directories).
- **Deterministic Transaction Journaling & LIFO Rollback**: Every mutating operation (file replacement, sysctl parameter tuning, systemd unit state change, file permissions) is pre-snapshotted and recorded in a timestamped transaction journal (`.tx`), enabling complete or partial rollback in reverse execution order.
- **Encrypted Snapshot Vault**: Sensitive pre-remediation backup files (such as `/etc/shadow`, `/etc/gshadow`, PAM stacks) can be automatically encrypted using AES-256-CBC with PBKDF2 salt via OpenSSL (`--encrypt-backups`).
- **Live Unified Diff Preview**: Preview proposed configuration changes line-by-line in real time (`--diff`) during `--dry-run` or execution.
- **DISA STIG XCCDF Ingestion & Scaffolding**: Built-in streaming XML parser (`tools/xccdf_scaffold.sh`) transforms official DISA STIG XCCDF benchmarks into functional finding modules without third-party XML packages.
- **Multi-Host Aggregation & Interactive HTML Dashboard**: Consolidates host inventory profiles and execution runs into an interactive, self-contained visual HTML dashboard (`reports/enterprise_dashboard.html`).
- **Finding Linter & Automated Self-Test Suite**: Includes automated API linting (`tools/lint_findings.sh`) and end-to-end verification tests (`tools/test_suite.sh`).

---

## 2. Supported Platforms & Benchmarks

| Distribution Target | Target ID | Supported Versions / Derivatives | Default Benchmark Manifest |
|:---|:---:|:---|:---|
| **Red Hat Enterprise Linux 8** | `rhel8` | RHEL 8.x, Rocky 8, AlmaLinux 8, CentOS Stream 8 | `manifests/rhel8_stig_v1r13.conf` |
| **Red Hat Enterprise Linux 9** | `rhel9` | RHEL 9.x, Rocky 9, AlmaLinux 9, CentOS Stream 9 | `manifests/rhel9_stig_v1r4.conf` |
| **Red Hat Enterprise Linux 10** | `rhel10` | RHEL 10.x (Forward Baseline Draft) | `manifests/rhel10_stig_v1r1.conf` |
| **Ubuntu LTS 20.04** | `ubuntu20` | Canonical Ubuntu 20.04 LTS (Focal Fossa) | `manifests/ubuntu20_stig_v1r1.conf` |
| **Ubuntu LTS 22.04** | `ubuntu22` | Canonical Ubuntu 22.04 LTS (Jammy Jellyfish) | `manifests/ubuntu22_stig_v1r1.conf` |

---

## 3. Directory Layout

```
stig-linux/
├── VERSION                       # Semantic framework version
├── main.sh                       # CLI interface and dispatcher entrypoint
├── README.md                     # Comprehensive engineering documentation
├── lib/
│   ├── common.sh                 # Core utilities, defensive header, string/status helpers
│   ├── logging.sh                # Multi-level structured logger (DEBUG, INFO, WARN, AUDIT, ERROR)
│   ├── os_detect.sh              # /etc/os-release parser and canonical target resolver
│   ├── vault.sh                  # AES-256 backup encryption and decryption subsystem
│   ├── backup.sh                 # Pre-mutation file snapshotting with SHA256 hashes
│   ├── transaction.sh            # Transaction journal manager (.tx)
│   ├── rollback.sh               # LIFO reverse rollback engine
│   ├── manifest.sh               # STIG benchmark manifest parser and module resolver
│   ├── runner.sh                 # Lifecycle execution engine (check, apply, verify, diff)
│   ├── reporting.sh              # Host tracker and CSV / Markdown / JSON report generators
│   ├── platform_rhel_common.sh   # Shared RHEL/CentOS/Rocky service & sysctl helpers
│   ├── platform_rhel8.sh         # RHEL 8 platform hooks (authselect, sshd)
│   ├── platform_rhel9.sh         # RHEL 9 platform hooks (sshd.conf.d, crypto-policies)
│   ├── platform_rhel10.sh        # RHEL 10 forward-compatible definitions
│   ├── platform_ubuntu_common.sh # Shared Ubuntu/Debian service & sysctl helpers
│   ├── platform_ubuntu20.sh      # Ubuntu 20.04 platform hooks
│   └── platform_ubuntu22.sh      # Ubuntu 22.04 platform hooks (sshd.conf.d)
├── manifests/
│   ├── rhel8_stig_v1r13.conf     # RHEL 8 STIG manifest
│   ├── rhel9_stig_v1r4.conf      # RHEL 9 STIG manifest
│   ├── rhel10_stig_v1r1.conf     # RHEL 10 draft baseline manifest
│   ├── ubuntu20_stig_v1r1.conf   # Ubuntu 20.04 STIG manifest
│   └── ubuntu22_stig_v1r1.conf   # Ubuntu 22.04 STIG manifest
├── findings/
│   ├── common/                   # Cross-platform finding modules
│   │   ├── V_SSH_001.sh          # SSH Disable PermitRootLogin
│   │   ├── V_SYSCTL_001.sh       # Disable IPv4 Forwarding (net.ipv4.ip_forward=0)
│   │   ├── V_BANNER_001.sh       # Warning Banner in /etc/issue and /etc/issue.net
│   │   ├── V_FILEPERM_001.sh     # Permissions on /etc/passwd, /etc/shadow, /etc/group
│   │   ├── V_SVC_001.sh          # Insecure Service Disabling (autofs)
│   │   ├── V_PWQUALITY_001.sh    # Password Complexity Standards (pwquality.conf)
│   │   └── V_FAILLOCK_001.sh     # Account Lockout Thresholds (faillock.conf)
│   ├── rhel/
│   │   ├── V_CRYPTO_001.sh       # RHEL System Crypto Policy Verification
│   │   └── V_PAM_AUTHSELECT_001.sh # RHEL PAM Authselect Profile Enforcement
│   └── ubuntu/
│       └── V_UFW_001.sh          # Ubuntu UFW Firewall Active Verification
├── tools/
│   ├── xccdf_scaffold.sh         # Ingests DISA STIG XCCDF XML benchmarks
│   ├── new_finding.sh            # CLI & interactive boilerplate generator
│   ├── lint_findings.sh          # Finding API and syntax validator
│   ├── aggregate_reports.sh      # Multi-host aggregator & HTML visual dashboard generator
│   └── test_suite.sh             # Automated end-to-end regression test suite
├── state/
│   ├── hosts/                    # Per-host registration and profile state
│   ├── runs/                     # Per-run execution metadata, logs, and TSV raw records
│   ├── transactions/             # Reversible transaction journals (.tx)
│   └── backups/                  # Pre-change file snapshots (plaintext or .enc)
└── reports/                      # Generated Markdown, CSV, JSON, and HTML dashboard reports
```

---

## 4. CLI Usage & Execution Modes

```
Usage: ./main.sh <MODE> [OPTIONS]

MODES:
  check           Evaluate compliance status of STIG findings (read-only)
  apply           Remediate non-compliant findings (requires root or --dry-run)
  verify          Verify current state against compliance rules
  rollback        Reverse changes applied in a previous run (requires root or --dry-run)
  report          Generate assessment reports from state records
  list-findings   List findings included in the target benchmark manifest

OPTIONS:
  -m, --manifest <file>       Path to custom STIG benchmark manifest file
  -f, --finding <id>          Target a specific finding ID (e.g. V_SSH_001)
  -d, --dry-run               Simulate execution without modifying files or system state
  --diff                      Show unified line-by-line diff of proposed file modifications
  --encrypt-backups           Encrypt pre-change backups with AES-256-CBC via OpenSSL
  --vault-password <pass>     Passphrase for encrypting or decrypting backup snapshots
  -r, --run-id <id>           Specify Run ID (for rollback or report modes)
  -q, --quiet                 Suppress non-essential console output
  -v, --verbose               Enable detailed debug logging
  -h, --help                  Show help message and exit
  -V, --version               Show framework version and exit
```

### Examples

#### 1. Audit System (Read-Only)
```bash
sudo ./main.sh check
```

#### 2. Dry-Run Remediation with Unified Diff
```bash
./main.sh apply --dry-run --diff
```

#### 3. Remediate with AES-256 Encrypted Backups
```bash
sudo ./main.sh apply --encrypt-backups --vault-password "EnterpriseVaultPass"
```

#### 4. Rollback Changes from Previous Run
```bash
sudo ./main.sh rollback --vault-password "EnterpriseVaultPass"
```

---

## 5. Developer & Administrator Tooling

### 1. Ingesting Official DISA STIG XCCDF XML Benchmarks
Convert raw DISA STIG XCCDF XML files directly into modular finding scripts:
```bash
./tools/xccdf_scaffold.sh /path/to/U_CAN_Ubuntu_20-04_LTS_STIG_V1R2_Manual-xccdf.xml \
    --target-os ubuntu20 --output-dir findings/ubuntu --manifest manifests/ubuntu20_custom.conf
```

### 2. Scaffolding a New Finding Module
Create a standardized finding template:
```bash
./tools/new_finding.sh --id V-NTP-001 --title "Configure NTP Chrony Daemon" --severity HIGH --os common
```

### 3. Finding Linter & Syntax Validation
Verify all finding scripts for API compliance and valid metadata:
```bash
./tools/lint_findings.sh
```

### 4. Multi-Host Aggregation & HTML Dashboard
Consolidate fleet findings across hosts into a responsive HTML report and CSV rollup:
```bash
./tools/aggregate_reports.sh
# Open reports/enterprise_dashboard.html in any browser
```

### 5. Automated Regression Test Suite
Run the comprehensive self-test suite:
```bash
./tools/test_suite.sh
```

---

## 6. Security, Safety Guardrails & Operational Notes

1. **SSH Lockout Protection**: `V_SSH_001` performs syntax validation (`sshd -t`) before issuing daemon reloads. Ensure SSH public key access or valid sudoer accounts are tested prior to enforcing root password restrictions.
2. **Encrypted Vault Best Practices**: When `--encrypt-backups` is enabled, pre-change copies of sensitive files like `/etc/shadow` are encrypted immediately in memory and stored as `.enc` files. Always retain the vault password to enable subsequent rollbacks.
3. **Audit Disclaimer**: Technical compliance scores generated by `stig-linux` reflect local script evaluation only and do not substitute for formal security authorization (ATO) or independent accreditation.
