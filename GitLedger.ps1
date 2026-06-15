param(
    [Parameter(Position = 0)]
    [string]$Command = "help",

    [string]$Owner = "",

    [ValidateSet("public", "private", "internal")]
    [string]$Visibility = "public",

    [string]$Visiblity = "",

    [string]$File = "gitledger-repos.txt",
    [string]$Report = "gitledger-report.csv",
    [string]$SkipFile = "",
    [int]$OlderThanDays = 0,

    [switch]$NoForks,
    [switch]$NoArchived,
    [switch]$ShowRepos,
    [switch]$DryRun,
    [switch]$Yes
)

$AppName = "GitLedger"
$Version = "1.0.0"

if ($Visiblity -ne "") {
    $Visibility = $Visiblity
}

function Show-Help {
@"
$AppName v$Version

Repository governance, auditing, lifecycle management, and portfolio intelligence for GitHub.

Usage:
  .\GitLedger.ps1 <command> [options]

Commands:
  audit       Audit repository inventory
  export      Export repository metadata to CSV
  list        Generate a reviewable repository list
  archive     Archive repositories from a file
  unarchive   Unarchive repositories from a file
  delete      Delete repositories from a file
  verify      Re-run audit after changes
  doctor      Check required tools and authentication
  version     Show version
  help        Show help

Options:
  -Owner OWNER
  -Visibility public|private|internal
  -File FILE
  -Report FILE
  -SkipFile FILE
  -OlderThanDays DAYS
  -NoForks
  -NoArchived
  -ShowRepos
  -DryRun
  -Yes

Examples:
  .\GitLedger.ps1 doctor
  .\GitLedger.ps1 version
  .\GitLedger.ps1 audit -Visibility public -ShowRepos
  .\GitLedger.ps1 audit -Visibility private -ShowRepos
  .\GitLedger.ps1 export -Visibility public -Report gitledger-report.csv
  .\GitLedger.ps1 list -Visibility public -File gitledger-repos.txt -NoForks -NoArchived
  .\GitLedger.ps1 archive -File gitledger-repos.txt -DryRun
  .\GitLedger.ps1 archive -File gitledger-repos.txt -Yes
  .\GitLedger.ps1 delete -File delete-candidates.txt -DryRun
  .\GitLedger.ps1 delete -File delete-candidates.txt -Yes
"@
}

function Require-Tools {
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
        throw "GitHub CLI 'gh' is required."
    }

    if (-not (Get-Command jq -ErrorAction SilentlyContinue)) {
        throw "jq is required."
    }
}

function Invoke-Doctor {
    Write-Host "$AppName Doctor"
    Write-Host "=============="

    if (Get-Command gh -ErrorAction SilentlyContinue) {
        $ghVersion = gh --version | Select-Object -First 1
        Write-Host "✓ GitHub CLI installed: $ghVersion"
    }
    else {
        Write-Host "✗ GitHub CLI missing"
    }

    if (Get-Command jq -ErrorAction SilentlyContinue) {
        $jqVersion = jq --version
        Write-Host "✓ jq installed: $jqVersion"
    }
    else {
        Write-Host "✗ jq missing"
    }

    if (Get-Command git -ErrorAction SilentlyContinue) {
        $gitVersion = git --version
        Write-Host "✓ git installed: $gitVersion"
    }
    else {
        Write-Host "✗ git missing"
    }

    try {
        gh auth status *> $null
        Write-Host "✓ GitHub authentication active"
    }
    catch {
        Write-Host "✗ GitHub authentication not active"
    }

    Write-Host ""
    Write-Host "For delete support, run:"
    Write-Host "  gh auth refresh -h github.com -s delete_repo"
}

function Get-ReposJson {
    if ($Owner -ne "") {
        $json = gh repo list $Owner `
            --visibility $Visibility `
            --limit 9999 `
            --json name,nameWithOwner,isFork,isArchived,updatedAt,visibility,url
    }
    else {
        $json = gh repo list `
            --visibility $Visibility `
            --limit 9999 `
            --json name,nameWithOwner,isFork,isArchived,updatedAt,visibility,url
    }

    $repos = $json | ConvertFrom-Json

    if ($null -eq $repos) {
        return @()
    }

    if ($NoForks) {
        $repos = $repos | Where-Object { $_.isFork -eq $false }
    }

    if ($NoArchived) {
        $repos = $repos | Where-Object { $_.isArchived -eq $false }
    }

    if ($OlderThanDays -gt 0) {
        $cutoff = (Get-Date).ToUniversalTime().AddDays(-$OlderThanDays)
        $repos = $repos | Where-Object { [datetime]$_.updatedAt -lt $cutoff }
    }

    return @($repos)
}

function Test-Skipped {
    param([string]$Repo)

    if ($SkipFile -eq "" -or -not (Test-Path $SkipFile)) {
        return $false
    }

    $repoShort = Split-Path $Repo -Leaf
    $skipItems = Get-Content $SkipFile |
        Where-Object { $_ -and -not $_.Trim().StartsWith("#") } |
        ForEach-Object { $_.Trim() }

    return ($skipItems -contains $Repo -or $skipItems -contains $repoShort)
}

function Normalize-RepoName {
    param([string]$Repo)

    $cleanRepo = $Repo.Trim()

    if ($cleanRepo -like "*/*") {
        return $cleanRepo
    }

    if ($Owner -ne "") {
        return "$Owner/$cleanRepo"
    }

    return $cleanRepo
}

function Audit-Repos {
    $repos = Get-ReposJson

    Write-Host "$AppName Repository Audit"
    Write-Host "=========================="

    if ($Owner -ne "") {
        Write-Host "Owner: $Owner"
    }

    Write-Host "Visibility: $Visibility"
    Write-Host ""

    Write-Host "Total Repositories: $($repos.Count)"
    Write-Host "Active Repositories: $(@($repos | Where-Object { $_.isArchived -eq $false }).Count)"
    Write-Host "Archived Repositories: $(@($repos | Where-Object { $_.isArchived -eq $true }).Count)"
    Write-Host "Fork Repositories: $(@($repos | Where-Object { $_.isFork -eq $true }).Count)"

    if ($ShowRepos) {
        Write-Host ""
        Write-Host "Repositories"
        Write-Host "------------"

        foreach ($repo in $repos) {
            $flags = @()

            if ($repo.isArchived) {
                $flags += "archived"
            }

            if ($repo.isFork) {
                $flags += "fork"
            }

            $suffix = ""

            if ($flags.Count -gt 0) {
                $suffix = " " + ($flags -join " ")
            }

            Write-Host "- $($repo.nameWithOwner) [$($repo.visibility)]$suffix"
        }
    }
}

function Export-Repos {
    $repos = Get-ReposJson

    $repos |
        Select-Object name,nameWithOwner,visibility,isFork,isArchived,updatedAt,url |
        Export-Csv -NoTypeInformation -Path $Report

    Write-Host "$AppName CSV report created: $Report"
}

function List-Repos {
    $repos = Get-ReposJson

    $repos |
        ForEach-Object { $_.nameWithOwner } |
        Set-Content $File

    Write-Host "$AppName repository list created: $File"
    Write-Host "Review before making changes:"
    Write-Host "  notepad $File"
}

function Run-RepoAction {
    param([string]$Action)

    if (-not (Test-Path $File)) {
        throw "Repository list file not found: $File"
    }

    $effectiveDryRun = $DryRun -or (-not $Yes)

    if ($effectiveDryRun) {
        Write-Host "DRY RUN enabled. No changes will be made."
    }

    $repos = Get-Content $File |
        Where-Object { $_ -and -not $_.Trim().StartsWith("#") }

    foreach ($repo in $repos) {
        $normalized = Normalize-RepoName $repo

        if (Test-Skipped $normalized) {
            Write-Host "Skipping protected repository: $normalized"
            continue
        }

        if ($effectiveDryRun) {
            Write-Host "[DRY RUN] Would $Action repository: $normalized"
            continue
        }

        switch ($Action) {
            "archive" {
                gh repo archive $normalized --yes
            }
            "unarchive" {
                gh repo unarchive $normalized --yes
            }
            "delete" {
                gh repo delete $normalized --yes
            }
            default {
                throw "Invalid action: $Action"
            }
        }

        Write-Host "Completed $Action`: $normalized"
    }
}

switch ($Command) {
    "help" {
        Show-Help
        exit 0
    }
    "--help" {
        Show-Help
        exit 0
    }
    "-h" {
        Show-Help
        exit 0
    }
    "version" {
        Write-Host "$AppName v$Version"
        exit 0
    }
    "--version" {
        Write-Host "$AppName v$Version"
        exit 0
    }
    "-v" {
        Write-Host "$AppName v$Version"
        exit 0
    }
}

Require-Tools

switch ($Command) {
    "audit" {
        Audit-Repos
    }
    "export" {
        Export-Repos
    }
    "list" {
        List-Repos
    }
    "archive" {
        Run-RepoAction "archive"
    }
    "unarchive" {
        Run-RepoAction "unarchive"
    }
    "delete" {
        Run-RepoAction "delete"
    }
    "verify" {
        Audit-Repos
    }
    "doctor" {
        Invoke-Doctor
    }
    default {
        Write-Host "Unknown command: $Command"
        Show-Help
        exit 1
    }
}
