<div align="center">

# GitLedger

### GitHub Portfolio Intelligence • Repository Review • Lifecycle Management

<p>
  <strong>Review • Select • Archive • Unarchive • Export • Retire Safely</strong>
</p>

<br>

<p>
  GitLedger helps developers and small teams understand, organize, archive,
  unarchive, export, and safely retire GitHub repositories.
</p>

<p>
  Built for portfolio cleanup, repository lifecycle management,
  and long-term GitHub hygiene.
</p>

<br>

![Version](https://img.shields.io/badge/version-2.0.0-blue)
![Platform](https://img.shields.io/badge/platform-GitHub-black)
![Linux](https://img.shields.io/badge/Linux-supported-success)
![Windows](https://img.shields.io/badge/Windows-supported-success)
![PowerShell](https://img.shields.io/badge/PowerShell-supported-blue)
![License](https://img.shields.io/badge/license-MIT-green)

</div>

---

## Overview

GitLedger is a GitHub portfolio intelligence and repository lifecycle tool.

Over time, GitHub accounts collect coursework, tutorials, experiments, certification projects, forks, prototypes, private applications, and legacy repositories. GitLedger gives you a clear summary of your repository portfolio and a simple review workflow for deciding what to keep, archive, unarchive, export, or delete.

GitLedger v2 focuses on a clean interactive workflow instead of long command chains or manually managed repository list files.

---

## What GitLedger Helps You Answer

- How many public and private repositories do I have?
- Which repositories are active, stale, or dormant?
- Which repositories may be archive candidates?
- Which repositories should be reviewed before deletion?
- Which repositories are currently archived?
- Which repositories should I select for archive, unarchive, delete, or export?

---

## Core Principles

| Principle | Description |
| --- | --- |
| Audit first | Understand your repository portfolio before making changes. |
| Select intentionally | Use review mode to choose exactly which repositories to manage. |
| Archive before delete | Preserve history whenever possible. |
| Export before major cleanup | Keep a report before lifecycle operations. |
| Delete cautiously | Deletion is permanent and requires explicit confirmation. |

---

## Features

### Portfolio Summary

View high-level repository metrics without printing every repository.

```text
Portfolio Summary
────────────────────────────────────
GitHub Account       : GhostFiveActual
Total Repositories  : 42
Public Repositories : 28
Private Repositories: 14
Archived Repos      : 6
Forks               : 3

Activity
────────────────────────────────────
Active   < 90 days   : 18
Inactive 90-180 days : 7
Stale    180-365 days: 9
Dormant  365+ days   : 8

Recommendations
────────────────────────────────────
Archive Candidates  : 5
Delete Review       : 2
```

### Review / Select

Review repositories in pages and toggle selection with simple number input.

```text
Review Repositories
────────────────────────────────────
Showing: all | Page 1 of 4 | Selected: 2

 1) [ ] owner/project-a       public      12d  KEEP
 2) [✓] owner/old-demo        public     690d  ARCHIVE
 3) [ ] owner/private-app     private     44d  KEEP
```

Available actions in review mode:

```text
1 3 7  Toggle selection
A      Select all on page
N      Next page
P      Previous page
C      Clear selected
B      Back
```

### Archive Selected

Archive selected repositories without deleting history.

### Unarchive Selected

Select archived repositories from review mode and restore them.

### Delete Selected

Deletion requires strong confirmation.

GitLedger warns that deleting a repository permanently removes:

- Git history
- Issues
- Pull requests
- GitHub Actions history
- Releases
- Wiki content
- Repository activity

### Export Reports

Export repository data to CSV.

Supported exports:

- Full portfolio
- Public repositories
- Private repositories
- Archived repositories
- Selected repository list

CSV fields:

- name
- visibility
- fork
- archived
- last_activity_days
- updated_at
- url
- recommendation

Boolean fields export as `Yes` or `No`.

---

## Requirements

### Linux

- GitHub CLI
- jq
- git recommended

### Windows

- PowerShell 7+
- GitHub CLI
- git recommended

> The PowerShell version does not require jq.

---

## Installation

### Linux

Install dependencies.

#### Fedora

```bash
sudo dnf install gh jq git
```

#### Ubuntu / Debian

```bash
sudo apt update
sudo apt install gh jq git
```

Authenticate GitHub.

```bash
gh auth login
```

Install GitLedger.

```bash
chmod +x gitledger
sudo cp gitledger /usr/local/bin/gitledger
```

Run GitLedger.

```bash
gitledger
```

---

### Windows

Install:

- PowerShell 7+
- GitHub CLI
- Git

Authenticate GitHub.

```powershell
gh auth login
```

Enable script execution if needed.

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

Run GitLedger.

```powershell
.\GitLedger.ps1
```

---

## Delete Permission

GitHub requires an additional OAuth scope for repository deletion.

Enable delete support with:

```bash
gh auth refresh -h github.com -s delete_repo
```

PowerShell:

```powershell
gh auth refresh -h github.com -s delete_repo
```

---

## Usage

### Linux / macOS

```bash
gitledger
```

### Windows PowerShell

```powershell
.\GitLedger.ps1
```

### Main Menu

```text
1. Summary
2. Review / Select
3. Archive Selected
4. Unarchive Selected
5. Delete Selected
6. Export
7. View Selected
8. Clear Selected
9. Exit
```

---

## Recommended Workflow

### 1. Start GitLedger

```bash
gitledger
```

or:

```powershell
.\GitLedger.ps1
```

### 2. Review the Portfolio Summary

Use Summary to understand repository counts, activity age, archived repositories, forks, and recommendations.

### 3. Review and Select Repositories

Choose Review / Select.

Pick a scope:

```text
1. All
2. Public
3. Private
4. Archived
```

Toggle repositories by number.

```text
1 2 5
```

### 4. Export Before Cleanup

Create a full portfolio report before changes.

### 5. Archive First

Archive repositories you may want to preserve but stop maintaining.

### 6. Unarchive When Needed

Choose Archived in Review / Select, select repositories, then run Unarchive Selected.

### 7. Delete Only After Review

Use Delete Selected only for repositories you are sure should be permanently removed.

---

## Archive vs Delete

### Archive when:

- The repository has historical value.
- The project is complete but no longer maintained.
- You may want to reference it later.
- You want to preserve issues, pull requests, and history.

### Delete when:

- The repository is temporary.
- The repository has no portfolio value.
- The repository contains duplicated or disposable code.
- You are certain you do not need the history.

---

## Contribution History Considerations

Deleting repositories can affect contribution activity displayed on your GitHub profile.

If preserving contribution history is important, archive repositories instead of deleting them.

---

## File Output

GitLedger creates reports in:

```text
gitledger-reports/
```

GitLedger stores temporary selected repositories in:

```text
.gitledger-cache/
```

You can safely clear selected repositories from the main menu.

---

## Roadmap

### v2.x

- Dependency health scanning
- Security health scanning
- Repository README quality scoring
- Repository topic and description checks
- Portfolio readiness scoring

### v3.x

- Pull request based dependency update workflow
- GitHub Actions integration
- Advanced repository health dashboards
- Organization governance features

---

## License

MIT License

---

## Author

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
