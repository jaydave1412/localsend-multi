#!/usr/bin/env pwsh
#
# localsend - run localsend-cli's normal receiving UI for one folder.
# Works with Windows PowerShell 5.1 and PowerShell 7+.

$ErrorActionPreference = "Stop"
$prog = $MyInvocation.MyCommand.Name
if ([string]::IsNullOrEmpty($prog)) { $prog = "localsend.ps1" }

function Show-Usage {
    param([switch]$ToError)

    $lines = @(
        "Usage: $prog receive [--alias <name>] <folder>"
        ""
        "Starts localsend-cli with incoming files saved to <folder>."
        ""
        "Options:"
        "  --alias <name>  Device name shown to other devices"
        "                  (default: `$LOCALSEND_ALIAS, else Jay's MacBook)"
        "  -h, --help      Show this help"
        ""
        "Example:"
        "  localsend receive ~/Desktop/personal"
    )

    foreach ($line in $lines) {
        if ($ToError) {
            [Console]::Error.WriteLine($line)
        }
        else {
            Write-Output $line
        }
    }
}

function Fail-Usage {
    param([string]$Message)

    [Console]::Error.WriteLine("${prog}: $Message")
    Show-Usage -ToError
    exit 64
}

$tokens = @()
foreach ($arg in $args) { $tokens += [string]$arg }

if ($tokens.Count -eq 0) {
    Show-Usage -ToError
    exit 64
}

if ($tokens[0] -eq "-h" -or $tokens[0] -eq "--help") {
    Show-Usage
    exit 0
}

if ($tokens[0] -ne "receive") {
    [Console]::Error.WriteLine("${prog}: unknown command: $($tokens[0])")
    Show-Usage -ToError
    exit 64
}

$positional = New-Object System.Collections.Generic.List[string]
$aliasValue = $null
$aliasSet = $false
$i = 1

while ($i -lt $tokens.Count) {
    $token = $tokens[$i]

    if ($token -eq "--alias") {
        if ($i + 1 -ge $tokens.Count) {
            Fail-Usage "--alias requires a value"
        }
        $aliasValue = $tokens[$i + 1]
        $aliasSet = $true
        $i += 2
        continue
    }

    if ($token.StartsWith("--alias=")) {
        $aliasValue = $token.Substring(8)
        $aliasSet = $true
        $i += 1
        continue
    }

    if ($token -eq "-h" -or $token -eq "--help") {
        Show-Usage
        exit 0
    }

    if ($token -eq "--") {
        $i += 1
        while ($i -lt $tokens.Count) {
            $positional.Add($tokens[$i])
            $i += 1
        }
        break
    }

    if ($token.StartsWith("-")) {
        Fail-Usage "unknown option: $token"
    }

    $positional.Add($token)
    $i += 1
}

if ($positional.Count -eq 0) {
    Fail-Usage "missing folder"
}
if ($positional.Count -gt 1) {
    Fail-Usage "expected one folder, got $($positional.Count)"
}

$folder = $positional[0]

# PowerShell cmdlets expand ~, but expand it here too so the behavior does not
# depend on how the script was invoked.
if ($folder -eq "~") {
    $folder = $HOME
}
elseif ($folder.StartsWith("~/") -or $folder.StartsWith("~\")) {
    $folder = Join-Path $HOME $folder.Substring(2)
}

try {
    $item = Get-Item -LiteralPath $folder -Force -ErrorAction Stop
}
catch {
    [Console]::Error.WriteLine("${prog}: not a directory: $folder")
    exit 66
}

if (-not $item.PSIsContainer) {
    [Console]::Error.WriteLine("${prog}: not a directory: $folder")
    exit 66
}

$resolved = $item.FullName
$probe = Join-Path $resolved (".localsend-write-test-" + [Guid]::NewGuid().ToString("N"))
$writable = $true

try {
    $stream = [System.IO.File]::Open(
        $probe,
        [System.IO.FileMode]::CreateNew,
        [System.IO.FileAccess]::Write,
        [System.IO.FileShare]::None
    )
    $stream.Dispose()
}
catch {
    $writable = $false
}
finally {
    if (Test-Path -LiteralPath $probe) {
        Remove-Item -LiteralPath $probe -Force -ErrorAction SilentlyContinue
    }
}

if (-not $writable) {
    [Console]::Error.WriteLine("${prog}: directory is not writable: $resolved")
    exit 66
}

if ($aliasSet) {
    if ([string]::IsNullOrEmpty($aliasValue)) {
        Fail-Usage "--alias must not be empty"
    }
    $env:LOCALSEND_ALIAS = $aliasValue
}
elseif ([string]::IsNullOrEmpty($env:LOCALSEND_ALIAS)) {
    $env:LOCALSEND_ALIAS = "Jay's MacBook"
}

$env:LOCALSEND_DESTINATION = $resolved

$cli = Get-Command localsend-cli -CommandType Application -ErrorAction SilentlyContinue |
    Select-Object -First 1

if ($null -eq $cli) {
    [Console]::Error.WriteLine("${prog}: localsend-cli was not found in PATH")
    [Console]::Error.WriteLine("Install it with: winget install --id LocalSend.LocalSend.CLI -e")
    exit 127
}

& $cli.Path
exit $LASTEXITCODE
