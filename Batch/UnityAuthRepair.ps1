# Unity CLI authentication diagnostic and opt-in recovery for Windows.
# PowerShell 5.1+; designed for Unity CLI 1.2.0+.
# No credential deletion, automatic logout, license changes or CLI upgrades.
[CmdletBinding()]
param(
    [ValidateSet('Check', 'Repair')]
    [string]$Action = 'Repair',
    [string]$ProjectPath = '',
    [switch]$OpenProject
)

$ErrorActionPreference = 'Stop'

function Show-Info([string]$Message) {
    Write-Host "[INFO] $Message" -ForegroundColor Cyan
}
function Show-Warn([string]$Message) {
    Write-Host "[WARN] $Message" -ForegroundColor Yellow
}
function Show-Fail([string]$Message) {
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

function Get-AuthStatus {
    # JSON success and errors are checked together with process exit status.
    try {
        $raw = (& unity auth status --format json | Out-String)
        $code = [int]$LASTEXITCODE
        if ([string]::IsNullOrWhiteSpace($raw)) {
            return [pscustomobject]@{ Kind='Error'; Code=$code; Detail='Empty JSON output' }
        }
        $result = $raw | ConvertFrom-Json
        if ($null -eq $result -or $null -eq $result.success) {
            return [pscustomobject]@{ Kind='Error'; Code=$code; Detail='Missing success value in JSON' }
        }
        $codes = @($result.errors | ForEach-Object { $_.code } |
            Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) })
        if ($code -eq 0 -and $result.success -eq $true) {
            return [pscustomobject]@{ Kind='SignedIn'; Code=0; Detail='' }
        }
        if ($code -eq 3 -and $result.success -eq $false -and
            @($codes | Where-Object { $_ -in @('NOT_SIGNED_IN','SESSION_EXPIRED') }).Count -gt 0) {
            return [pscustomobject]@{ Kind='NeedsLogin'; Code=3; Detail=($codes -join ', ') }
        }
        return [pscustomobject]@{
            Kind='Error'; Code=$code; Detail=('Unexpected auth response: ' + ($codes -join ', '))
        }
    } catch {
        return [pscustomobject]@{ Kind='Error'; Code=1; Detail=$_.Exception.Message }
    }
}

function Show-Accounts {
    Show-Info 'Saved Unity accounts (saved entry does not mean signed in to the CLI):'
    & unity auth accounts
    if ($LASTEXITCODE -ne 0) {
        Show-Warn 'Cannot list saved Unity accounts. Switching is optional.'
    }
}

function Show-Preflight {
    # Read-only, optional on older Unity CLI versions.
    & unity preflight --help | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Show-Warn 'unity preflight is unavailable; skipping.'
        return
    }
    Show-Info 'Unity preflight: exit 0 means sections were read, not that every state is ready.'
    & unity preflight
    switch ($LASTEXITCODE) {
        0  { Show-Info 'Preflight sections read successfully. Review their results.' }
        19 { Show-Warn 'Some preflight sections were unreadable.' }
        6  { Show-Warn 'No preflight sections could be read.' }
        default { Show-Warn 'Unexpected preflight exit status. Review the output.' }
    }
}

function Validate-OpenPath {
    if (-not $OpenProject) { return $null }
    if ([string]::IsNullOrWhiteSpace($ProjectPath)) {
        throw '-OpenProject requires -ProjectPath to an existing Unity project root.'
    }
    $root = (Resolve-Path -LiteralPath $ProjectPath -ErrorAction Stop).ProviderPath
    foreach ($relative in @('Assets','Packages/manifest.json','ProjectSettings/ProjectVersion.txt')) {
        if (-not (Test-Path -LiteralPath (Join-Path $root $relative))) {
            throw "Not a Unity project root; missing $relative under $root"
        }
    }
    return $root
}

try {
    if (-not (Get-Command -Name unity -ErrorAction SilentlyContinue)) {
        Show-Fail 'Unity CLI (unity.exe) was not found on PATH.'
        exit 1
    }
    if ($Action -eq 'Check' -and $OpenProject) {
        throw '-Action Check is read-only and cannot be combined with -OpenProject.'
    }
    $openRoot = Validate-OpenPath
    Show-Info "Unity CLI authentication: $Action"
    $status = Get-AuthStatus

    if ($status.Kind -eq 'Error') {
        Show-Fail "Auth status could not be verified (exit $($status.Code)): $($status.Detail)"
        Show-Info 'Check the network, Unity authentication broker or unity doctor manually.'
        exit 1
    }

    if ($status.Kind -eq 'NeedsLogin') {
        Show-Warn "CLI session missing or expired ($($status.Detail))."
        Show-Accounts
        if ($Action -eq 'Check') {
            Show-Info 'Read-only check: no account switch or browser login was attempted.'
            Show-Preflight
            exit 3
        }

        $account = [string](Read-Host 'Stored account name for unity auth switch (Enter to skip)')
        $account = $account.Trim()
        if ($account.Length -gt 0) {
            Show-Info 'Trying a saved account; expired accounts may still need browser login.'
            & unity auth switch $account
            $switchCode = [int]$LASTEXITCODE
            if ($switchCode -eq 0) {
                $status = Get-AuthStatus
                if ($status.Kind -eq 'SignedIn') {
                    Show-Info 'Stored account is now signed in and verified.'
                } elseif ($status.Kind -eq 'Error') {
                    Show-Fail 'Account switch returned success, but auth verification failed.'
                    exit 1
                }
            } elseif ($switchCode -eq 3) {
                Show-Warn 'Stored account has no valid CLI session; use browser login.'
            } else {
                Show-Fail "Account switch failed (exit $switchCode)."
                exit 1
            }
        }

        if ($status.Kind -ne 'SignedIn') {
            $choice = [string](Read-Host 'Start Unity browser sign-in via unity auth login? [y/N]')
            if ($choice -notmatch '^(y|yes)$') {
                Show-Warn 'No browser login was attempted. Authentication is still required.'
                exit 3
            }
            & unity auth login
            if ($LASTEXITCODE -ne 0) {
                Show-Fail 'Unity browser sign-in failed or was cancelled.'
                exit 1
            }
            $status = Get-AuthStatus
            if ($status.Kind -ne 'SignedIn') {
                Show-Fail "Browser login did not produce a verified CLI session ($($status.Detail))."
                exit 1
            }
            Show-Info 'Browser sign-in succeeded; CLI session verified.'
        }
    } else {
        Show-Info 'Unity CLI is already signed in; no change is necessary.'
    }

    & unity auth status
    if ($LASTEXITCODE -ne 0) {
        Show-Fail 'Final human-readable auth status check failed.'
        exit 1
    }
    Show-Preflight

    if ($OpenProject) {
        Show-Info "Opening the explicitly requested Unity project: $openRoot"
        Push-Location -LiteralPath $openRoot
        try {
            & unity open
            $openCode = [int]$LASTEXITCODE
        } finally {
            Pop-Location
        }
        if ($openCode -ne 0) {
            Show-Fail "unity open returned $openCode; auth status remains verified."
            exit 1
        }
        Show-Info 'unity open returned success; verify the Editor actually loaded.'
    }
    Show-Info 'Unity CLI authentication check/recovery completed.'
    exit 0
} catch {
    Show-Fail $_.Exception.Message
    exit 1
}
