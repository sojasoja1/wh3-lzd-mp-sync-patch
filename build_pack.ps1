param(
    [string]$SourceDir = (Join-Path $PSScriptRoot "src"),
    [string]$OutputPack = (Join-Path $PSScriptRoot "dist\zzz_lzd_mp_sync_patch.pack")
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $SourceDir)) {
    throw "Source directory not found: $SourceDir"
}

$outDir = Split-Path $OutputPack -Parent
if (-not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}

$resolvedSrc = (Resolve-Path $SourceDir).Path.TrimEnd('\')
$files = Get-ChildItem -Path $resolvedSrc -File -Recurse | Sort-Object FullName

if ($files.Count -eq 0) {
    throw "No files found under $resolvedSrc"
}

# Build file entries (sorted deterministically for reproducible packs)
$entries = New-Object System.Collections.Generic.List[object]
$indexBytesStream = New-Object System.IO.MemoryStream
$indexWriter = New-Object System.IO.BinaryWriter($indexBytesStream)

foreach ($f in $files) {
    $relPath = $f.FullName.Substring($resolvedSrc.Length + 1).Replace('/', '\')
    $data = [System.IO.File]::ReadAllBytes($f.FullName)
    $pathBytes = [System.Text.Encoding]::UTF8.GetBytes($relPath)

    $indexWriter.Write([uint32]$data.Length)
    $indexWriter.Write([byte]0) # 0 = uncompressed
    $indexWriter.Write($pathBytes)
    $indexWriter.Write([byte]0) # null terminator

    $entries.Add([PSCustomObject]@{
        Path = $relPath
        Data = $data
    })
}

$indexWriter.Flush()
$indexBytes = $indexBytesStream.ToArray()
$indexWriter.Close()
$indexBytesStream.Close()

# Write PFH5 Mod pack
$fs = [System.IO.File]::Create($OutputPack)
$bw = New-Object System.IO.BinaryWriter($fs)

# Header (28 bytes)
$bw.Write([System.Text.Encoding]::ASCII.GetBytes("PFH5"))
$bw.Write([uint32]3)                        # Pack type: 3 = Mod
$bw.Write([uint32]0)                        # Dependency count
$bw.Write([uint32]0)                        # Dependency index size
$bw.Write([uint32]$entries.Count)           # File count
$bw.Write([uint32]$indexBytes.Length)       # File index size
$unixTime = [uint32][DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$bw.Write($unixTime)                        # Timestamp

# File index
$bw.Write($indexBytes)

# Raw file payloads
foreach ($e in $entries) {
    $bw.Write($e.Data)
}

$bw.Flush()
$bw.Close()
$fs.Close()

$sizeKB = [math]::Round((Get-Item $OutputPack).Length / 1KB, 2)
Write-Output "Built $OutputPack ($($entries.Count) files, $sizeKB KB)"
foreach ($e in $entries) {
    Write-Output "  + $($e.Path) ($($e.Data.Length) bytes)"
}
