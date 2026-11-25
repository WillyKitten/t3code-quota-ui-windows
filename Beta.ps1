[CmdletBinding()]
param([ValidateSet('Install','Restore','Check')][string]$Action = 'Check')
$ErrorActionPreference = 'Stop'
$exe = 'T3 Code (Beta).exe'
$local = [Environment]::GetFolderPath('LocalApplicationData')
$live = Join-Path $local 'Programs\t3code'
$store = Join-Path $local 'T3CodeQuotaBackup\beta-0.1.12'
$backup = Join-Path $store 'original'
$serverPath = 'resources\server.asar'
$priorServerHashes = @()
$manifest = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'payload.json') -Raw | ConvertFrom-Json
$releaseServerHash = 'C8E6D50D02F501D0627623F3677F9A259F10BAA6F3581D0C8535C4C0D925BC47'
$baselinePath = Join-Path $store 'original-files.json'
$activePath = Join-Path $store 'community-files.json'

function Get-Hash([string]$file) { (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash }
function Get-Inventory([string]$dir) {
    foreach ($file in Get-ChildItem -LiteralPath $dir -File -Force -Recurse) {
        [pscustomobject]@{path=$file.FullName.Substring($dir.Length + 1); sha256=(Get-Hash $file.FullName)}
    }
}
function Test-Inventory([string]$dir, $list) {
    foreach ($entry in $list) {
        $path = [IO.Path]::GetFullPath((Join-Path $dir $entry.path))
        if (!$path.StartsWith($dir + '\', [StringComparison]::OrdinalIgnoreCase) -or
            !(Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Hash $path) -ne $entry.sha256) {
            throw "Unexpected or missing file: $($entry.path)"
        }
    }
}
function Assert-Official([string]$dir) {
    Test-Inventory $dir @(
        @{path=$exe; sha256='F66BFD71F233E299329A8827A33DFB131A6E82F1B35C5D5ECE98D0ED5275E796'},
        @{path='resources\app.asar'; sha256='FBF20EAA6E050E15F36A092BFE1B55994275256F03647618E3C148E052B3C498'},
        @{path=$serverPath; sha256='0714162C59487F54FFAC6009DD283D5D5F12183D90486795CA13E07C23F1CA71'}
    )
}
function Expand-File($entry, [string]$baseDir, [string]$outputDir, [IO.Stream]$delta, [byte[]]$buffer) {
    $outPath = [IO.Path]::GetFullPath((Join-Path $outputDir $entry.path))
    if (!$outPath.StartsWith($outputDir + '\', [StringComparison]::OrdinalIgnoreCase)) { throw 'Invalid payload path.' }
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($outPath))
    $baseFile = Join-Path $baseDir $entry.path
    if ($null -eq $entry.parts) {
        [IO.File]::Copy($baseFile,$outPath)
    } else {
        $baseStream = $null
        $output = [IO.File]::Open($outPath,'CreateNew','Write','None')
        try {
            foreach ($part in $entry.parts) {
                [long]$offset = $part[0]
                [long]$count = $part[1]
                if ($offset -lt 0) { $inputStream=$delta; $offset=-1-$offset }
                else {
                    if ($null -eq $baseStream) { $baseStream=[IO.File]::OpenRead($baseFile) }
                    $inputStream=$baseStream
                }
                if ($count -lt 0 -or $offset+$count -gt $inputStream.Length -or $output.Position+$count -gt $entry.size) { throw 'Invalid payload range.' }
                $inputStream.Position=$offset
                while ($count -gt 0) {
                    $n=$inputStream.Read($buffer,0,[int][Math]::Min([long]$buffer.Length,$count))
                    if ($n -eq 0) { throw 'Incomplete payload.' }
                    $output.Write($buffer,0,$n)
                    $count-=$n
                }
            }
        } finally {
            $output.Dispose()
            if ($null -ne $baseStream) { $baseStream.Dispose() }
        }
    }
    if ((Get-Hash $outPath) -ne $entry.sha256) { throw "Reconstruction failed: $($entry.path)" }
}
function Assert-Location([string]$dir) {
    $full = [IO.Path]::GetFullPath($dir)
    if (!$full.StartsWith($local + '\', [StringComparison]::OrdinalIgnoreCase) -or $full -ne $dir) {
        throw "Outside the expected application directory: $dir"
    }
    while ($full -ne $local) {
        if ((Test-Path -LiteralPath $full) -and ((Get-Item -LiteralPath $full -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Unexpected directory link: $full"
        }
        $full = [IO.Path]::GetDirectoryName($full)
    }
}
function Move-Application([string]$from, [string]$to) {
    Assert-Location $from
    Assert-Location $to
    if (Test-Path -LiteralPath $to) { throw "Destination already exists: $to" }
    for ($attempt=0; ; $attempt++) {
        try { [IO.Directory]::Move($from,$to); return }
        catch {
            $code=$_.Exception.GetBaseException().HResult -band 0xffff
            if ($code -notin @(5,32,33) -or $attempt -ge 8 -or !(Test-Path -LiteralPath $from) -or (Test-Path -LiteralPath $to)) { throw }
            Start-Sleep -Milliseconds 500
        }
    }
}
function Assert-Closed {
    $open = Get-Process -Name 'T3 Code (Beta)' -ErrorAction SilentlyContinue | Where-Object {
        !$_.Path -or $_.Path -eq (Join-Path $live $exe)
    }
    if ($open) { throw 'Save your work, quit T3 Code (Beta) from the system tray and retry.' }
}
function Install-Relay {
    $expected = '411B16D40C8D872243EFEB52C550053D00AF0A8A97FBB32E730FB8ABA429EAA8'
    $relay = Join-Path $env:USERPROFILE '.t3\tools\cloudflared\2026.10.4\win32-x64\cloudflared.exe'
    if (Test-Path -LiteralPath $relay) {
        if ((Get-Hash $relay) -ne $expected) { throw 'Unexpected existing relay binary.' }
        return
    }
    $bundled = Join-Path $PSScriptRoot 'relay\cloudflared.exe'
    if ((Get-Hash $bundled) -ne $expected) { throw 'Bundled relay checksum mismatch.' }
    $folder = [IO.Path]::GetDirectoryName($relay)
    [void][IO.Directory]::CreateDirectory($folder)
    $stageFile = Join-Path $folder ('cloudflared-' + [guid]::NewGuid().ToString('N') + '.tmp')
    [IO.File]::Copy($bundled,$stageFile)
    try {
        if ((Get-Hash $stageFile) -ne $expected) { throw 'Relay copy failed verification.' }
        try { [IO.File]::Move($stageFile,$relay) }
        catch { if (!(Test-Path -LiteralPath $relay) -or (Get-Hash $relay) -ne $expected) { throw } }
    } finally { if (Test-Path -LiteralPath $stageFile) { [IO.File]::Delete($stageFile) } }
}
Assert-Location $live
Assert-Location $store
if ($Action -eq 'Check') {
    if (!(Test-Path -LiteralPath (Join-Path $live $exe))) { throw 'T3 Code (Beta) was not found.' }
    if (Test-Path -LiteralPath $backup) {
        Test-Inventory $live (Get-Content -Raw -LiteralPath $activePath | ConvertFrom-Json)
        $hash=Get-Hash (Join-Path $live $serverPath)
        if ($hash -eq $releaseServerHash) { Test-Inventory $live $manifest; Write-Host 'Installed: v0.1.12-win.1.' }
        elseif ($hash -in $priorServerHashes) { Write-Host 'Compatible: earlier community Beta; upgrade available.' }
        else { throw 'Unrecognized community Beta.' }
    } else {
        Assert-Official $live
        Write-Host 'Compatible: official Windows x64 T3 Code (Beta) 0.1.12.'
    }
    return
}
[void][IO.Directory]::CreateDirectory($store)
$lock = [IO.File]::Open((Join-Path $store 'operation.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
try {
    Assert-Closed
    if ($Action -eq 'Restore') {
        if (!(Test-Path -LiteralPath $backup)) { throw 'No original backup is available.' }
        $original = Get-Content -Raw -LiteralPath $baselinePath | ConvertFrom-Json
        Test-Inventory $backup $original
        if (!(Test-Path -LiteralPath $live)) {
            Move-Application $backup $live
        } else {
            Test-Inventory $live (Get-Content -Raw -LiteralPath $activePath | ConvertFrom-Json)
            $previous = Join-Path $store ('previous-community-' + [guid]::NewGuid().ToString('N'))
            Move-Application $live $previous
            try { Move-Application $backup $live }
            catch { Move-Application $previous $live; throw }
        }
        Test-Inventory $live $original
        Write-Host 'Restored the original Beta and verified its SHA-256 hashes.'
        return
    }
    $upgrade = Test-Path -LiteralPath $backup
    if ($upgrade) {
        Test-Inventory $live (Get-Content -Raw -LiteralPath $activePath | ConvertFrom-Json)
        $hash=Get-Hash (Join-Path $live $serverPath)
        if ($hash -eq $releaseServerHash) {
            Test-Inventory $live $manifest
            Write-Host 'This release is already installed.'
            return
        }
        if ($hash -notin $priorServerHashes) { throw 'Unrecognized community Beta.' }
        Assert-Official $backup
        $baseDir=$backup
    } else {
        Assert-Official $live
        $baseDir=$live
    }
    $stage = Join-Path $store ('stage-' + [guid]::NewGuid().ToString('N'))
    Assert-Location $stage
    [void][IO.Directory]::CreateDirectory($stage)
    $delta=[IO.File]::OpenRead((Join-Path $PSScriptRoot 'changes.bin'))
    try {
        $buffer=New-Object byte[] (1024*1024)
        foreach ($entry in $manifest) { Expand-File $entry $baseDir $stage $delta $buffer }
    } finally { $delta.Dispose() }
    foreach ($relative in @('Uninstall T3 Code (Beta).exe','resources\elevate.exe','resources\app-update.yml')) {
        $original = Join-Path $live $relative
        if (Test-Path -LiteralPath $original -PathType Leaf) {
            [IO.File]::Copy($original,(Join-Path $stage $relative),$true)
        }
    }
    Test-Inventory $stage $manifest
    Install-Relay
    $newFiles = @(Get-Inventory $stage)
    if (!$upgrade) {
        @(Get-Inventory $live) | ConvertTo-Json | Set-Content -LiteralPath $baselinePath -Encoding UTF8
        $previous=$backup
    } else { $previous=Join-Path $store ('previous-community-' + [guid]::NewGuid().ToString('N')) }
    $nextManifest=Join-Path $store ('manifest-' + [guid]::NewGuid().ToString('N') + '.tmp')
    $newFiles | ConvertTo-Json | Set-Content -LiteralPath $nextManifest -Encoding UTF8
    Assert-Closed
    Move-Application $live $previous
    try {
        Move-Application $stage $live
        Test-Inventory $live $newFiles
        if (Test-Path -LiteralPath $activePath) { [IO.File]::Replace($nextManifest,$activePath,(Join-Path $store ('old-manifest-' + [guid]::NewGuid().ToString('N') + '.json'))) }
        else { [IO.File]::Move($nextManifest,$activePath) }
    } catch {
        if (Test-Path -LiteralPath $live) { Move-Application $live $stage }
        Move-Application $previous $live
        throw
    }
    Write-Host "Installed the community Beta. Verified $($newFiles.Count) files. Original at $backup"
} finally { $lock.Dispose() }
