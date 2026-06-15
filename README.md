<div align="center">

# GitLedger

### Repository Governance • Lifecycle Management • Portfolio Intelligence

<p>
  <strong>Audit • Archive • Govern • Retire</strong>
</p>

<br>

<p>
  GitLedger helps developers, engineering leaders, platform teams, and organizations
  understand, organize, archive, and safely retire GitHub repositories.
</p>

<p>
  Built for repository governance, portfolio cleanup, lifecycle management,
  and long-term GitHub hygiene.
</p>

<br>

<p>
  <a href="#features"><strong>Features</strong></a> •
  <a href="#installation"><strong>Installation</strong></a> •
  <a href="#recommended-workflow"><strong>Workflow</strong></a> •
  <a href="#roadmap"><strong>Roadmap</strong></a>
</p>

<br>

![Version](https://img.shields.io/badge/version-1.0.0-blue)
![Platform](https://img.shields.io/badge/platform-GitHub-black)
![Linux](https://img.shields.io/badge/Linux-supported-success)
![Windows](https://img.shields.io/badge/Windows-supported-success)
![PowerShell](https://img.shields.io/badge/PowerShell-supported-blue)
![License](https://img.shields.io/badge/license-MIT-green)

</div>

---

## Overview

GitLedger is a repository governance and lifecycle management toolkit for GitHub.

As repositories accumulate over time through coursework, certifications, experiments, tutorials, proofs-of-concept, and legacy projects, it becomes increasingly difficult to determine what should remain active, what should be archived, and what should be retired.

GitLedger provides the visibility and tooling needed to make those decisions intentionally.

Instead of asking:

> What can I delete?

GitLedger helps answer:

> What should I preserve, archive, govern, and eventually retire?

---

## Why GitLedger?

Most GitHub accounts eventually accumulate:

* Course repositories
* Certification projects
* Tutorial code
* Experiments
* Forks
* Proof-of-concept applications
* Legacy projects
* Abandoned prototypes

Repository sprawl creates:

* Portfolio clutter
* Reduced discoverability
* Maintenance overhead
* Governance challenges
* Increased technical debt

GitLedger helps restore visibility and control.

---

## Core Principles

| Principle                 | Description                                                 |
| ------------------------- | ----------------------------------------------------------- |
| 🔍 Audit First            | Understand your repository landscape before making changes. |
| 📊 Export Before Change   | Create a record before lifecycle operations.                |
| 📦 Archive Before Delete  | Preserve history whenever possible.                         |
| ✅ Verify Before Execution | Validate actions before making changes.                     |

---

# Quick Start

Audit repositories:

```bash
gitledger audit --visibility public
```

Export repository metadata:

```bash
gitledger export \
  --visibility public \
  --report gitledger-report.csv
```

Generate archive candidates:

```bash
gitledger list \
  --visibility public \
  --file archive-candidates.txt \
  --older-than-days 365
```

Preview changes:

```bash
gitledger archive \
  --file archive-candidates.txt \
  --dry-run
```

---

# Features

## Repository Auditing

Generate a complete inventory of repositories.

```bash
gitledger audit
```

Detailed inventory:

```bash
gitledger audit --visibility public --show-repos
```

Example Output:

```text
GitLedger Repository Audit
==========================

Visibility: public

Total Repositories: 42
Active Repositories: 37
Archived Repositories: 5
Fork Repositories: 3
```

---

## Repository Reporting

Export repository metadata for review and governance.

```bash
gitledger export \
  --visibility public \
  --report gitledger-report.csv
```

Exported fields:

* Repository Name
* Owner
* Visibility
* Fork Status
* Archive Status
* Last Updated
* Repository URL

---

## Repository Inventory Lists

Generate reviewable repository inventories.

```bash
gitledger list \
  --visibility public \
  --file gitledger-repos.txt
```

Generate archive candidates:

```bash
gitledger list \
  --visibility public \
  --file archive-candidates.txt \
  --no-forks \
  --no-archived \
  --older-than-days 365
```

---

## Archive Repositories

Preview:

```bash
gitledger archive \
  --file archive-candidates.txt \
  --dry-run
```

Execute:

```bash
gitledger archive \
  --file archive-candidates.txt \
  --yes
```

---

## Unarchive Repositories

```bash
gitledger unarchive \
  --file archived-repositories.txt \
  --yes
```

---

## Delete Repositories

⚠️ Deletion is permanent.

Preview:

```bash
gitledger delete \
  --file delete-candidates.txt \
  --dry-run
```

Execute:

```bash
gitledger delete \
  --file delete-candidates.txt \
  --yes
```

Enable delete permissions:

```bash
gh auth refresh -h github.com -s delete_repo
```

---

## Repository Protection Lists

Protect repositories from archive and delete operations.

Example:

```text
GitLedger
portfolio-site
important-project
```

Usage:

```bash
gitledger archive \
  --file archive-candidates.txt \
  --skip-file keep.txt \
  --yes
```

---

## Environment Validation

Validate your environment before running lifecycle operations.

```bash
gitledger doctor
```

Example:

```text
GitLedger Doctor
==============

✓ GitHub CLI installed
✓ jq installed
✓ git installed
✓ GitHub authentication active
```

---

## Verify Repository State

Verify repository status after lifecycle operations.

```bash
gitledger verify
```

---

# Installation

## Linux

### Fedora

```bash
sudo dnf install gh jq git
```

### Ubuntu / Debian

```bash
sudo apt update
sudo apt install gh jq git
```

Authenticate GitHub:

```bash
gh auth login
```

Enable repository deletion support:

```bash
gh auth refresh -h github.com -s delete_repo
```

Install GitLedger:

```bash
chmod +x gitledger

sudo cp gitledger /usr/local/bin/gitledger

sudo chmod +x /usr/local/bin/gitledger
```

Verify installation:

```bash
gitledger version
```

---

## Windows

Requirements:

* PowerShell 7+
* GitHub CLI
* Git
* jq

Enable script execution:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

Authenticate:

```powershell
gh auth login
```

Run:

```powershell
.\GitLedger.ps1 doctor
```

---

# Recommended Workflow

## 1. Audit

```bash
gitledger audit --visibility public
```

## 2. Export

```bash
gitledger export \
  --visibility public \
  --report gitledger-report.csv
```

## 3. Generate Candidates

```bash
gitledger list \
  --visibility public \
  --file archive-candidates.txt \
  --no-forks \
  --no-archived \
  --older-than-days 365
```

## 4. Review

```bash
nano archive-candidates.txt
```

## 5. Preview

```bash
gitledger archive \
  --file archive-candidates.txt \
  --dry-run
```

## 6. Execute

```bash
gitledger archive \
  --file archive-candidates.txt \
  --yes
```

## 7. Verify

```bash
gitledger verify
```

---

# Contribution History Considerations

Deleting repositories can affect contribution activity displayed on your GitHub profile.

If preserving contribution history is important:

> Archive repositories instead of deleting them.

GitLedger intentionally promotes an archive-first workflow to reduce accidental loss of historical work.

---

# Roadmap

## v1.1

* Repository Health Scoring
* Lifecycle Recommendations
* Enhanced Reporting
* Additional Filtering Options

## v1.2

* Contribution Impact Analysis
* Stale Repository Detection
* Repository Ownership Reporting
* Repository Risk Assessment

## v2.0

* Organization Governance
* Compliance Reporting
* GitHub Actions Integration
* Automated Lifecycle Policies
* Repository Health Dashboards

---

# Use Cases

### Individual Developers

Clean up years of accumulated repositories.

### Engineering Managers

Understand repository ownership and lifecycle status.

### Platform Engineering Teams

Govern large repository ecosystems.

### CTOs & CIOs

Reduce repository debt and improve portfolio visibility.

---

# License

MIT License

---

# Author

<div align="center">

## Brandon Sutan

Military Leader • Software Engineer • Systems Strategist

GitHub: https://github.com/GhostFiveActual

LinkedIn: https://linkedin.com/in/brandonsutan

</div>

---

<div align="center">

### GitLedger

**Know your repositories before you manage them.**

</div>
