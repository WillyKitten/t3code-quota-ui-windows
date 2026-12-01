[CmdletBinding()]
param([ValidateSet('Install','Restore','Check')][string]$Action = 'Check')
$ErrorActionPreference = 'Stop'
$exe = 'T3 Code (Beta).exe'
$local = [Environment]::GetFolderPath('LocalApplicationData')
$live = Join-Path $local 'Programs\t3code'
$store = Join-Path $local 'T3CodeQuotaBackup\beta-0.1.12'
$backup = Join-Path $store 'original'
$serverPath = 'resources\server.asar'
$priorServerHashes = @('C8E6D50D02F501D0627623F3677F9A259F10BAA6F3581D0C8535C4C0D925BC47','C200CCA4E9368DD7143A44055F5ADCEBBA38D07E0ECF75D3809B6319B5C7A922','7BB4F57B449A4B56B07B49588CD07E0C593B65C937F618D5391E522C5A28A902','4F6D0ED3E4090379542419809725E95064487976A976AD70961FF0D13DF9435D','05F7B6E5D84B7E4AA300F5101F34257FC322A43D44832300F6AD392C57CFFF98','33F47F623CCAFEF7B4B11AFC09207D56EAC48325F350E3D8F2CC8A38D0B74724','6C41880175477D557D7F4ED3CA9F9F15CBEF1D7C2A989E574D4083CC80B7742D','0AE9E0237DFA33795450C55EB35D96C021CF07AC3893DD2FB7111E77D45005E7','C29391C1FD08B94ABB9D777038D99C686E5FEA8C5A3C8038BE8D4714BC09EF3E','F362E6B7A9F4E3921570785FBEA2A5CDEE0B3A62DEE44B1A07FDEB7C53F5AAB0','F1AFA5911D0BEE7804F4C0912E5076751112AEA29B215A43D50A97EA9B320D4C','FE58D4FF68FC5FC50F83A4C70BF9FBAEC65DAD3E7B5F4FA13E2D0102A2869ACE','7370CB1C0C20E1FCC8030AD3525A9E93A550750CC0DDDD354EC608B6BC5F4717','F35DB5C31E4E34653D1A104F825787E6DCF3433604BADD30C64365914A66D0C9','36C4453F210CC2756C12B0C34ADD0DAC66B01B1526F73C9D8467CE7C046C0A15','EF9276C9A081092B7E60B8F8CFA34B9AEC08C9A3DBA7A50238A7855B6B9AA9C8','0FFC32256633A2F60D51FE5DAD5B1819E857121F832F7173749A56E4174615FA','5439B30A4E0D90D09DD6E2ECB8AA668063D695587CA8A16EC613C50DB5408D65','40DB93395061359B24BE1C3A6EB2197800C016DB353B65C0D55DB1BB1DACA979','0ACE2E947C396E613DAEDA234E0A1489B2F93E433FEFE2A88A928248BCD4E0FA','4606ECC935C9278EA4D4B9D462CD15D4FB7BB1CEAF22FE99CC1809386A977D24','68BEB7207B0E7FAC82EB8C31F469D358FDB427CFC1FA7A5D5C326F484DC69D50','B3EB668BACDBDF9EB68FA119CCA0E61F076CBDE587B540D490EAE907438A52A2','92087B2AFE510361439D003B4958BBE1C5C0DF0BD5FB34558CD479836199ABDB','E48147CFD9CCAF95EC6C7B7412D7CEE896B64A41E599C0605BFF51AA31D56F4B','741C32D09F196A84C088949BDD8D6A3383B28F254353E49EE93BC0DBE70D2E93','1F1B0FA35CE8FF396F4639F7D25D8F98915FF4E2C0482628F6A2BE7A6BB80E07','BCB805E89B2BCF715F00F7DCB4A6B5E72DC21814467EAC17E9AF67B9CAF0A047','E08D0F91A836AC6E7033D14E3ED405BB78CD1E0B869E2A8BF473C8C919F5C138','BD71AFBE77FEDB51C8888E3492FF973BB0DD4F88C9F8F908DD41A42240934C8F','3B53ADF5B793D1C63EF0866693274565A291D8428581EF4137A8B221A690276E','9F8C67E5DEBF1E427BFA629E1E040978198170B8890945C06C721FCC8DBBC729','21E2446DFF67FCBE4C244D007405ED8EEDEBC4F552C68B6D6F278081721E144D','F970207CC4F5560C0D197325359A355B2AB1404B7CF5DA9CEEBFC0D67C64371A','F37CB5CEE18483BD7110982CBE6B29D89C9BE6FE94E162526835EE7B2A16FE8C','58FAECC7D4C732B261046CE2D17E008B89E438A07D268815D4C51BD8249E11A9','C20A122C46E1DB092E535692B7ACD81FEE9AF4EC8851BCC30251B6D0E67D7CEB','A96239F524FD4DD2CE6608EE0C4B40FAA7C13F573201A0354A033DA358964123','CEDECD5955AA4E56AAD8D8AA907DB7DF56687C796B090787DA2B1AD58DF87A7C','7B1449DB0F6330F0D73E5A2842C08042F7F43EA3F56043E0A98B8F51DB30446E','B81F81051B4FE04C047BB954D7FFD6F9AB381F452CF94CB0BAA24688A4AE90B7','64A1AF934669935515763B72119123F8B36671152C66F66FF6B45A6520194C4D','50B6FF9E285528AED1FAA30DEB880E72F8C488F80D49C95FE6EF4037E538BDAE','04BADBFA0D08B0892D0FA8E588FD1AB6448DAE12C71E6687B79071E3C76B55B4','5DF66AE49CE5B00DDE37219FF2ECF0521622D0645B97C19476D824E4FECA9184')
$manifest = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'payload.json') -Raw | ConvertFrom-Json
$releaseServerHash = 'E28FAD2C73B9936B376D3678275DE85879347EDBAA463BBA34F469E963E41AA2'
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
        if ($hash -eq $releaseServerHash) { Test-Inventory $live $manifest; Write-Host 'Installed: v0.1.12-win.46.' }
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
