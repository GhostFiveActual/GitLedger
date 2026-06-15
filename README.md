# GitLedger

<p align="center">
  <strong>Repository Governance, Lifecycle Management, and Portfolio Intelligence for GitHub</strong>
</p>

<p align="center">
  Audit • Archive • Govern • Retire
</p>

---

## Overview

GitLedger helps developers, engineering leaders, platform teams, and organizations understand, organize, archive, and retire GitHub repositories safely.

Whether you're managing a handful of repositories or thousands, GitLedger provides visibility, governance, and lifecycle controls to maintain a healthy GitHub portfolio.

Rather than blindly deleting repositories, GitLedger encourages informed decisions through auditing, reporting, inventory generation, and archive-first workflows.

---

## Why GitLedger?

Over time, GitHub accounts accumulate:

* Coursework repositories
* Certification projects
* Tutorial code
* Hackathon experiments
* Forked repositories
* Proof-of-concept applications
* Legacy projects
* Abandoned prototypes

Most developers eventually ask:

> Which repositories should I keep, archive, or retire?

GitLedger was created to answer that question.

---

## Core Principles

### Audit Before Action

Understand your repository landscape before making changes.

### Export Before Change

Always generate a record of your repositories before lifecycle operations.

### Archive Before Delete

Preserve history whenever possible.

### Verify Before Execution

Use dry runs and validation before performing destructive actions.

---

# Features

## Repository Auditing

Generate a complete inventory of repositories.

```bash
gitledger audit
```

Detailed view:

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

## CSV Reporting

Export repository metadata for review and governance.

```bash
gitledger export \
  --visibility public \
  --report gitledger-report.csv
```

Exported Fields:

* Name
* Owner
* Visibility
* Fork Status
* Archive Status
* Last Updated
* Repository URL

---

## Repository Inventory Generation

Generate reviewable repository lists.

```bash
gitledger list \
  --visibility public \
  --file gitledger-repos.txt
```

Filtered Example:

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

> **Warning**
>
> Deletion is permanent and may impact GitHub contribution history.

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

Deletion requires:

```bash
gh auth refresh -h github.com -s delete_repo
```

---

## Repository Protection Lists

Protect repositories from archive and delete operations.

Create:

```text
keep.txt
```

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

## System Health Verification

Validate your environment before running lifecycle operations.

```bash
gitledger doctor
```

Example Output:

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

```bash
gitledger verify
```

Quickly confirm repository status after lifecycle operations.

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

Audit repositories:

```bash
gitledger audit --visibility public
```

Export metadata:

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
  --no-forks \
  --no-archived \
  --older-than-days 365
```

Review candidates:

```bash
nano archive-candidates.txt
```

Preview actions:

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

Verify:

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

## v1.2

* Contribution Impact Analysis
* Stale Repository Detection
* Repository Ownership Reporting

## v2.0

* Organization Governance
* Compliance Reporting
* GitHub Actions Integration
* Automated Lifecycle Policies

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

**Brandon Sutan**

Military Leader • Software Engineer • Systems Strategist

GitHub: https://github.com/GhostFiveActual

LinkedIn: https://linkedin.com/in/brandonsutan

---

## GitLedger

**Know your repositories before you manage them.**

