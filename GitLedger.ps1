param(
    [Parameter(Position = 0)]
    [string]$Command = "interactive"
)

$AppName = "GitLedger"
$Version = "2.0.0"
$ReportDir = "gitledger-reports"
$CacheDir = ".gitledger-cache"
$SelectionFile = Join-Path $CacheDir "selected-repos.txt"
$PageSize = 10

function Ensure-Dirs {
    if (-not (Test-Path $ReportDir)) { New-Item -ItemType Directory -Path $ReportDir | Out-Null }
    if (-not (Test-Path $CacheDir)) { New-Item -ItemType Directory -Path $CacheDir | Out-Null }
    if (-not (Test-Path $SelectionFile)) { New-Item -ItemType File -Path $SelectionFile | Out-Null }
}

function Show-Banner {
@"
╔════════════════════════════════════╗
║             GitLedger             ║
║     GitHub Portfolio Intelligence ║
║        Brandon Sutan © 2026       ║
╚════════════════════════════════════╝

$AppName v$Version

"@ | Write-Host
}

function Require-Tools {
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { throw "Missing required tool: GitHub CLI 'gh'. Install GitHub CLI, then run: gh auth login" }
    try { gh auth status *> $null } catch { throw "GitHub authentication is not active. Run: gh auth login" }
}

function Get-AccountName { return (gh api user --jq ".login").Trim() }

function ConvertTo-Array {
    param($Value)
    if ($null -eq $Value) { return @() }
    if ($Value -is [System.Array]) { return @($Value) }
    return @($Value)
}

function Get-Repos {
    param([ValidateSet("all", "public", "private", "archived")][string]$Scope = "all")

    $owner = Get-AccountName
    $publicRepos = @()
    $privateRepos = @()

    if ($Scope -in @("all", "public", "archived")) {
        $json = gh repo list $owner --visibility public --limit 9999 --json nameWithOwner,isFork,isArchived,updatedAt,visibility,url
        $publicRepos = ConvertTo-Array ($json | ConvertFrom-Json)
    }

    if ($Scope -in @("all", "private", "archived")) {
        $json = gh repo list $owner --visibility private --limit 9999 --json nameWithOwner,isFork,isArchived,updatedAt,visibility,url
        $privateRepos = ConvertTo-Array ($json | ConvertFrom-Json)
    }

    switch ($Scope) {
        "public" { $repos = $publicRepos }
        "private" { $repos = $privateRepos }
        "archived" { $repos = @($publicRepos + $privateRepos | Where-Object { $_.isArchived -eq $true }) }
        default { $repos = @($publicRepos + $privateRepos) }
    }

    return @($repos | Sort-Object { [datetime]$_.updatedAt } -Descending)
}

function Get-DaysOld {
    param([string]$UpdatedAt)
    try {
        $updated = ([datetime]$UpdatedAt).ToUniversalTime()
        $now = (Get-Date).ToUniversalTime()
        return [int](New-TimeSpan -Start $updated -End $now).TotalDays
    } catch { return 0 }
}

function ConvertTo-YesNo { param([bool]$Value) if ($Value) { return "Yes" } return "No" }

function Get-Recommendation {
    param([bool]$Archived, [bool]$Fork, [int]$Days)
    if ($Archived) { return "ARCHIVED" }
    if ($Fork -and $Days -ge 180) { return "DELETE REVIEW" }
    if ($Days -ge 365) { return "ARCHIVE" }
    if ($Days -ge 180) { return "REVIEW" }
    return "KEEP"
}

function Select-Scope {
    Write-Host ""
    Write-Host "Show repos:"
    Write-Host "1. All"
    Write-Host "2. Public"
    Write-Host "3. Private"
    Write-Host "4. Archived"
    Write-Host ""

    $choice = Read-Host "Selection [1]"

    switch ($choice.ToLower()) {
        "2" { return "public" }
        "public" { return "public" }
        "3" { return "private" }
        "private" { return "private" }
        "4" { return "archived" }
        "archived" { return "archived" }
        default { return "all" }
    }
}

function Get-SelectedRepos {
    Ensure-Dirs
    if (-not (Test-Path $SelectionFile)) { return @() }
    return @(Get-Content $SelectionFile | Where-Object { $_.Trim() -ne "" })
}

function Add-Selection {
    param([string]$Repo)
    Ensure-Dirs
    $selected = Get-SelectedRepos
    if ($selected -notcontains $Repo) { Add-Content -Path $SelectionFile -Value $Repo }
}

function Remove-Selection {
    param([string]$Repo)
    Ensure-Dirs
    $selected = Get-SelectedRepos | Where-Object { $_ -ne $Repo }
    Set-Content -Path $SelectionFile -Value $selected
}

function Clear-Selection { Ensure-Dirs; Clear-Content -Path $SelectionFile }

function Show-Selected {
    $selected = Get-SelectedRepos
    Write-Host ""
    Write-Host "Selected Repositories"
    Write-Host "────────────────────────────────────"

    if ($selected.Count -eq 0) { Write-Host "None selected."; return }

    for ($i = 0; $i -lt $selected.Count; $i++) { Write-Host "$($i + 1). $($selected[$i])" }
}

function Show-Summary {
    $repos = Get-Repos -Scope "all"
    $total = $repos.Count
    $public = @($repos | Where-Object { $_.visibility -eq "PUBLIC" }).Count
    $private = @($repos | Where-Object { $_.visibility -eq "PRIVATE" }).Count
    $archived = @($repos | Where-Object { $_.isArchived -eq $true }).Count
    $forks = @($repos | Where-Object { $_.isFork -eq $true }).Count

    $active = 0; $inactive = 0; $stale = 0; $dormant = 0; $archiveCandidates = 0; $deleteReview = 0

    foreach ($repo in $repos) {
        $days = Get-DaysOld $repo.updatedAt
        $rec = Get-Recommendation -Archived $repo.isArchived -Fork $repo.isFork -Days $days

        if ($days -lt 90) { $active++ }
        elseif ($days -lt 180) { $inactive++ }
        elseif ($days -lt 365) { $stale++ }
        else { $dormant++ }

        if ($rec -eq "ARCHIVE") { $archiveCandidates++ }
        if ($rec -eq "DELETE REVIEW") { $deleteReview++ }
    }

    Write-Host ""
    Write-Host "Portfolio Summary"
    Write-Host "────────────────────────────────────"
    Write-Host "GitHub Account       : $(Get-AccountName)"
    Write-Host "Total Repositories  : $total"
    Write-Host "Public Repositories : $public"
    Write-Host "Private Repositories: $private"
    Write-Host "Archived Repos      : $archived"
    Write-Host "Forks               : $forks"
    Write-Host ""
    Write-Host "Activity"
    Write-Host "────────────────────────────────────"
    Write-Host "Active   < 90 days   : $active"
    Write-Host "Inactive 90-180 days : $inactive"
    Write-Host "Stale    180-365 days: $stale"
    Write-Host "Dormant  365+ days   : $dormant"
    Write-Host ""
    Write-Host "Recommendations"
    Write-Host "────────────────────────────────────"
    Write-Host "Archive Candidates  : $archiveCandidates"
    Write-Host "Delete Review       : $deleteReview"
}

function Get-NumbersFromInput {
    param([string]$InputText)
    $matches = [regex]::Matches($InputText, "\d+")
    foreach ($match in $matches) { [int]$match.Value }
}

function Review-Repos {
    $scope = Select-Scope
    $repos = Get-Repos -Scope $scope
    $total = $repos.Count

    if ($total -eq 0) { Write-Host "No repositories found."; return }

    $page = 1
    $maxPage = [math]::Ceiling($total / $PageSize)

    while ($true) {
        $start = ($page - 1) * $PageSize
        $end = [math]::Min($start + $PageSize, $total)
        $selected = Get-SelectedRepos

        Write-Host ""
        Write-Host "Review Repositories"
        Write-Host "────────────────────────────────────"
        Write-Host "Showing: $scope | Page $page of $maxPage | Selected: $($selected.Count)"
        Write-Host ""

        for ($i = $start; $i -lt $end; $i++) {
            $repo = $repos[$i]
            $days = Get-DaysOld $repo.updatedAt
            $rec = Get-Recommendation -Archived $repo.isArchived -Fork $repo.isFork -Days $days
            $marker = " "
            if ($selected -contains $repo.nameWithOwner) { $marker = "✓" }
            $number = $i + 1
            $line = "{0,2}) [{1}] {2,-45} {3,-8} {4,4}d  {5}" -f $number, $marker, $repo.nameWithOwner, $repo.visibility.ToLower(), $days, $rec
            Write-Host $line
        }

        Write-Host ""
        Write-Host "Enter repo numbers to toggle selection. Example: 1 3 7"
        Write-Host ""
        Write-Host "A) Select all on page"
        Write-Host "N) Next page"
        Write-Host "P) Previous page"
        Write-Host "C) Clear selected"
        Write-Host "B) Back"
        Write-Host ""

        $inputValue = Read-Host "Choice"

        switch ($inputValue.ToLower()) {
            { $_ -in @("a", "all") } {
                for ($i = $start; $i -lt $end; $i++) { Add-Selection $repos[$i].nameWithOwner }
                Write-Host "Selected all repos on this page."
            }
            { $_ -in @("n", "next") } {
                if ($page -lt $maxPage) { $page++ } else { Write-Host "Already on last page." }
            }
            { $_ -in @("p", "previous", "prev") } {
                if ($page -gt 1) { $page-- } else { Write-Host "Already on first page." }
            }
            { $_ -in @("c", "clear") } {
                Clear-Selection
                Write-Host "Selection cleared."
            }
            { $_ -in @("b", "back") } { return }
            default {
                $numbers = @(Get-NumbersFromInput $inputValue)
                foreach ($number in $numbers) {
                    if ($number -ge 1 -and $number -le $total) {
                        $repoName = $repos[$number - 1].nameWithOwner
                        $selected = Get-SelectedRepos
                        if ($selected -contains $repoName) {
                            Remove-Selection $repoName
                            Write-Host "Removed: $repoName"
                        } else {
                            Add-Selection $repoName
                            Write-Host "Selected: $repoName"
                        }
                    }
                }
            }
        }
    }
}

function Archive-Selected {
    $selected = Get-SelectedRepos
    Write-Host ""
    Write-Host "Archive Repositories"
    Write-Host "────────────────────────────────────"

    if ($selected.Count -eq 0) { Write-Host "No repositories selected."; Write-Host "Use Review / Select first to choose repositories."; return }

    Show-Selected
    Write-Host ""
    $confirm = Read-Host "Archive selected repositories? y/N"
    if ($confirm.ToLower() -notin @("y", "yes")) { Write-Host "Archive cancelled."; return }

    foreach ($repo in $selected) { gh repo archive $repo --yes; Write-Host "Archived: $repo" }
}

function Unarchive-Selected {
    $selected = Get-SelectedRepos
    Write-Host ""
    Write-Host "Unarchive Repositories"
    Write-Host "────────────────────────────────────"

    if ($selected.Count -eq 0) { Write-Host "No repositories selected."; Write-Host "Use Review / Select first and choose Archived to select archived repositories."; return }

    Show-Selected
    Write-Host ""
    $confirm = Read-Host "Unarchive selected repositories? y/N"
    if ($confirm.ToLower() -notin @("y", "yes")) { Write-Host "Unarchive cancelled."; return }

    foreach ($repo in $selected) { gh repo unarchive $repo --yes; Write-Host "Unarchived: $repo" }
}

function Delete-Selected {
    $selected = Get-SelectedRepos
    Write-Host ""
    Write-Host "Delete Repositories"
    Write-Host "────────────────────────────────────"

    if ($selected.Count -eq 0) { Write-Host "No repositories selected."; Write-Host "Use Review / Select first to choose repositories."; return }

    Write-Host "WARNING: Deleting a repository permanently removes:"
    Write-Host "  - Git history"
    Write-Host "  - Issues"
    Write-Host "  - Pull requests"
    Write-Host "  - GitHub Actions history"
    Write-Host "  - Releases"
    Write-Host "  - Wiki content"
    Write-Host "  - Repository activity"
    Write-Host ""
    Write-Host "This cannot be undone."
    Show-Selected
    Write-Host ""

    $confirm = Read-Host "Type DELETE to continue"
    if ($confirm -ne "DELETE") { Write-Host "Delete cancelled."; return }

    foreach ($repo in $selected) {
        $shortName = Split-Path $repo -Leaf
        $typed = Read-Host "Type '$shortName' to delete $repo"
        if ($typed -eq $shortName) { gh repo delete $repo --yes; Write-Host "Deleted: $repo" } else { Write-Host "Skipped: $repo" }
    }
}

function Export-Selected {
    $selected = Get-SelectedRepos
    if ($selected.Count -eq 0) { Write-Host "No repositories selected."; return }
    $file = Join-Path $ReportDir "gitledger-selected-$(Get-Date -Format yyyyMMdd-HHmmss).txt"
    $selected | Set-Content $file
    Write-Host "Selected repository list created: $file"
}

function Export-Report {
    Write-Host ""
    Write-Host "Export Report"
    Write-Host "────────────────────────────────────"
    Write-Host "1. Full portfolio"
    Write-Host "2. Public only"
    Write-Host "3. Private only"
    Write-Host "4. Archived only"
    Write-Host "5. Selected list"
    Write-Host ""

    $choice = Read-Host "Selection [1]"

    switch ($choice) {
        "2" { $type = "public"; $repos = Get-Repos -Scope "public" }
        "3" { $type = "private"; $repos = Get-Repos -Scope "private" }
        "4" { $type = "archived"; $repos = Get-Repos -Scope "archived" }
        "5" { Export-Selected; return }
        default { $type = "portfolio"; $repos = Get-Repos -Scope "all" }
    }

    $file = Join-Path $ReportDir "gitledger-$type-$(Get-Date -Format yyyyMMdd-HHmmss).csv"

    $rows = foreach ($repo in $repos) {
        $days = Get-DaysOld $repo.updatedAt
        $rec = Get-Recommendation -Archived $repo.isArchived -Fork $repo.isFork -Days $days
        [PSCustomObject]@{
            name = $repo.nameWithOwner
            visibility = $repo.visibility.ToLower()
            fork = ConvertTo-YesNo $repo.isFork
            archived = ConvertTo-YesNo $repo.isArchived
            last_activity_days = $days
            updated_at = $repo.updatedAt
            url = $repo.url
            recommendation = $rec
        }
    }

    $rows | Export-Csv -NoTypeInformation -Path $file
    Write-Host "Report created: $file"
}

function Show-Help {
@"
$AppName v$Version

GitLedger is a GitHub portfolio intelligence and repository lifecycle tool.

Usage:
  .\GitLedger.ps1
  .\GitLedger.ps1 help
  .\GitLedger.ps1 version

Main Menu:
  1. Summary
  2. Review / Select
  3. Archive Selected
  4. Unarchive Selected
  5. Delete Selected
  6. Export
  7. View Selected
  8. Clear Selected
  9. Exit

Requirements:
  - PowerShell 7+
  - GitHub CLI
  - GitHub authentication with: gh auth login

For delete support:
  gh auth refresh -h github.com -s delete_repo
"@
}

function Main-Menu {
    while ($true) {
        Ensure-Dirs
        Write-Host ""
        Write-Host "1. Summary"
        Write-Host "2. Review / Select"
        Write-Host "3. Archive Selected"
        Write-Host "4. Unarchive Selected"
        Write-Host "5. Delete Selected"
        Write-Host "6. Export"
        Write-Host "7. View Selected"
        Write-Host "8. Clear Selected"
        Write-Host "9. Exit"
        Write-Host ""

        $choice = Read-Host "Selection"

        switch ($choice.ToLower()) {
            { $_ -in @("1", "summary") } { Show-Summary }
            { $_ -in @("2", "review", "select") } { Review-Repos }
            { $_ -in @("3", "archive") } { Archive-Selected }
            { $_ -in @("4", "unarchive") } { Unarchive-Selected }
            { $_ -in @("5", "delete") } { Delete-Selected }
            { $_ -in @("6", "export") } { Export-Report }
            { $_ -in @("7", "selected", "view") } { Show-Selected }
            { $_ -in @("8", "clear") } { Clear-Selection; Write-Host "Selection cleared." }
            { $_ -in @("9", "exit", "quit", "q") } { exit 0 }
            default { if ($choice.Trim() -ne "") { Write-Host "Invalid selection." } }
        }
    }
}

Ensure-Dirs

switch ($Command.ToLower()) {
    { $_ -in @("help", "-h", "--help") } { Show-Help; exit 0 }
    { $_ -in @("version", "-v", "--version") } { Write-Host "$AppName v$Version"; exit 0 }
    default { Show-Banner; Require-Tools; Main-Menu }
}
