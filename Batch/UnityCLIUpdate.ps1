# Check or explicitly update Unity CLI to the latest official stable version.
# Windows PowerShell 5.1+, no additional dependencies except an installed Unity CLI.
# Only the CLI binary is in scope. No Editor, Hub, Pipeline, Plugin, Skill, MCP or Git changes.
[CmdletBinding()]
param(
    [ValidateSet('Check', 'Update')]
    [string]$Action = 'Check'
)

$ErrorActionPreference = 'Stop'
$script:UnityExe = $null

function Write-Info([string]$Message) { Write-Host "[INFO] $Message" -ForegroundColor Cyan }
function Write-Warn([string]$Message) { Write-Host "[WARN] $Message" -ForegroundColor Yellow }
function Write-Fail([string]$Message) { Write-Host "[ERROR] $Message" -ForegroundColor Red }

function Parse-Release([string]$Value) {
    $match = [regex]::Match($Value.Trim(), '^v?(?<core>\d+\.\d+\.\d+)(?<suffix>-[0-9A-Za-z.-]+)?$')
    if (-not $match.Success) {
        throw "Unrecognized Unity CLI version: '$Value'"
    }
    return [pscustomobject]@{
        Value = $Value.Trim().TrimStart('v')
        Core = [version]$match.Groups['core'].Value
        IsPreview = $match.Groups['suffix'].Success
    }
}

function Get-UnityCli {
    $commands = @(Get-Command unity -All -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandType -in @('Application', 'ExternalScript') })
    if ($commands.Count -eq 0) {
        throw 'Unity CLI was not found on PATH. Install it first using official Unity instructions.'
    }
    $paths = @($commands | ForEach-Object { [string]$_.Source } | Sort-Object -Unique)
    Write-Info 'Unity CLI candidates on PATH:'
    foreach ($path in $paths) { Write-Host "  $path" }
    if ($paths.Count -ne 1) {
        throw 'Multiple distinct unity commands found. Resolve PATH ambiguity before updating.'
    }
    $script:UnityExe = $paths[0]
    Write-Info "Selected: $script:UnityExe"
}

function Invoke-UnityJson([string[]]$Arguments) {
    Write-Info ("Running: unity " + ($Arguments -join ' '))
    $raw = (& $script:UnityExe @Arguments | Out-String).Trim()
    $exitCode = $LASTEXITCODE
    if ([string]::IsNullOrWhiteSpace($raw)) {
        throw "Unity CLI returned no JSON output (exit $exitCode)."
    }
    try {
        $report = $raw | ConvertFrom-Json -ErrorAction Stop
    } catch {
        throw "Unity CLI returned invalid JSON (exit $exitCode): $raw"
    }
    if ($exitCode -ne 0 -or $report.success -ne $true -or $null -eq $report.data) {
        $details = @($report.errors | ForEach-Object {
            if ($_.code) { "$($_.code): $($_.message)" } else { [string]$_.message }
        }) -join ' | '
        throw "Unity CLI failed (exit $exitCode). $details"
    }
    foreach ($warning in @($report.warnings)) {
        if ($null -ne $warning) { Write-Warn ([string]$warning) }
    }
    return $report.data
}

function Get-Installed {
    $data = Invoke-UnityJson -Arguments @('version', '--format', 'json')
    if ([string]::IsNullOrWhiteSpace([string]$data.version)) {
        throw 'Unity version report does not include data.version.'
    }
    $release = Parse-Release ([string]$data.version)
    $channel = ([string]$data.channel).ToLowerInvariant()
    if ($channel -notin @('stable', 'beta')) {
        throw "Unknown installed Unity CLI release channel: '$channel'"
    }
    Write-Info "Installed: $($release.Value) (channel $channel)"
    return [pscustomobject]@{ Release = $release; Channel = $channel }
}

try {
    Write-Info "Unity CLI maintenance action: $Action"
    Get-UnityCli
    $installed = Get-Installed
    $check = Invoke-UnityJson -Arguments @('self-update', '--check', '--channel', 'stable', '--format', 'json')
    $candidateString = [string]$check.latestVersion
    if ([string]::IsNullOrWhiteSpace($candidateString)) {
        throw 'Unity self-update check did not provide data.latestVersion.'
    }
    if ([string]$check.currentVersion -ne $installed.Release.Value) {
        throw "Version mismatch: version reports $($installed.Release.Value), update check reports $($check.currentVersion)."
    }
    $candidate = Parse-Release $candidateString
    if ($candidate.IsPreview) {
        throw "Stable update check returned a preview release: $candidateString"
    }
    Write-Info "Latest official stable: $($candidate.Value)"

    if ($installed.Release.Core -gt $candidate.Core) {
        Write-Warn 'Installed version is newer than the latest stable. No automatic downgrade.'
        exit 4
    }
    $needsUpdate = ($installed.Release.Core -lt $candidate.Core) -or
        $installed.Release.IsPreview -or ($installed.Channel -ne 'stable')

    if (-not $needsUpdate) {
        Write-Info 'Already running the latest stable Unity CLI.'
        Write-Info 'No file or project was modified.'
        exit 0
    }

    Write-Warn "Available: $($installed.Release.Value) -> $($candidate.Value) (stable)"
    if ($Action -eq 'Check') {
        Write-Info 'Read-only check completed; no update was installed.'
        Write-Info 'Run UnityCLIUpdate.bat -Action Update to approve the installation.'
        exit 2
    }

    Write-Warn 'This changes the Unity CLI installation. Editor, Hub, Pipeline and plugins are not targeted.'
    Write-Warn 'Finish relevant Unity CLI operations and review the release notes before proceeding.'
    $answer = [string](Read-Host 'Run official Unity CLI stable self-update now? [y/N]')
    if ($answer -notmatch '^(?i:y|yes)$') {
        Write-Warn 'Cancelled by user. No update installed.'
        exit 4
    }

    # Another read-only check limits the time-of-check / time-of-use gap.
    $recheck = Invoke-UnityJson -Arguments @('self-update', '--check', '--channel', 'stable', '--format', 'json')
    if ([string]$recheck.latestVersion -ne $candidateString -or
        [string]$recheck.currentVersion -ne $installed.Release.Value) {
        Write-Warn 'The installed/latest version changed while prompting. Update cancelled; run Check again.'
        exit 4
    }

    $result = Invoke-UnityJson -Arguments @('self-update', '--channel', 'stable', '--yes', '--format', 'json')
    if ($result.latestVersion) {
        $appliedCandidate = Parse-Release ([string]$result.latestVersion)
        if ($appliedCandidate.IsPreview) { throw 'Updater reported a preview version on stable channel.' }
        if ($appliedCandidate.Core -lt $candidate.Core) {
            throw "Updater target $($appliedCandidate.Value) is older than the checked release $($candidate.Value)."
        }
        $candidate = $appliedCandidate
    }

    if ($result.installedVersion) {
        Write-Info "Updater reports installedVersion: $($result.installedVersion)"
    }
    if ($result.appliesAfterExit -eq $true) {
        Write-Warn 'The update applies after the updater exits. Open a new terminal and rerun Check.'
        exit 5
    }

    try {
        $after = Get-Installed
        if ($after.Channel -eq 'stable' -and -not $after.Release.IsPreview -and
            $after.Release.Core -ge $candidate.Core) {
            Write-Info "SUCCESS: Unity CLI $($after.Release.Value) stable verified."
            Write-Info 'No Editor, project, Pipeline, plugin, Skill or Git operation was invoked by this script.'
            exit 0
        }
        Write-Warn "Updater completed but active PATH still points to $($after.Release.Value) ($($after.Channel))."
        Write-Warn 'Open a new terminal and run UnityCLIUpdate.bat -Action Check.'
        exit 5
    } catch {
        Write-Warn "Cannot immediately verify installed version: $($_.Exception.Message)"
        Write-Warn 'Open a new terminal and run UnityCLIUpdate.bat -Action Check.'
        exit 5
    }
} catch {
    Write-Fail $_.Exception.Message
    Write-Info 'No fallback installer, elevation, Editor update, Git operation or forced process restart was attempted.'
    exit 1
}
