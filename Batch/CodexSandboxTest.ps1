[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$WorkspaceRoot
)

$ErrorActionPreference = 'Stop'
$expected = 'Codex workspace PowerShell write test'
$probePath = $null
$createdByTest = $false
$writeVerified = $false
$readVerified = $false
$deleteVerified = $false
$failed = $false

function Show-Failure {
    param([System.Management.Automation.ErrorRecord]$ErrorRecord)
    Write-Host ('[ERROR] {0}' -f $ErrorRecord.Exception.Message)
    Write-Host ('[ERROR TYPE] {0}' -f $ErrorRecord.Exception.GetType().FullName)
    Write-Host ('[ERROR ID] {0}' -f $ErrorRecord.FullyQualifiedErrorId)
    if ($ErrorRecord.InvocationInfo -and $ErrorRecord.InvocationInfo.PositionMessage) {
        Write-Host ('[ERROR LOCATION] {0}' -f $ErrorRecord.InvocationInfo.PositionMessage.Trim())
    }
}

try {
    Write-Host ('[POWERSHELL] {0}' -f $PSVersionTable.PSVersion.ToString())
    Write-Host ('[CURRENT DIR] {0}' -f (Get-Location).Path)

    $resolvedRoot = (Resolve-Path -LiteralPath $WorkspaceRoot -ErrorAction Stop).ProviderPath
    if (-not (Test-Path -LiteralPath $resolvedRoot -PathType Container -ErrorAction Stop)) {
        throw ('Workspace path is not a directory: {0}' -f $resolvedRoot)
    }

    $probePath = Join-Path -Path $resolvedRoot -ChildPath 'CodexShellTest.tmp'
    Write-Host ('[WORKSPACE ROOT] {0}' -f $resolvedRoot)
    Write-Host ('[PROBE FILE] {0}' -f $probePath)
    Write-Host '[NOTICE] No elevation, approval prompt, sandbox override, or fallback editor is used.'

    if (Test-Path -LiteralPath $probePath -ErrorAction Stop) {
        throw ('The probe file already exists. It will not be overwritten or deleted: {0}' -f $probePath)
    }

    $null = New-Item -Path $probePath -ItemType File -ErrorAction Stop
    $createdByTest = $true
    Set-Content -LiteralPath $probePath -Value $expected -Encoding Ascii -NoNewline -ErrorAction Stop
    Write-Host '[WRITE] Created the file using PowerShell.'

    $actual = Get-Content -LiteralPath $probePath -Raw -Encoding Ascii -ErrorAction Stop
    if ($actual -cne $expected) {
        throw ('Read-back mismatch. Expected: {0}; actual: {1}' -f $expected, $actual)
    }
    $writeVerified = $true
    $readVerified = $true
    Write-Host ('[READ] Verified exact content: {0}' -f $actual)
}
catch {
    $failed = $true
    Show-Failure -ErrorRecord $_
}
finally {
    if ($createdByTest -and $null -ne $probePath) {
        try {
            Remove-Item -LiteralPath $probePath -Force -ErrorAction Stop
            if (Test-Path -LiteralPath $probePath -ErrorAction Stop) {
                throw ('Probe file still exists after cleanup: {0}' -f $probePath)
            }
            $deleteVerified = $true
            Write-Host ('[DELETE] Confirmed test file is absent: {0}' -f $probePath)
        }
        catch {
            $failed = $true
            Write-Host '[DELETE FAIL] Could not safely complete cleanup.'
            Show-Failure -ErrorRecord $_
        }
    }
    else {
        Write-Host '[DELETE] Skipped (this run did not create a probe file).'
    }
}

if (-not $failed -and $writeVerified -and $readVerified -and $deleteVerified) {
    Write-Host '[RESULT] SUCCESS - PowerShell write/read/delete and cleanup verified.'
    Write-Host '[NOTE] This confirms only the file-operation test in the current execution context.'
    Write-Host '[NOTE] Codex approval policy and sandbox mode are not independently verifiable by this script.'
    exit 0
}
Write-Host '[RESULT] FAILURE - Inspect the error messages above.'
Write-Host '[NOTE] No other file-editing tool was used as a fallback.'
exit 1
