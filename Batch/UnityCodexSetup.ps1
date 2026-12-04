# Unity + Codex environment check and opt-in setup helper.
# PowerShell 5.1 compatible. No third-party modules required.
# Source: https://docs.unity.com/en-us/unity-cli/
[CmdletBinding()]
param(
    [ValidateSet('Menu', 'Check', 'Setup', 'Codex', 'Mcp', 'All')]
    [string]$Action = 'Menu',
    [string]$ProjectPath = '',
    [ValidateSet('stable')]
    [string]$CliChannel = 'stable'
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Console]::OutputEncoding
$script:FailedSteps = 0
$script:ProjectRoot = $null
$script:UnityAvailable = $false
$script:UnityCliRelease = $null
$script:CliUpdatePending = $false

function Write-Section([string]$Title) {
    Write-Host "`n========== $Title ==========" -ForegroundColor Cyan
}

function Write-Note([string]$Message) {
    Write-Host "[INFO] $Message"
}

function Write-Warn([string]$Message) {
    Write-Host "[WARN] $Message" -ForegroundColor Yellow
}

# Exit categories are hints only. Use the command and its error message to diagnose a failure.
function Get-UnityExitHint([int]$Code) {
    switch ($Code) {
        1  { return 'General failure or configuration write failure; inspect the command output.' }
        2  { return 'Invalid arguments, deprecated usage, or Unity CLI 1.3+ Cloud Build local field validation (data.fields); inspect the command output.' }
        4  { return 'Command-specific input/auth failure (e.g. VCS_TOKEN_REQUIRED); inspect output.' }
        6  { return 'Inspect the error: Editor connection lost, Pipeline version unsupported, or 1.2+ Automation server HTTP 5xx.' }
        7  { return 'Network unavailable, timeout or HTTP 408/429. In 1.2+, Cloud Build/Automation HTTP 5xx uses exit 6.' }
        11 { return 'Requested resource or project path was not found; check the command output.' }
        12 { return 'No Unity Editor answered; check the project, Editor and Pipeline connection.' }
        14 { return 'Operation timed out; a modal Editor dialog now typically uses exit 18. Check the actual error.' }
        17 { return 'Unity Editor unavailable; check loading, compilation and Safe Mode.' }
        18 { return 'Editor blocked by a modal dialog; review it safely before rerunning or closing.' }
        19 { return 'Unity preflight read only some sections; check partial output and individual status commands.' }
        default { return 'Check the command-specific error message.' }
    }
}

function Write-Fail([string]$Message) {
    $script:FailedSteps++
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

function Confirm-Change([string]$Question) {
    $answer = Read-Host "$Question [y/N]"
    return ($answer -match '^(y|yes)$')
}

function Confirm-PipelineChange([string]$Operation) {
    if ($script:UnityCliRelease -and $script:UnityCliRelease.Core -ge [version]'1.1.0') {
        Write-Warn 'Unity CLI 1.1.0+ also installs/updates the official unity-pipeline agent skill.'
        Write-Note 'Targets: the running AI agent and clients with existing Unity skills; edited copies are preserved.'
        Write-Note 'No --no-skill option is used. This Pipeline approval includes applicable skill changes.'
        return (Confirm-Change "Run unity pipeline $Operation for this project, including its agent skill changes?")
    }
    return (Confirm-Change "Run unity pipeline $Operation for this project?")
}

function Test-Exe([string]$Name) {
    return ($null -ne (Get-Command -Name $Name -ErrorAction SilentlyContinue))
}

function Invoke-Tool([string]$Name, [string[]]$Arguments) {
    Write-Host ("`n> " + $Name + ' ' + ($Arguments -join ' ')) -ForegroundColor DarkCyan
    try {
        & $Name @Arguments | Out-Host
        $code = $LASTEXITCODE
        if ($null -eq $code) { $code = 1 }
        if ($code -ne 0) {
            Write-Warn "$Name returned exit code $code."
            if ($Name -eq 'unity') { Write-Warn (Get-UnityExitHint ([int]$code)) }
        }
        return [int]$code
    } catch {
        Write-Warn "$Name failed: $($_.Exception.Message)"
        return 1
    }
}

function Get-UnityVersion([string]$Root) {
    $versionFile = Join-Path $Root 'ProjectSettings\ProjectVersion.txt'
    try {
        $line = Get-Content -LiteralPath $versionFile -Encoding UTF8 |
            Where-Object { $_ -match '^m_EditorVersion:\s*(.+)$' } | Select-Object -First 1
        if ($line -match '^m_EditorVersion:\s*(.+)$') { return $Matches[1].Trim() }
    } catch { }
    return 'unknown'
}

function Test-UnityProject([string]$Root) {
    if ([string]::IsNullOrWhiteSpace($Root)) { return $false }
    return (Test-Path -LiteralPath (Join-Path $Root 'Assets') -PathType Container) -and
        (Test-Path -LiteralPath (Join-Path $Root 'Packages\manifest.json') -PathType Leaf) -and
        (Test-Path -LiteralPath (Join-Path $Root 'ProjectSettings\ProjectVersion.txt') -PathType Leaf)
}

function Resolve-ProjectRoot {
    $candidates = @()
    if (-not [string]::IsNullOrWhiteSpace($ProjectPath)) {
        $candidates += $ProjectPath
    } else {
        $candidates += (Get-Location).ProviderPath
        $candidates += (Split-Path -Parent $PSScriptRoot)
    }
    foreach ($candidate in $candidates) {
        try { $full = [IO.Path]::GetFullPath($candidate) } catch { continue }
        if (Test-UnityProject $full) { return $full }
    }
    if (-not [string]::IsNullOrWhiteSpace($ProjectPath)) {
        throw "Invalid Unity project path: $ProjectPath (requires Assets, Packages/manifest.json and ProjectSettings/ProjectVersion.txt)."
    }
    return $null
}

function Get-PipelineDependency {
    if (-not $script:ProjectRoot) { return $null }
    $manifestPath = Join-Path $script:ProjectRoot 'Packages\manifest.json'
    try {
        $manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if (-not $manifest.dependencies) { throw 'Missing dependencies object.' }
        $p = $manifest.dependencies.PSObject.Properties['com.unity.pipeline']
        if ($null -eq $p) { return $null }
        return [string]$p.Value
    } catch {
        Write-Fail "Unable to read Packages/manifest.json: $($_.Exception.Message)"
        return 'INVALID_MANIFEST'
    }
}

function Get-PipelineResolvedVersion {
    if (-not $script:ProjectRoot) { return $null }
    $lockPath = Join-Path $script:ProjectRoot 'Packages\packages-lock.json'
    if (-not (Test-Path -LiteralPath $lockPath -PathType Leaf)) { return $null }
    try {
        $lock = Get-Content -LiteralPath $lockPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if (-not $lock.dependencies) { return $null }
        $p = $lock.dependencies.PSObject.Properties['com.unity.pipeline']
        if ($null -eq $p) { return $null }
        return [string]$p.Value.version
    } catch {
        Write-Warn 'Unable to read packages-lock.json. Resolve status is unknown.'
        return $null
    }
}

function Get-UnityCliRelease([string]$Version) {
    $pattern = '^v?(?<core>\d+\.\d+\.\d+)(?:-(?<prerelease>[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?$'
    if ($Version -notmatch $pattern) { return $null }

    $core = [version]$Matches['core']
    $prerelease = $Matches['prerelease']
    $channel = 'prerelease'
    if (-not $prerelease) { $channel = 'stable' }
    elseif ($prerelease -match '^beta\.') { $channel = 'beta' }
    return [pscustomobject]@{
        Version = $Version.TrimStart('v')
        Core = $core
        Channel = $channel
    }
}

function Test-Cli {
    Write-Section 'Unity CLI'
    $script:UnityAvailable = $false
    $script:UnityCliRelease = $null
    if (-not (Test-Exe 'unity')) {
        Write-Warn 'Unity CLI (unity) was not found in PATH.'
        return
    }
    try {
        $versionText = (& unity --format human --version | Out-String).Trim()
        if ($LASTEXITCODE -ne 0) { throw "Exit code $LASTEXITCODE." }
        $script:UnityCliRelease = Get-UnityCliRelease $versionText
        if (-not $script:UnityCliRelease) { throw "Unrecognized version: $versionText" }
    } catch {
        Write-Fail "Could not identify the Unity CLI version: $($_.Exception.Message)"
        return
    }
    Write-Note "Unity CLI $($script:UnityCliRelease.Version) ($($script:UnityCliRelease.Channel))"
    $code = Invoke-Tool 'unity' @('pipeline', '--help')
    if ($code -ne 0) {
        Write-Fail 'The unity command does not expose the expected Pipeline CLI. Check PATH for a conflicting executable.'
        $script:UnityAvailable = $false
        return
    }
    $script:UnityAvailable = $true
    $where = @(Get-Command -Name unity -All -ErrorAction SilentlyContinue | ForEach-Object { $_.Source } | Select-Object -Unique)
    if ($where.Count -gt 0) { Write-Note ('Resolved paths: ' + ($where -join '; ')) }
    if ($where.Count -gt 1) { Write-Warn 'Multiple unity commands found. Confirm the one that is executed.' }
}

function Refresh-ProcessPath {
    $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $user = [Environment]::GetEnvironmentVariable('Path', 'User')
    $currentParts = @($env:Path -split ';') | Where-Object { $_ }
    $seen = @{}
    foreach ($part in $currentParts) { $seen[$part.TrimEnd('\').ToLowerInvariant()] = $true }
    foreach ($part in (@($machine, $user) -join ';') -split ';') {
        if ($part -and -not $seen.ContainsKey($part.TrimEnd('\').ToLowerInvariant())) {
            $currentParts += $part
            $seen[$part.TrimEnd('\').ToLowerInvariant()] = $true
        }
    }
    $env:Path = $currentParts -join ';' 
}

function Install-UnityCli {
    Write-Section 'Install Unity CLI (missing only)'
    Write-Note 'Official Windows sources: Unity CLI PowerShell installer or winget Unity.CLI.'
    Write-Note 'Installer script URL: https://unity.com/install.ps1'
    Write-Warn 'The official installer is downloaded over HTTPS and executed locally; review the script before approving.'
    if (-not (Confirm-Change "Check the latest $CliChannel release and download the official installer for review?")) {
        Write-Note 'Skipped Unity CLI installation.'
        return
    }
    $scriptPath = Join-Path ([IO.Path]::GetTempPath()) ('unity-cli-install-' + [guid]::NewGuid().ToString('N') + '.ps1')
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $manifestUrl = 'https://public-cdn.cloud.unity3d.com/hub/prod/cli/latest.json'
        $manifest = Invoke-RestMethod -Uri $manifestUrl -UseBasicParsing -MaximumRedirection 5
        $release = Get-UnityCliRelease $manifest.version
        if (-not $release -or $release.Channel -ne 'stable') {
            Write-Fail "The stable feed did not return a stable release (reported: $($manifest.version))."
            return
        }
        Invoke-WebRequest -Uri 'https://unity.com/install.ps1' -UseBasicParsing -MaximumRedirection 5 -OutFile $scriptPath
        if (-not (Test-Path -LiteralPath $scriptPath -PathType Leaf)) { throw 'Official installer download did not produce a file.' }
        if ((Get-Item -LiteralPath $scriptPath).Length -lt 100) { throw 'Downloaded installer file is unexpectedly small.' }
        $sha256 = (Get-FileHash -LiteralPath $scriptPath -Algorithm SHA256).Hash
        Write-Note "Downloaded official installer SHA256: $sha256"
        Write-Note "Downloaded installer is at: $scriptPath"
        if (-not (Confirm-Change "Execute the downloaded script to install Unity CLI $($release.Version) (stable)?")) {
            Write-Note 'Installer execution skipped.'
            return
        }
        $oldSkipSetup = [Environment]::GetEnvironmentVariable('UNITY_CLI_SKIP_SETUP', 'Process')
        try {
            $env:UNITY_CLI_SKIP_SETUP = '1'
            # Resolve the latest stable before invoking the installer so it cannot fall back to beta.
            & $scriptPath -Target $release.Version -Channel ''
            if (-not $?) { throw "Official installer returned exit code $LASTEXITCODE." }
        } finally {
            [Environment]::SetEnvironmentVariable('UNITY_CLI_SKIP_SETUP', $oldSkipSetup, 'Process')
        }
    } catch {
        Write-Fail "CLI installation failed: $($_.Exception.Message)"
    } finally {
        Remove-Item -LiteralPath $scriptPath -ErrorAction SilentlyContinue
    }
    Refresh-ProcessPath
    Test-Cli
    if (-not $script:UnityAvailable) { Write-Warn 'Open a new terminal and run Check. PATH changes may not be visible yet.' }
    elseif ($script:UnityCliRelease.Version -ne $release.Version) {
        Write-Fail "PATH resolves to $($script:UnityCliRelease.Version), expected $($release.Version)."
        $script:UnityAvailable = $false
    }
}

function Show-UnityProject {
    Write-Section 'Unity project / Pipeline package'
    if (-not $script:ProjectRoot) { Write-Warn 'No Unity project root found. Pipeline install/upgrade is skipped.'; return }
    Write-Note "Project: $script:ProjectRoot"
    Write-Note ("Editor version: " + (Get-UnityVersion $script:ProjectRoot))
    $declared = Get-PipelineDependency
    if ($null -eq $declared) { Write-Warn 'com.unity.pipeline is not declared in Packages/manifest.json.' }
    elseif ($declared -eq 'INVALID_MANIFEST') { Write-Warn 'Manifest could not be parsed. No package changes are safe.' }
    else { Write-Note "Pipeline manifest dependency: $declared" }
    $resolved = Get-PipelineResolvedVersion
    if ($resolved) { Write-Note "Pipeline lockfile version: $resolved" }
    elseif ($declared) { Write-Warn 'Pipeline package resolution was not verified from packages-lock.json.' }
}

# Unity CLI 1.3.0+: inspect tracked skill versions without changing installed Skills.
# The JSON payload may differ by release; unknown structures must not be treated as success.
function Test-UnitySkillInventory {
    if (-not $script:UnityAvailable -or -not $script:UnityCliRelease) { return }
    if ($script:UnityCliRelease.Core -lt [version]'1.3.0') {
        [void](Invoke-Tool 'unity' @('skill', 'install', '--list'))
        return
    }

    Write-Section 'Unity Skill inventory (read-only, CLI 1.3+)'
    $raw = ''
    try {
        $raw = (& unity skill list --format json | Out-String).Trim()
        $exitCode = $LASTEXITCODE
        if ($exitCode -ne 0) { throw "unity skill list returned exit code $exitCode." }
        if (-not $raw) { throw 'The skill list returned empty output.' }
        $report = ConvertFrom-Json -InputObject $raw -ErrorAction Stop
        if ($report -isnot [array] -and $null -ne $report.success -and $report.success -ne $true) {
            $reason = @($report.errors | ForEach-Object { $_.message }) -join '; '
            throw "The Unity CLI reported an error: $reason"
        }

        $payload = $report
        if ($report -isnot [array] -and $null -ne $report.data) { $payload = $report.data }

        $skills = @()
        if ($payload -is [array]) {
            $skills = @($payload)
        } elseif ($null -ne $payload.skills) {
            $skills = @($payload.skills)
        } elseif ($null -ne $payload.items) {
            $skills = @($payload.items)
        } elseif ($null -ne $payload.installed) {
            $skills = @($payload.installed)
        } else {
            Write-Warn 'Skill list JSON shape is unknown; inspect the raw CLI output without assuming current status.'
            Write-Note 'Run: unity skill list --format json'
            return
        }

        if ($skills.Count -eq 0) {
            Write-Warn 'Unity reported no tracked Skill entries. Verify the active Codex client separately.'
            return
        }
        $retired = @('ui', 'ui-imgui', 'ui-ugui', 'ui-uitk',
            '2d-pixel-perfect', 'asset-transformer-toolkit', 'audio-setup-mixers')
        foreach ($skill in $skills) {
            if ($null -eq $skill) { continue }
            $name = [string]$skill.name
            if (-not $name) { $name = [string]$skill.id }
            if (-not $name) { $name = [string]$skill.skill }
            if (-not $name) {
                Write-Warn 'A Skill entry has no recognized name. Inspect JSON manually.'
                continue
            }
            $fields = @()
            foreach ($key in @('version', 'modified', 'current', 'behind')) {
                if ($skill.PSObject.Properties.Name -contains $key) {
                    $fields += ("{0}={1}" -f $key, $skill.$key)
                }
            }
            if ($fields.Count -eq 0) { $fields += 'version metadata unavailable' }
            Write-Note ("Skill {0}: {1}" -f $name, ($fields -join ', '))
            if ($retired -contains $name) {
                Write-Warn "Retired Skill name detected: $name. Review replacement and preserve edited copies."
            }
            if ($skill.PSObject.Properties.Name -contains 'modified' -and $skill.modified -eq $true) {
                Write-Warn "Edited Skill detected: $name. Do not overwrite or uninstall without reviewing a backup."
            }
            if ($skill.PSObject.Properties.Name -contains 'current' -and $skill.current -eq $false) {
                Write-Warn "Skill is not current: $name. Check supported replacement and dry-run."
            }
        }
        Write-Note 'This check does not install, refresh, rename, uninstall, or change any Skill.'
    } catch {
        Write-Warn "Unity Skill inventory could not be verified: $($_.Exception.Message)"
        Write-Note 'Inspect: unity skill list --help and unity skill list --format json'
    }
}

function Test-Codex {
    Write-Section 'Git / Codex / Unity Skills'
    if (Test-Exe 'git') { [void](Invoke-Tool 'git' @('--version')) }
    else { Write-Warn 'Git for Windows is not on PATH. Existing GitWorkflow Batch helpers require Git.' }
    if (Test-Exe 'codex') {
        [void](Invoke-Tool 'codex' @('--version'))
        $help = Invoke-Tool 'codex' @('plugin', '--help')
        if ($help -eq 0) { [void](Invoke-Tool 'codex' @('plugin', 'list')) }
        else { Write-Warn 'Cannot inspect Codex Plugin with this Codex CLI. VS Code extension state is separate.' }
        [void](Invoke-Tool 'codex' @('mcp', 'list'))
    } else {
        Write-Warn 'codex CLI is not on PATH; VS Code Codex extension may still be available.'
        Write-Warn 'Codex CLI is not installed automatically by this script.'
    }
    if ($script:UnityAvailable) {
        Test-UnitySkillInventory
        $help = (& unity skill refresh --help | Out-String)
        if ($LASTEXITCODE -eq 0 -and $help -match '(?m)^\s+--dry-run\b') {
            $previewCode = Invoke-Tool 'unity' @('skill', 'refresh', '--dry-run', '--format', 'json')
            if ($previewCode -ne 0) { Write-Warn 'Skill refresh preview unavailable; no refresh was performed.' }
            else { Write-Note 'Review per-Skill would-update/would-skip/would-prune statuses and conflicts manually.' }
        } else {
            Write-Note 'Skill refresh dry-run is skipped (option not detected in CLI help).'
        }
    }
}

function Test-Preflight {
    if (-not $script:UnityAvailable -or -not $script:UnityCliRelease) { return }
    if ($script:UnityCliRelease.Core -lt [version]'1.2.0') {
        Write-Note 'unity preflight is available from Unity CLI 1.2.0; skipping on this version.'
        return
    }
    Write-Section 'Account / license / Editors (read-only preflight)'
    $code = Invoke-Tool 'unity' @('preflight')
    switch ($code) {
        0  { Write-Note 'Preflight read all sections. Inspect actual account, license and Editor status; exit 0 is not readiness.' }
        19 { Write-Warn 'Some sections were unreadable. Check partial results and verify missing sections individually.' }
        6  { Write-Warn 'Preflight could not read any sections. Inspect individual status commands and the reported error.' }
        default { Write-Warn 'Preflight diagnostic was incomplete; no account or license change was made by this script.' }
    }
}

function Test-EditorConnectivity {
    if (-not $script:UnityAvailable -or -not $script:ProjectRoot) { return }
    Write-Section 'Editor connectivity (read-only)'
    $code = Invoke-Tool 'unity' @('status', '--project-path', $script:ProjectRoot, '--format', 'json')
    if ($code -ne 0) { Write-Warn 'Unity Editor may be closed, loading, awaiting input, or blocked by permissions.' }
}

function Update-UnityCli {
    Write-Section 'Latest stable Unity CLI'
    $current = $script:UnityCliRelease
    try {
        $check = Invoke-UnityCliUpdate @('--check')
        $candidate = Get-UnityCliRelease $check.latestVersion
        if ($check.currentVersion -ne $current.Version -or -not $candidate -or $candidate.Channel -ne 'stable') {
            throw 'Update check did not identify the current CLI and a stable candidate.'
        }
        if ($current.Channel -eq 'stable' -and $candidate.Core -lt $current.Core) {
            throw "The stable feed reported $($candidate.Version), older than the installed stable version."
        }
        Write-Note "Current: $($current.Version) ($($current.Channel)); latest stable: $($candidate.Version)."
        # Omitting --target lets Unity Hub keep following the current stable release.
        $update = Invoke-UnityCliUpdate @('--yes')
        $expected = Get-UnityCliRelease $update.latestVersion
        if (-not $expected -or $expected.Channel -ne 'stable') { throw 'Updater did not report a stable release.' }
        if ($update.installedVersion -and $update.installedVersion -ne $expected.Version) {
            throw "Updater reported an unexpected installed version: $($update.installedVersion)."
        }
    } catch {
        Write-Fail "Could not follow the latest stable CLI: $($_.Exception.Message)"
        $script:UnityAvailable = $current.Channel -eq 'stable'
        return
    }

    if ($update.appliesAfterExit -eq $true) { Refresh-ProcessPath }
    Test-Cli
    if ($script:UnityAvailable -and $script:UnityCliRelease.Channel -eq 'stable' -and
        $script:UnityCliRelease.Core -ge $expected.Core) {
        if ($update.installed -eq $false) {
            Write-Note "Latest stable Unity CLI $($script:UnityCliRelease.Version) is already installed."
        } else {
            Write-Note "Stable Unity CLI $($script:UnityCliRelease.Version) verified on PATH."
        }
        return
    }
    $script:UnityAvailable = $false
    if ($update.appliesAfterExit -eq $true) {
        $script:CliUpdatePending = $true
        Write-Warn "Stable CLI $($expected.Version) is pending. Close this setup, open a new terminal, and run -Action Check."
        return
    }
    Write-Fail "CLI update to stable $($expected.Version) could not be verified on PATH."
}

function Invoke-UnityCliUpdate([string[]]$Options) {
    $arguments = @('self-update', '--channel', 'stable', '--format', 'json') + $Options
    Write-Host ("`n> unity " + ($arguments -join ' ')) -ForegroundColor DarkCyan
    $json = (& unity @arguments | Out-String)
    $code = $LASTEXITCODE
    $response = $json | ConvertFrom-Json
    if ($code -ne 0 -or $response.success -ne $true -or -not $response.data) {
        $details = ($response.errors | ForEach-Object { $_.message }) -join ' '
        throw "Unity self-update returned exit code $code. $details"
    }
    foreach ($warning in $response.warnings) { Write-Warn ([string]$warning) }
    return $response.data
}

function Setup-CliAndPipeline {
    Test-Cli
    if (-not $script:UnityAvailable) {
        if (-not (Test-Exe 'unity')) { Install-UnityCli }
        else { Write-Warn 'Existing unity executable failed validation. Not installing over it automatically.' }
    } else {
        Update-UnityCli
        if (-not $script:UnityAvailable) {
            Write-Note 'Pipeline setup is deferred until the stable CLI is verified.'
            return
        }
    }
    Show-UnityProject
    if (-not $script:ProjectRoot) {
        Write-Note 'Run again with -ProjectPath "C:\Path\To\UnityProject" to manage Pipeline.'
        return
    }
    if (-not $script:UnityAvailable) { Write-Fail 'Cannot install Pipeline because Unity CLI is unavailable.'; return }
    $version = Get-UnityVersion $script:ProjectRoot
    if ($version -notmatch '^6000\.' -and $version -notmatch '^6\.') {
        Write-Warn "Unity Editor 6.x+ was not verified (ProjectVersion=$version). Pipeline changes skipped."
        return
    }
    if ($version -match '^6000\.5\.(?:0|1|2)(?:[a-z]|$)') {
        Write-Warn "Unity Editor $version cannot run Pipeline. Use 6000.5.3f1+ in a separate Editor upgrade; no --force is used."
        return
    }
    $declared = Get-PipelineDependency
    if ($declared -eq 'INVALID_MANIFEST') { return }
    $pipelineChanged = $false
    $embeddedPipeline = Join-Path $script:ProjectRoot 'Packages\com.unity.pipeline'
    if ($null -eq $declared -and (Test-Path -LiteralPath $embeddedPipeline)) {
        Write-Warn 'Found an embedded Pipeline package under Packages/com.unity.pipeline. No registry install is attempted.'
    } elseif ($null -eq $declared) {
        Write-Note 'No Pipeline package is declared in this Unity project.'
        if (Confirm-PipelineChange 'install') {
            $code = Invoke-Tool 'unity' @('pipeline', 'install', '--project-path', $script:ProjectRoot)
            if ($code -ne 0) { Write-Fail 'Pipeline installation failed. Check Unity auth login, Editor and network.' } else { $pipelineChanged = $true }
        }
    } elseif ($declared -match '^(file:|git\+|git@|ssh:|https?:|\.{1,2}[/\\]|[/\\])') {
        Write-Warn 'Pipeline dependency is not a normal registry version. Package source is preserved; no upgrade attempted.'
    } else {
        Write-Note "Pipeline is already declared as $declared."
        $code = Invoke-Tool 'unity' @('pipeline', 'list-versions', '--format', 'json')
        if ($code -ne 0) {
            Write-Warn 'Could not check official Pipeline versions. Upgrade skipped.'
        } elseif (Confirm-PipelineChange 'upgrade') {
            $code = Invoke-Tool 'unity' @('pipeline', 'upgrade', '--project-path', $script:ProjectRoot)
            if ($code -ne 0) { Write-Fail 'Pipeline upgrade failed. Existing project files were not reset.' } else { $pipelineChanged = $true }
        }
    }
    if ($pipelineChanged -and $script:UnityCliRelease -and $script:UnityCliRelease.Core -ge [version]'1.1.0') {
        Write-Note 'Reading the installed skill list after Pipeline change.'
        Test-UnitySkillInventory
        Write-Note 'Verify the installed unity-pipeline Skill in the intended Codex client.'
        Write-Note 'Restart Codex and verify recognition of the unity-pipeline skill in the intended client.'
    }
    Write-Section 'Pipeline after-check'
    $newVersion = Get-PipelineDependency
    $newResolved = Get-PipelineResolvedVersion
    Write-Note "Manifest: $newVersion / Lockfile: $newResolved"
    if ($script:UnityAvailable) {
        Write-Note 'Open the target Unity Editor to complete import, compilation and connectivity validation.'
        Test-EditorConnectivity
    }
}

function Setup-Codex {
    Write-Section 'Official Unity Codex Plugin + Skills (opt-in)'
    if (-not $script:UnityAvailable) { Write-Warn 'Unity CLI unavailable. Codex setup skipped.'; return }
    if (-not (Test-Exe 'codex')) {
        Write-Warn 'codex CLI is unavailable. VS Code extension may exist, but cannot be validated by this script.'
        Write-Warn 'No alternate Codex installation is attempted. Set up Codex CLI first if necessary.'
        return
    }
    $code = Invoke-Tool 'unity' @('setup', 'codex', '--dry-run')
    if ($code -ne 0) { Write-Warn 'Codex setup preview failed; no changes were made.'; return }
    if (-not (Confirm-Change 'Install or update official Unity Codex Plugin + Skill configuration?')) {
        Write-Note 'Codex configuration unchanged.'; return
    }
    $code = Invoke-Tool 'unity' @('setup', 'codex')
    if ($code -ne 0) { Write-Fail 'Unity Codex setup failed.'; return }
    Write-Note 'Start a fresh Codex session and verify Plugin and Skill recognition in the actual client.'
    Test-Codex
}

function Setup-Mcp {
    Write-Section 'Unity MCP for Codex (opt-in)'
    if (-not $script:UnityAvailable) { Write-Warn 'Unity CLI unavailable. MCP configuration skipped.'; return }
    if (-not (Test-Exe 'codex')) { Write-Warn 'codex CLI unavailable; MCP configuration skipped.'; return }
    [void](Invoke-Tool 'codex' @('mcp', 'list'))
    $code = Invoke-Tool 'unity' @('mcp', 'configure', 'codex', '--dry-run')
    if ($code -ne 0) { Write-Warn 'MCP configuration preview failed; no changes were made.'; return }
    Write-Warn 'MCP setup may modify Codex settings and tool/network permissions.'
    Write-Note 'If the preview adds --tool-groups, compare the new tool names with your Codex allow list before applying.'
    if (-not (Confirm-Change 'Apply official Codex MCP configuration now?')) { Write-Note 'MCP configuration unchanged.'; return }
    $code = Invoke-Tool 'unity' @('mcp', 'configure', 'codex')
    if ($code -ne 0) { Write-Fail 'MCP configuration failed.'; return }
    [void](Invoke-Tool 'codex' @('mcp', 'list'))
    Write-Note 'Restart the actual Codex client and test a read-only Unity MCP call.'
}

try {
    if ($PSVersionTable.PSVersion.Major -lt 5) { throw 'PowerShell 5.1 or later is required.' }
    $script:ProjectRoot = Resolve-ProjectRoot
    Write-Host 'Unity + Codex Setup (Windows)' -ForegroundColor Green
    Write-Note 'No Git operations, Unity Editor installs, or permission bypasses are performed.'
    if ($Action -eq 'Menu') {
        Write-Host "`n1. Check only (no changes)"
        Write-Host '2. Install/update the latest stable Unity CLI and current-project Pipeline'
        Write-Host '3. Configure official Unity Codex Plugin + Skills (approval required)'
        Write-Host '4. Configure Unity MCP for Codex (approval required)'
        Write-Host '5. All steps (includes updating the CLI to the latest stable)'
        $choice = Read-Host 'Choose 1-5 (anything else exits)'
        switch ($choice) {
            '1' { $Action = 'Check' }
            '2' { $Action = 'Setup' }
            '3' { $Action = 'Codex' }
            '4' { $Action = 'Mcp' }
            '5' { $Action = 'All' }
            default { exit 0 }
        }
    }
    if ($Action -in @('Setup', 'All') -and (-not $script:ProjectRoot) -and [string]::IsNullOrWhiteSpace($ProjectPath)) {
        Write-Note 'This folder is not a Unity project root; Pipeline operations need an explicit project.'
        $entered = Read-Host 'Unity project path (blank to skip Pipeline)'
        if (-not [string]::IsNullOrWhiteSpace($entered)) {
            $ProjectPath = $entered.Trim('"')
            $script:ProjectRoot = Resolve-ProjectRoot
        }
    }
    if ($Action -eq 'Check') {
        Test-Cli
        Test-Preflight
        Show-UnityProject
        Test-Codex
        Test-EditorConnectivity
    } elseif ($Action -eq 'Setup') {
        Setup-CliAndPipeline
        Test-Preflight
    } elseif ($Action -eq 'Codex') {
        Test-Cli
        Setup-Codex
    } elseif ($Action -eq 'Mcp') {
        Test-Cli
        Setup-Mcp
    } elseif ($Action -eq 'All') {
        Setup-CliAndPipeline
        Test-Preflight
        Setup-Codex
        Setup-Mcp
    }
    Write-Section 'Final result'
    if ($script:FailedSteps -gt 0) {
        Write-Host "[ERROR] $script:FailedSteps step(s) had failures. Review logs above." -ForegroundColor Red
        exit 1
    }
    if ($script:CliUpdatePending) { Write-Note "CLI update pending. Run -Action $Action again after verifying the stable version." }
    else { Write-Note 'Finished. Skipped/unverified steps are not considered installed.' }
    exit 0
} catch {
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
