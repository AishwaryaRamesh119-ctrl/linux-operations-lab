param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('web01', 'web02')]
    [string]$Server,

    [Parameter(Mandatory=$true)]
    [ValidatePattern('^[A-Za-z0-9][A-Za-z0-9._-]*\.tar\.gz$')]
    [string]$ExportName,

    [Parameter(Mandatory=$true)]
    [ValidatePattern('^[A-Fa-f0-9]{64}$')]
    [string]$ExpectedHash,

    [string]$DestinationRoot = 'D:\LinuxLab\Backups'
)

$ErrorActionPreference = 'Stop'
$null = Get-Command scp -ErrorAction Stop

$sshPort = if ($Server -eq 'web01') { 2222 } else { 2223 }
$folder = Join-Path $DestinationRoot $Server
$null = New-Item -ItemType Directory -Force -Path $folder
$destination = Join-Path $folder $ExportName

if (Test-Path -LiteralPath $destination) {
    $existingHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $destination).Hash
    if ($existingHash -eq $ExpectedHash) {
        Write-Host "PASS: Verified copy already exists: $destination"
        return
    }
    throw "Existing file has a different checksum. Left unchanged: $destination"
}

$temporary = Join-Path $folder ([guid]::NewGuid().ToString('N') + '.partial')
$remote = "aramesh@127.0.0.1:/home/aramesh/backup-export/$ExportName"

try {
    & scp -P $sshPort $remote $temporary
    if ($LASTEXITCODE -ne 0) {
        throw "SCP transfer failed for $Server."
    }

    $downloadHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $temporary).Hash
    if ($downloadHash -ne $ExpectedHash) {
        throw "Checksum mismatch for $Server. Download rejected."
    }

    Move-Item -LiteralPath $temporary -Destination $destination
    Write-Host "PASS: Download verified and saved: $destination"
}
finally {
    if (Test-Path -LiteralPath $temporary) {
        Remove-Item -LiteralPath $temporary
    }
}

