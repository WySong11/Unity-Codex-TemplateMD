# Codex CLI stable-update check and explicit maintenance update.
# Windows PowerShell 5.1+; requires installed Codex CLI on PATH.
# Does not install a new CLI, alter Codex config, kill/restart sessions, or touch Git.
[CmdletBinding()]
param(
    [ValidateSet('Check', 'Update')]
    [string]$Action = 'Check'
)

$ErrorActionPreference = 'Stop'
$releaseApi = 'https://api.github.com/repos/openai/codex/releases/latest'

function Write-Info([string]$Message) {
    Write-Host "[INFO] $Message" -ForegroundColor Cyan
}
function Write-Warn([string]$Message) {
    Write-Host "[WARN] $Message" -ForegroundColor Yellow
}
function Write-Fail([string]$Message) {
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

function Get-InstalledCodex {
    $commands = @(Get-Command -Name codex -All -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandType -in @('Application', 'ExternalScript') })
    if ($commands.Count -eq 0) {
        throw 'codex is not on PATH. Install the CLI using official guidance first.'
    }

    $paths = @($commands | ForEach-Object { [string]$_.Source } | Sort-Object -Unique)
    $dirs = @($paths | ForEach-Object {
        [System.IO.Path]::GetDirectoryName($_)
    } | Sort-Object -Unique)

    Write-Info 'codex commands found on PATH:'
    foreach ($path in $paths) { Write-Host "  $path" }

    $rawVersion = (& codex --version 2>&1 | Out-String).Trim()
    if ($LASTEXITCODE -ne 0) {
        throw "codex --version failed (exit $LASTEXITCODE): $rawVersion"
    }
    $found = [regex]::Match($rawVersion, '(?<![0-9])([0-9]+\.[0-9]+\.[0-9]+)(-(?:alpha|beta|rc)[0-9A-Za-z.-]*)?')
    if (-not $found.Success) {
        throw "Cannot parse Codex CLI version from: $rawVersion"
    }

    return [pscustomobject]@{
        Version = [version]$found.Groups[1].Value
        IsPrerelease = $found.Groups[2].Success
        Raw = $rawVersion
        Paths = $paths
        DirectoryCount = $dirs.Count
    }
}

function Get-OfficialStable {
    # Read-only GitHub releases/latest API. GitHub filters out draft/prerelease releases.
    # Do not use a cached value or guess when the network/API is unavailable.
    $previous = [System.Net.ServicePointManager]::SecurityProtocol
    try {
        [System.Net.ServicePointManager]::SecurityProtocol = (
            $previous -bor [System.Net.SecurityProtocolType]::Tls12
        )
        $release = Invoke-RestMethod -Method Get -Uri $releaseApi -TimeoutSec 25 -Headers @{
            'Accept' = 'application/vnd.github+json'
            'User-Agent' = 'Unity-Codex-TemplateMD-CodexCLIUpdate'
        }
    } finally {
        [System.Net.ServicePointManager]::SecurityProtocol = $previous
    }

    if ($null -eq $release -or $release.draft -eq $true -or $release.prerelease -eq $true) {
        throw 'GitHub API did not return a verified stable release.'
    }

    $tag = [string]$release.tag_name
    $match = [regex]::Match($tag, '^(?:rust-v|v)?([0-9]+\.[0-9]+\.[0-9]+)$')
    if (-not $match.Success) {
        throw "Unexpected stable release tag format: $tag"
    }
    return [pscustomobject]@{
        Version = [version]$match.Groups[1].Value
        Tag = $tag
        Url = [string]$release.html_url
    }
}

function Test-OtherCodexSessions {
    # Best-effort safeguard; cannot prove sessions on other machines/users are idle.
    try {
        $running = @(Get-Process -Name codex -ErrorAction SilentlyContinue)
    } catch {
        throw "Unable to inspect active Codex processes: $($_.Exception.Message)"
    }
    if ($running.Count -gt 0) {
        Write-Warn 'An active codex process was found; installation was not started.'
        foreach ($proc in $running) { Write-Warn "Process codex.exe PID=$($proc.Id)" }
        Write-Info 'Finish work, exit all Codex CLI sessions, then run this BAT from a separate terminal.'
        return $false
    }
    return $true
}

try {
    Write-Info "Codex CLI maintenance action: $Action"
    $installed = Get-InstalledCodex
    $stable = Get-OfficialStable
    Write-Info "Installed: $($installed.Raw)"
    Write-Info "Latest stable: $($stable.Version) (tag $($stable.Tag))"
    if ($stable.Url -match '^https://github\.com/openai/codex/releases/') {
        Write-Info "Official release: $($stable.Url)"
    }

    if ($installed.Version -gt $stable.Version) {
        Write-Warn 'Installed version is newer than the latest published stable. No downgrade attempted.'
        exit 0
    }
    $needsUpdate = ($installed.Version -lt $stable.Version) -or $installed.IsPrerelease
    if (-not $needsUpdate) {
        Write-Info 'Codex CLI is already at the latest stable version.'
        exit 0
    }

    Write-Warn "Update available: $($installed.Raw) -> $($stable.Version)"
    if ($Action -eq 'Check') {
        Write-Info 'Read-only check only: no installation, configuration or session change.'
        Write-Info 'To update later, exit Codex and run: CodexCLIUpdate.bat -Action Update'
        exit 2
    }

    if ($installed.DirectoryCount -gt 1) {
        Write-Warn 'Multiple Codex installation directories were found. Update was not started.'
        Write-Info 'Use Get-Command codex -All and update the intended installation separately.'
        exit 4
    }
    if (-not (Test-OtherCodexSessions)) { exit 4 }

    $updateHelp = (& codex update --help 2>&1 | Out-String)
    if ($LASTEXITCODE -ne 0) {
        Write-Fail 'This Codex installation does not support codex update --help.'
        Write-Info 'Use the official installer/package-manager instructions for this installation.'
        exit 4
    }

    Write-Warn 'The update may replace the Codex CLI executable. Current sessions must be closed.'
    Write-Info 'It will not close, restart or automatically resume any Codex session.'
    $consent = [string](Read-Host 'Run official codex update now? [y/N]')
    if ($consent -notmatch '^(?i:y|yes)$') {
        Write-Warn 'Update cancelled. Nothing installed.'
        exit 4
    }

    # Check again after approval, just before invoking the official updater.
    if (-not (Test-OtherCodexSessions)) { exit 4 }
    Write-Info 'Running official codex update...'
    & codex update
    $updateExit = [int]$LASTEXITCODE
    if ($updateExit -ne 0) {
        Write-Fail "codex update returned exit $updateExit. Review the updater output."
        exit 1
    }

    $after = Get-InstalledCodex
    if ($after.Version -ge $stable.Version -and -not $after.IsPrerelease) {
        Write-Info "Update verified: $($after.Raw)"
        Write-Info 'Start a new Codex session manually when needed.'
        exit 0
    }

    Write-Warn "Updater exited successfully but PATH still reports $($after.Raw)."
    Write-Info 'Open a new terminal and run: codex --version'
    Write-Info 'Do not assume the update was applied or force-close an active session.'
    exit 5
} catch {
    Write-Fail $_.Exception.Message
    Write-Info 'No automatic fallback installation, configuration edits or session restart will occur.'
    exit 1
}
