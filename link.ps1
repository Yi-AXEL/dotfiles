#requires -version 5.1
<#
    Dotfiles linker for this machine.

    Default run is a dry run. Use -Apply to change anything.
    The AGENTS.md entry needs a file symlink, which requires admin:
    run with -Apply -Elevate and the script re-launches itself elevated.

    Exit codes: 0 = everything is linked/copied as expected, 1 = something is off.
#>
[CmdletBinding()]
param(
    [switch]$Apply,
    [switch]$Elevate
)

$ErrorActionPreference = 'Stop'

$Repo       = Split-Path -Parent $PSCommandPath
$UserHome   = $env:USERPROFILE
$BackupRoot = 'D:\Code\_backups\dotfiles'
$Stamp      = Get-Date -Format 'yyyyMMdd-HHmmss'

function Test-Admin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    (New-Object Security.Principal.WindowsPrincipal($id)).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator)
}

if ($Elevate -and -not (Test-Admin)) {
    Write-Host '[ELEVATE] re-launching elevated ...'
    $argLine = '-NoProfile -ExecutionPolicy Bypass -File "{0}" -Apply' -f $PSCommandPath
    $p = Start-Process -FilePath 'powershell.exe' -ArgumentList $argLine -Verb RunAs -Wait -PassThru
    exit $p.ExitCode
}

function Normalize([string]$path) {
    [IO.Path]::GetFullPath($path).TrimEnd('\', '/').ToLowerInvariant()
}

function Save-Target([string]$path, [string]$label) {
    $dir = Join-Path (Join-Path $BackupRoot $Stamp) $label
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    Move-Item -LiteralPath $path -Destination (Join-Path $dir (Split-Path $path -Leaf))
}

$Links = @(
    @{ Kind = 'junction'; Name = 'profile pwsh7'; Source = (Join-Path $Repo 'powershell\7');
       Target = (Join-Path $UserHome 'Documents\PowerShell') }
    @{ Kind = 'junction'; Name = 'profile ps51';  Source = (Join-Path $Repo 'powershell\5.1');
       Target = (Join-Path $UserHome 'Documents\WindowsPowerShell') }
    @{ Kind = 'symlink';  Name = 'AGENTS.md';     Source = (Join-Path $Repo 'dsh\AGENTS.md');
       Target = (Join-Path $UserHome '.dsh\AGENTS.md') }
)

$Copies = @(
    @{ Name = 'wt settings'; Source = (Join-Path $Repo 'windows-terminal\settings.json');
       Target = (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json') }
)

function Get-LinkState($item) {
    $t = $item.Target
    if (-not (Test-Path -LiteralPath $t)) { return 'MISS' }
    $entry = Get-Item -LiteralPath $t -Force
    if (-not $entry.LinkType) { return 'REAL' }
    $actual = @($entry.Target)[0]
    if ((Normalize $actual) -ne (Normalize $item.Source)) { return 'DRIFT' }
    if ($item.Kind -eq 'symlink' -and $entry.LinkType -ne 'SymbolicLink') { return 'DRIFT' }
    if (-not (Test-Path -LiteralPath $item.Source)) { return 'BROKEN' }
    return 'OK'
}

function New-Link($item) {
    $flag = if ($item.Kind -eq 'junction') { '/J' } else { '' }
    $out = & cmd.exe /c mklink $flag "`"$($item.Target)`"" "`"$($item.Source)`"" 2>&1
    if ($LASTEXITCODE -ne 0) { throw ($out -join ' ') }
}

$problems = @()

foreach ($item in $Links) {
    $state = Get-LinkState $item
    if ($state -eq 'OK') {
        Write-Host ("[OK]   {0,-14} -> {1}" -f $item.Name, $item.Target)
        continue
    }
    $problems += $item.Name
    Write-Host ("[{0}] {1,-14} {2} -> {3}" -f $state, $item.Name, $item.Target, $item.Source)
    if (-not $Apply) { continue }
    try {
        if ($state -eq 'REAL') { Save-Target $item.Target $item.Name }
        elseif ($state -eq 'DRIFT') {
            if ((Get-Item -LiteralPath $item.Target -Force).LinkType) {
                Remove-Item -LiteralPath $item.Target -Force
            } else { Save-Target $item.Target $item.Name }
        }
        New-Link $item
        if ((Get-LinkState $item) -ne 'OK') { throw 'link did not verify after creation' }
        Write-Host ("[FIXED] {0}" -f $item.Name)
        $problems = $problems | Where-Object { $_ -ne $item.Name }
    } catch {
        Write-Host ("[FAIL] {0}: {1}" -f $item.Name, $_.Exception.Message)
        if ($item.Kind -eq 'symlink' -and -not (Test-Admin)) {
            Write-Host '       hint: re-run with -Apply -Elevate (file symlink needs admin)'
        }
    }
}

foreach ($item in $Copies) {
    if (-not (Test-Path -LiteralPath $item.Target)) { $state = 'MISS' }
    elseif ((Get-FileHash -LiteralPath $item.Source).Hash -eq (Get-FileHash -LiteralPath $item.Target).Hash) { $state = 'OK' }
    else { $state = 'DRIFT' }
    if ($state -eq 'OK') {
        Write-Host ("[OK]   {0,-14} -> {1}" -f $item.Name, $item.Target)
        continue
    }
    $problems += $item.Name
    Write-Host ("[{0}] {1,-14} {2} -> {3}" -f $state, $item.Name, $item.Target, $item.Source)
    if (-not $Apply) { continue }
    try {
        if ($state -eq 'DRIFT') { Save-Target $item.Target $item.Name }
        Copy-Item -LiteralPath $item.Source -Destination $item.Target -Force
        Write-Host ("[FIXED] {0}" -f $item.Name)
        $problems = $problems | Where-Object { $_ -ne $item.Name }
    } catch {
        Write-Host ("[FAIL] {0}: {1}" -f $item.Name, $_.Exception.Message)
    }
}

if ($problems.Count -eq 0) {
    Write-Host 'All dotfiles are wired correctly.'
    exit 0
}
Write-Host ("Pending: {0}" -f ($problems -join ', '))
if (-not $Apply) { Write-Host 'Dry run only. Re-run with -Apply to fix.' }
exit 1
