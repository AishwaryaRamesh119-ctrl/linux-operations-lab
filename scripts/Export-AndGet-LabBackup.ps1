param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('web01', 'web02')]
    [string]$Server,

    [string]$DestinationRoot = 'D:\LinuxLab\Backups'
)

$ErrorActionPreference = 'Stop'
$null = Get-Command ssh -ErrorAction Stop
$downloader = Join-Path $PSScriptRoot 'Get-LabBackup.ps1'

if (-not (Test-Path -LiteralPath $downloader -PathType Leaf)) {
    throw "Download script not found: $downloader"
}

$sshPort = if ($Server -eq 'web01') { 2222 } else { 2223 }

Write-Host "Preparing an export on $Server."
Write-Host 'Enter the Linux login password and sudo password when prompted.'

# The newline makes the sudo prompt visible through Tee-Object.
$remoteCommand = "sudo -p '[sudo] Enter Linux password (input hidden):`n' /usr/local/sbin/export-backup"

$exportOutput = @()
& ssh -t -p $sshPort "aramesh@127.0.0.1" $remoteCommand |
    Tee-Object -Variable exportOutput

$sshResult = $LASTEXITCODE
if ($sshResult -ne 0) {
    throw "Remote export failed with SSH exit code $sshResult. Download not started."
}

$lines = @($exportOutput | ForEach-Object { "$_".Trim() })
$serverLines = @($lines | Where-Object { $_ -cmatch '^Server: ' })
$nameLines = @($lines | Where-Object { $_ -cmatch '^ExportName: ' })
$hashLines = @($lines | Where-Object { $_ -cmatch '^SHA256: ' })

if ($serverLines.Count -ne 1 -or
    $nameLines.Count -ne 1 -or
    $hashLines.Count -ne 1) {
    throw 'Export metadata is missing or ambiguous. Download not started.'
}

$reportedServer = $serverLines[0].Substring(8).Trim()
$exportName = $nameLines[0].Substring(12).Trim()
$expectedHash = $hashLines[0].Substring(8).Trim()

if ($reportedServer -cne $Server) {
    throw "Server mismatch: expected $Server, received $reportedServer."
}

if ($exportName -cnotmatch '^[A-Za-z0-9][A-Za-z0-9._-]*\.tar\.gz$') {
    throw 'Invalid export filename. Download not started.'
}

if (-not $exportName.StartsWith("$Server-")) {
    throw 'Export filename does not match the selected server.'
}

if ($expectedHash -notmatch '^[A-Fa-f0-9]{64}$') {
    throw 'Invalid SHA-256 value. Download not started.'
}

if ($lines -cnotcontains 'PASS: Export copy matches the original archive.') {
    throw 'Export verification message was missing. Download not started.'
}

Write-Host "Downloading the verified export from $Server."

& $downloader `
    -Server $Server `
    -ExportName $exportName `
    -ExpectedHash $expectedHash `
    -DestinationRoot $DestinationRoot
