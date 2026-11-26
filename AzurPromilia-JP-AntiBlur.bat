@echo off
setlocal DisableDelayedExpansion
title Azur Promilia JP - Anti-blurring patch
set "AZUPRO_BAT=%~f0"

:menu
cls
echo ==============================================================
echo   Azur Promilia JP  -  Anti-blurring patch
echo   Resource-manifest-locked patch
echo ==============================================================
echo.
echo    [1] Install / Update patch
echo    [2] Restore original files
echo    [3] Show status
echo    [0] Exit
echo.
choice /c 1230 /n /m "  Select an option: "
if errorlevel 4 goto :eof
if errorlevel 3 set "AZUPRO_MODE=Status" & goto :run
if errorlevel 2 set "AZUPRO_MODE=Restore" & goto :run
if errorlevel 1 set "AZUPRO_MODE=Install" & goto :run
goto :menu

:run
echo.
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference = 'Stop'; $raw = Get-Content -Raw -Encoding UTF8 -LiteralPath $env:AZUPRO_BAT; $code = ($raw -split '(?m)^# POWERSHELL_PAYLOAD\r?$', 2)[1]; & ([scriptblock]::Create($code)); exit $LASTEXITCODE"
echo.
pause
goto :menu

# POWERSHELL_PAYLOAD
$ErrorActionPreference = 'Stop'

$mode = $env:AZUPRO_MODE
if ($mode -eq 'Install' -or $mode -eq 'Restore') { Write-Host 'Working, please wait...' }
$scriptRoot = [IO.Path]::GetDirectoryName($env:AZUPRO_BAT)
$patchDir = Join-Path $scriptRoot 'patch'
$appDir = if ($env:AZUPRO_APP_DIR) { $env:AZUPRO_APP_DIR } else { $scriptRoot }
$backupDir = Join-Path $appDir 'backup'
$configPath = Join-Path $appDir 'config.txt'

$manifestRel = '.res\default_package\ManifestFiles\0release_default_package_3219598.bytes'
$hashRel = '.res\default_package\ManifestFiles\0release_default_package_3219598.hash'

$origManifestSha = '04C56291C844A923928332277943DDF40866A12276B5842BBC76FA659C999799'
$origHashText = '1cbfdad73a9c23b539300670ce1210c1'
$patchedManifestSha = '756982FECD30076380D8800C0CA2B848A7EAF55F3698ACFB6F0BE42A6028FC3A'
$patchedHashText = '4b29cffda40bf4f3aac2a3c4bddfc273'
$legacyManifestSha = '9152C6DEB8FF87B7CA00DC59D757A720F673BCF18C49B2799DBAD53B18F271DC'
$origJsonVersion = '"version": "1.0.2"'
$origJsonBasisValue = 'prod/ZIP_TEMP/AZUPRO_JP_TEMP/AZUPRO_JP-1.0.2-game.zip'
$origTopVc = 'LSIJyXSl5nCe6s0l2BvXbg=='

$files = @(
    [pscustomobject]@{
        Path = 'StreamingAssets\.res\default_package\6ffhq8vxxcxhajv2smenba.r'
        OrigSha = 'A6D16F6BF54574079699057ABE500A394CD6D7F8CFEF70C8A7CA9978ED07D5D6'
        ExpSha = '0956C40C815B3C3DDAD1FB406EC1769BE25D79B9F6BC8D01A298DC48B76A2908'
        LegacySha = 'E8FE340A2EEE7C5FEF5C0E4D06FC463BF9AB4E0F02A18C9C490BB815A76D0EB4'
        OrigSize = [int64]5242318
        ExpSize = [int64]5242268
        OrigCrc = [uint32]1931806871
        ExpCrc = [uint32]3851052583
        UnityCrc = [uint32]4410
        TableKey = [long[]]@(1395596, 1936, 1965)
    }
    [pscustomobject]@{
        Path = 'StreamingAssets\.res\default_package\f4izs5z5g3dowxewfbsww.r'
        OrigSha = 'DFCA7050AA65E6370FF22B2EDB7005E28328D50B400B0854CD91032A8220CDA1'
        ExpSha = '3A4472E8FD091E475FC405EC9F68B275C3F9F5C8768B68387F947C04E1898A00'
        LegacySha = 'F0848843D7E213E9B9EF448E4E2E9527FEC27BB26E50B2A8177401ABEDBE9EFD'
        OrigSize = [int64]5236872
        ExpSize = [int64]5236878
        OrigCrc = [uint32]3357752854
        ExpCrc = [uint32]3148690740
        UnityCrc = [uint32]5938
        TableKey = [long[]]@(9510, 9500, 9487)
    }
    [pscustomobject]@{
        Path = '.res\default_package\BundleFiles\vcnqp22wy61m2n1z1kyxrg.r'
        OrigSha = '2873EFC3E3E4EA8BB31C166761EBF6C59AA454AA2B390D1F50FB297A1A366296'
        ExpSha = '113A0FB8A679646134A1A8E98D0176C6AFDB2BFA73249FFDD55DF28FCF1BDA28'
        LegacySha = '536142E72CBD6E21FFD22C50DB1A6A0F6A146145E1F7FC8F299A75BB935BD7CC'
        OrigSize = [int64]4744949
        ExpSize = [int64]4744174
        OrigCrc = [uint32]693078322
        ExpCrc = [uint32]3037268148
        UnityCrc = [uint32]4411
        TableKey = [long[]]@(5411, 5229, 5635)
    }
)

$jsonEntries = @(
    [pscustomobject]@{ Path = '/AzurPromiliaJP_Data/StreamingAssets/.res/default_package/6ffhq8vxxcxhajv2smenba.r'; Hash = '11092126305038720704'; OrigSize = '5242318'; ExpSize = '5242268' }
    [pscustomobject]@{ Path = '/AzurPromiliaJP_Data/StreamingAssets/.res/default_package/f4izs5z5g3dowxewfbsww.r'; Hash = '1138679904696406748'; OrigSize = '5236872'; ExpSize = '5236878' }
)

Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
public static class AzuAntiBlur
{
    private static uint[] _table;
    private static uint[] Table()
    {
        if (_table == null)
        {
            var t = new uint[256];
            for (uint i = 0; i < 256; i++)
            {
                uint c = i;
                for (int k = 0; k < 8; k++) c = ((c & 1) != 0) ? (0xEDB88320u ^ (c >> 1)) : (c >> 1);
                t[i] = c;
            }
            _table = t;
        }
        return _table;
    }
    public static uint Crc32(byte[] data)
    {
        var t = Table();
        uint c = 0xFFFFFFFFu;
        for (int i = 0; i < data.Length; i++) c = t[(c ^ data[i]) & 0xFF] ^ (c >> 8);
        return c ^ 0xFFFFFFFFu;
    }
    public static uint Crc32Range(byte[] data, int offset, int length)
    {
        var t = Table();
        uint c = 0xFFFFFFFFu;
        for (int i = 0; i < length; i++) c = t[(c ^ data[offset + i]) & 0xFF] ^ (c >> 8);
        return c ^ 0xFFFFFFFFu;
    }
    public static int[] FindRecords(byte[] data, long size, uint unityCrc, uint fileCrc)
    {
        var list = new List<int>();
        int n = data.Length - 16;
        for (int i = 0; i <= n; i++)
        {
            if (BitConverter.ToInt64(data, i) == size
                && BitConverter.ToUInt32(data, i + 8) == unityCrc
                && BitConverter.ToUInt32(data, i + 12) == fileCrc)
            {
                list.Add(i);
            }
        }
        return list.ToArray();
    }
    public static long[] WalkBundles(byte[] data)
    {
        var list = new List<long>();
        int off = 0;
        while (off + 32 <= data.Length)
        {
            if (data[off] != 0x55 || data[off + 1] != 0x6E || data[off + 2] != 0x69 || data[off + 3] != 0x74) break;
            long size = 0;
            for (int i = 0; i < 8; i++) size = (size << 8) | data[off + 24 + i];
            list.Add(off); list.Add(size);
            if (size <= 0 || off + size > data.Length) break;
            off += (int)size;
        }
        return list.ToArray();
    }
    private static bool Match(byte[] data, int off, byte[] pat)
    {
        for (int i = 0; i < pat.Length; i++) if (data[off + i] != pat[i]) return false;
        return true;
    }
    public static int FindSubTable(byte[] data, long a, long b, long c)
    {
        var pa = BitConverter.GetBytes(a);
        var pb = BitConverter.GetBytes(b);
        var pc = BitConverter.GetBytes(c);
        int limit = data.Length - 3 * 56 - 8;
        for (int i = 0; i <= limit; i++)
        {
            if (data[i] != pa[0]) continue;
            if (Match(data, i, pa) && Match(data, i + 56, pb) && Match(data, i + 112, pc)) return i;
        }
        return -1;
    }
}
'@

function Get-Sha256([string]$path) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing file: $path" }
    return (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
}
function Get-Sha256Bytes([byte[]]$data) {
    $h = [Security.Cryptography.SHA256]::Create()
    return ([BitConverter]::ToString($h.ComputeHash($data)) -replace '-', '').ToUpperInvariant()
}
function Get-Md5Hex([byte[]]$data) {
    $h = [Security.Cryptography.MD5]::Create()
    return ([BitConverter]::ToString($h.ComputeHash($data)) -replace '-', '').ToLowerInvariant()
}
function Get-Vc([string[]]$values) {
    $h = [Security.Cryptography.MD5]::Create()
    return [Convert]::ToBase64String($h.ComputeHash([Text.Encoding]::UTF8.GetBytes(($values -join ';'))))
}
function Get-FileItemBlock([string]$text, [string]$path) {
    $marker = '"path": "' + $path + '"'
    $i = $text.IndexOf($marker, [StringComparison]::Ordinal)
    if ($i -lt 0) { throw "manifest.json entry not found: $path" }
    $start = $text.LastIndexOf('{', $i)
    $end = $text.IndexOf('}', $i)
    if ($start -lt 0 -or $end -le $start) { throw "manifest.json entry is malformed: $path" }
    return @{ Start = $start; End = $end; Object = $text.Substring($start, $end - $start + 1) }
}
function New-StagedBytes([string]$target, [byte[]]$bytes) {
    $stage = "$target.$runId.new"
    [IO.File]::WriteAllBytes($stage, $bytes)
    return $stage
}
function New-StagedText([string]$target, [string]$text) {
    $stage = "$target.$runId.new"
    [IO.File]::WriteAllText($stage, $text, [Text.UTF8Encoding]::new($false))
    return $stage
}
function Build-PatchedManifestJson([string]$sourceText) {
    $jsonText = $sourceText
    $jsonText = $jsonText -replace '"version":\s*"[^"]*"', '"version": ""'
    $jsonText = $jsonText -replace '"basis":\s*"[^"]*"', '"basis": ""'
    $newTopVc = Get-Vc @('AZUPRO_JP', '', '')
    $jsonText = [regex]::Replace($jsonText, '("name":\s*"AZUPRO_JP",\s*"version":\s*"",\s*"basis":\s*"",\s*"vc":\s*")[^"]*(")', '${1}' + $newTopVc + '${2}')

    foreach ($entry in $jsonEntries) {
        $block = Get-FileItemBlock $jsonText $entry.Path
        $object = $block.Object
        if ($object -notmatch '"size":\s*"\d+"') { throw "manifest.json entry has no size: $($entry.Path)" }
        $object = $object -replace '"size":\s*"\d+"', ('"size": "' + $entry.ExpSize + '"')
        $newVc = Get-Vc @($entry.Path, $entry.Hash, $entry.ExpSize)
        $object = $object -replace '"vc":\s*"[^"]*"', ('"vc": "' + $newVc + '"')
        $jsonText = $jsonText.Substring(0, $block.Start) + $object + $jsonText.Substring($block.End + 1)

        $checkBlock = Get-FileItemBlock $jsonText $entry.Path
        if ($checkBlock.Object -notmatch ('"size":\s*"' + $entry.ExpSize + '"')) { throw "manifest.json size check failed: $($entry.Path)" }
        if ($checkBlock.Object -notmatch ('"vc":\s*"' + [regex]::Escape($newVc) + '"')) { throw "manifest.json vc check failed: $($entry.Path)" }
    }
    if ($jsonText -notmatch ('"vc":\s*"' + [regex]::Escape($newTopVc) + '"')) { throw 'manifest.json header vc check failed.' }
    return $jsonText
}
function Update-PackRecord([byte[]]$manifest, $file) {
    $hits = [AzuAntiBlur]::FindRecords($manifest, $file.OrigSize, $file.UnityCrc, $file.OrigCrc)
    if ($hits.Count -ne 1) { throw "Cannot locate the bundle record for $($file.Path)." }
    $offset = [int]$hits[0]
    [Array]::Copy([BitConverter]::GetBytes($file.ExpSize), 0, $manifest, $offset, 8)
    [Array]::Copy([BitConverter]::GetBytes($file.ExpCrc), 0, $manifest, $offset + 12, 4)
}
function Update-SubTable([byte[]]$manifest, $file, [byte[]]$packBytes) {
    $start = [AzuAntiBlur]::FindSubTable($manifest, $file.TableKey[0], $file.TableKey[1], $file.TableKey[2])
    if ($start -lt 0) { throw "Cannot locate the sub-bundle table for $($file.Path)." }
    $flat = [AzuAntiBlur]::WalkBundles($packBytes)
    $count = [int]($flat.Length / 2)
    if ($count -le 0) { throw "Cannot parse the patched bundle: $($file.Path)" }

    $cumulative = [int64]0
    for ($k = 0; $k -lt $count; $k++) {
        $record = $start + 56 * $k
        $curOff = [BitConverter]::ToUInt32($manifest, $record + 36)
        if ($curOff -ne $cumulative) { throw "Sub-bundle table does not match the original layout: $($file.Path)" }
        $cumulative += [BitConverter]::ToUInt64($manifest, $record)
    }
    if ($cumulative -ne $file.OrigSize) { throw "Sub-bundle table total size mismatch: $($file.Path)" }

    for ($k = 0; $k -lt $count; $k++) {
        $record = $start + 56 * $k
        $off = [int]$flat[2 * $k]
        $size = [int]$flat[2 * $k + 1]
        $crc = [AzuAntiBlur]::Crc32Range($packBytes, $off, $size)
        [Array]::Copy([BitConverter]::GetBytes([int64]$size), 0, $manifest, $record, 8)
        [Array]::Copy([BitConverter]::GetBytes([uint32]$crc), 0, $manifest, $record + 8, 4)
        [Array]::Copy([BitConverter]::GetBytes([uint32]$off), 0, $manifest, $record + 36, 4)
    }
}

function Test-GameRoot([string]$root) {
    if (-not $root) { return $false }
    return (Test-Path -LiteralPath (Join-Path $root 'AzurPromiliaJP.exe')) -and
           (Test-Path -LiteralPath (Join-Path $root 'AzurPromiliaJP_Data\.res\default_package\ManifestFiles'))
}
function Save-Config([string]$root) {
    [void](New-Item -ItemType Directory -Path $appDir -Force)
    [IO.File]::WriteAllText($configPath, $root, [Text.UTF8Encoding]::new($false))
}
function Find-GameRoot() {
    if ($env:AZUPRO_GAME_ROOT -and (Test-GameRoot $env:AZUPRO_GAME_ROOT)) { return $env:AZUPRO_GAME_ROOT }
    if (Test-Path -LiteralPath $configPath) {
        $saved = ([IO.File]::ReadAllText($configPath)).Trim()
        if (Test-GameRoot $saved) { return $saved }
    }
    $candidates = New-Object System.Collections.Generic.List[string]
    if ($env:ProgramFiles) { $candidates.Add((Join-Path $env:ProgramFiles 'YostarGames\AZUPRO_JP')) }
    if (${env:ProgramFiles(x86)}) { $candidates.Add((Join-Path ${env:ProgramFiles(x86)} 'YostarGames\AZUPRO_JP')) }
    if ($env:LOCALAPPDATA) { $candidates.Add((Join-Path $env:LOCALAPPDATA 'YostarGames\AZUPRO_JP')) }
    foreach ($drv in (Get-PSDrive -PSProvider FileSystem -ErrorAction SilentlyContinue)) {
        if ($drv.Root -notmatch '^[A-Za-z]:\\$') { continue }
        $r = $drv.Root
        $candidates.Add((Join-Path $r 'YostarGames\AZUPRO_JP'))
        $candidates.Add((Join-Path $r 'Games\YostarGames\AZUPRO_JP'))
        $candidates.Add((Join-Path $r 'AZUPRO_JP'))
        $candidates.Add((Join-Path $r 'Program Files\YostarGames\AZUPRO_JP'))
        $candidates.Add((Join-Path $r 'Program Files (x86)\YostarGames\AZUPRO_JP'))
    }
    foreach ($candidate in $candidates) {
        if (Test-GameRoot $candidate) { Save-Config $candidate; return $candidate }
    }
    Write-Host 'Could not find the game automatically.' -ForegroundColor Yellow
    Write-Host 'Enter the folder that contains AzurPromiliaJP.exe (drag and drop works), or press Enter to cancel.'
    while ($true) {
        $input = Read-Host 'Game folder'
        if (-not $input) { throw 'Cancelled.' }
        $input = $input.Trim('"').Trim()
        if (Test-GameRoot $input) { Save-Config $input; return $input }
        Write-Host 'That folder does not look like an Azur Promilia JP install.' -ForegroundColor Red
    }
}

function Get-PatchState([string]$root) {
    $gameData = Join-Path $root 'AzurPromiliaJP_Data'
    $manifestPath = Join-Path $gameData $manifestRel
    $manifestSha = Get-Sha256 $manifestPath
    $packsExp = $true; $packsOrig = $true; $packsKnown = $true
    foreach ($file in $files) {
        $h = Get-Sha256 (Join-Path $gameData $file.Path)
        if ($h -ne $file.ExpSha) { $packsExp = $false }
        if ($h -ne $file.OrigSha) { $packsOrig = $false }
        $known = @($file.OrigSha, $file.ExpSha, $file.LegacySha)
        if ($h -notin $known) { $packsKnown = $false }
    }
    if (-not $packsKnown) { return 'Unknown' }
    if ($packsExp -and $manifestSha -eq $patchedManifestSha) { return 'Patched' }
    if ($packsOrig -and $manifestSha -eq $origManifestSha) { return 'Original' }
    if ($manifestSha -eq $origManifestSha -or $manifestSha -eq $patchedManifestSha -or $manifestSha -eq $legacyManifestSha) { return 'Mixed' }
    return 'Unknown'
}

function Show-BackupState() {
    $bmf = Join-Path $backupDir '0release_default_package_3219598.bytes'
    if (Test-Path -LiteralPath $bmf) {
        try {
            if ((Get-Sha256 $bmf) -eq $origManifestSha) { Write-Host 'Backup : OK' -ForegroundColor Green; return }
        } catch { }
    }
    Write-Host 'Backup : not available' -ForegroundColor Yellow
}

function Ensure-Backup([string]$root) {
    $gameData = Join-Path $root 'AzurPromiliaJP_Data'
    $bmf = Join-Path $backupDir '0release_default_package_3219598.bytes'
    if (Test-Path -LiteralPath $bmf) {
        if ((Get-Sha256 $bmf) -ne $origManifestSha) { throw 'Existing backup is invalid. Delete it and try again.' }
        if (([IO.File]::ReadAllText((Join-Path $backupDir '0release_default_package_3219598.hash'))).Trim() -ne $origHashText) { throw 'Existing backup hash file is invalid.' }
        foreach ($file in $files) {
            if ((Get-Sha256 (Join-Path $backupDir (Split-Path $file.Path -Leaf))) -ne $file.OrigSha) { throw 'Existing backup bundle is invalid.' }
        }
        return
    }
    foreach ($file in $files) {
        if ((Get-Sha256 (Join-Path $gameData $file.Path)) -ne $file.OrigSha) {
            throw 'The game files are already patched and no backup exists. Restore the original files first (for example with the launcher repair), then run Install again.'
        }
    }
    if ((Get-Sha256 (Join-Path $gameData $manifestRel)) -ne $origManifestSha) { throw 'Unsupported manifest; cannot create a backup.' }
    [void](New-Item -ItemType Directory -Path $backupDir -Force)
    foreach ($file in $files) {
        $src = Join-Path $gameData $file.Path
        $dst = Join-Path $backupDir (Split-Path $file.Path -Leaf)
        [IO.File]::Copy($src, $dst, $false)
        if ((Get-Sha256 $dst) -ne $file.OrigSha) { throw "Backup verification failed: $($file.Path)" }
    }
    [IO.File]::Copy((Join-Path $gameData $manifestRel), $bmf, $false)
    [IO.File]::Copy((Join-Path $gameData $hashRel), (Join-Path $backupDir '0release_default_package_3219598.hash'), $false)
    [IO.File]::Copy((Join-Path $root 'manifest.json'), (Join-Path $backupDir 'manifest.json'), $false)
    Write-Host 'Original files backed up.' -ForegroundColor Green
}

function Build-DesiredManifest() {
    $bmf = Join-Path $backupDir '0release_default_package_3219598.bytes'
    if ((Get-Sha256 $bmf) -ne $origManifestSha) { throw 'Backup manifest is invalid.' }
    $manifestBytes = [byte[]]([IO.File]::ReadAllBytes($bmf))
    foreach ($file in $files) {
        $packPath = Join-Path $patchDir (Split-Path $file.Path -Leaf)
        $packBytes = [IO.File]::ReadAllBytes($packPath)
        if ((Get-Sha256Bytes $packBytes) -ne $file.ExpSha) { throw "Patch file is corrupted: $packPath" }
        if ($packBytes.LongLength -ne $file.ExpSize) { throw "Patch file size mismatch: $packPath" }
        if ([AzuAntiBlur]::Crc32($packBytes) -ne $file.ExpCrc) { throw "Patch file CRC mismatch: $packPath" }
        Update-PackRecord $manifestBytes $file
        Update-SubTable $manifestBytes $file $packBytes
    }
    $sha = Get-Sha256Bytes $manifestBytes
    if ($sha -ne $patchedManifestSha) { throw 'Generated manifest does not match the expected patched manifest. Aborting.' }
    return $manifestBytes
}

function Install-Patch() {
    $root = Find-GameRoot
    $gameData = Join-Path $root 'AzurPromiliaJP_Data'
    $manifestPath = Join-Path $gameData $manifestRel
    $hashPath = Join-Path $gameData $hashRel
    $jsonPath = Join-Path $root 'manifest.json'
    foreach ($p in @($manifestPath, $hashPath, $jsonPath)) { if (-not (Test-Path -LiteralPath $p)) { throw "Missing file: $p" } }
    if (Get-Process -Name AzurPromiliaJP -ErrorAction SilentlyContinue) { throw 'Please close the game first.' }

    Write-Host ("Game  : " + $root)
    $state = Get-PatchState $root
    Write-Host ("State : " + $state)
    if ($state -eq 'Unknown') { throw 'Unsupported game version or resource manifest. This patch refuses to run on unknown builds.' }
    if ($state -eq 'Patched') {
        if (-not (Test-Path -LiteralPath (Join-Path $backupDir '0release_default_package_3219598.bytes'))) {
            Write-Host 'Patch is already installed, but no backup exists (restore will be unavailable).' -ForegroundColor Yellow
        }
        else { Write-Host 'Patch is already installed. Nothing to do.' -ForegroundColor Green }
        return
    }

    Ensure-Backup $root
    Save-Config $root
    $manifestBytes = Build-DesiredManifest
    $newHashText = Get-Md5Hex $manifestBytes
    if ($newHashText -ne $patchedHashText) { throw 'Generated .hash does not match the expected value. Aborting.' }
    $patchedSha = Get-Sha256Bytes $manifestBytes

    $jsonText = [IO.File]::ReadAllText($jsonPath)
    $jsonAlreadyPatched = $jsonText.Contains('"version": ""') -and $jsonText.Contains('"basis": ""') -and
        ($jsonEntries | ForEach-Object { $jsonText.Contains('"size": "' + $_.ExpSize + '"') } | Where-Object { -not $_ }).Count -eq 0

    $pending = @()
    $changed = @()
    $runId = [Guid]::NewGuid().ToString('N')
    foreach ($file in $files) {
        $target = Join-Path $gameData $file.Path
        $stage = "$target.$runId.new"
        [IO.File]::Copy((Join-Path $patchDir (Split-Path $file.Path -Leaf)), $stage, $false)
        if ((Get-Sha256 $stage) -ne $file.ExpSha) { throw "Staging failed: $($file.Path)" }
        $pending += [pscustomobject]@{ Target = $target; Stage = $stage; Desired = $file.ExpSha; Current = (Get-Sha256 $target); Backup = "$target.$runId.bak" }
    }
    $mfStage = New-StagedBytes $manifestPath $manifestBytes
    $pending += [pscustomobject]@{ Target = $manifestPath; Stage = $mfStage; Desired = $patchedSha; Current = (Get-Sha256 $manifestPath); Backup = "$manifestPath.$runId.bak" }
    $hashStage = New-StagedText $hashPath $newHashText
    $pending += [pscustomobject]@{ Target = $hashPath; Stage = $hashStage; Desired = (Get-Sha256 $hashStage); Current = (Get-Sha256 $hashPath); Backup = "$hashPath.$runId.bak" }
    if (-not $jsonAlreadyPatched) {
        $jsonStage = New-StagedText $jsonPath (Build-PatchedManifestJson $jsonText)
        $pending += [pscustomobject]@{ Target = $jsonPath; Stage = $jsonStage; Desired = (Get-Sha256 $jsonStage); Current = (Get-Sha256 $jsonPath); Backup = "$jsonPath.$runId.bak" }
    }

    try {
        foreach ($item in $pending) {
            if ((Get-Sha256 $item.Target) -ne $item.Current) { throw "File changed during preparation: $($item.Target)" }
            [IO.File]::Replace($item.Stage, $item.Target, $item.Backup, $true)
            $changed += $item
            if ((Get-Sha256 $item.Target) -ne $item.Desired) { throw "Write verification failed: $($item.Target)" }
        }
    }
    catch {
        for ($i = $changed.Count - 1; $i -ge 0; $i--) {
            $item = $changed[$i]
            try { [IO.File]::Replace($item.Backup, $item.Target, $item.Stage, $true) } catch { }
        }
        throw
    }
    finally {
        foreach ($item in $pending) {
            foreach ($p in @($item.Stage, $item.Backup)) {
                if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -ErrorAction SilentlyContinue }
            }
        }
    }
    Write-Host 'Patch installed successfully.' -ForegroundColor Green
    Write-Host 'Launch the game from the Yostar launcher. Do NOT use launcher "Repair/Update".'
}

function Restore-Patch() {
    $root = Find-GameRoot
    $gameData = Join-Path $root 'AzurPromiliaJP_Data'
    if (Get-Process -Name AzurPromiliaJP -ErrorAction SilentlyContinue) { throw 'Please close the game first.' }
    $bmf = Join-Path $backupDir '0release_default_package_3219598.bytes'
    if (-not (Test-Path -LiteralPath $bmf)) { throw 'No backup found. Cannot restore.' }
    if ((Get-Sha256 $bmf) -ne $origManifestSha) { throw 'Backup is corrupted.' }

    $manifestPath = Join-Path $gameData $manifestRel
    $hashPath = Join-Path $gameData $hashRel
    $jsonPath = Join-Path $root 'manifest.json'
    $pending = @()
    $changed = @()
    $runId = [Guid]::NewGuid().ToString('N')
    foreach ($file in $files) {
        $target = Join-Path $gameData $file.Path
        $source = Join-Path $backupDir (Split-Path $file.Path -Leaf)
        if ((Get-Sha256 $source) -ne $file.OrigSha) { throw "Backup file is invalid: $source" }
        $stage = "$target.$runId.new"
        [IO.File]::Copy($source, $stage, $false)
        $pending += [pscustomobject]@{ Target = $target; Stage = $stage; Desired = $file.OrigSha; Current = (Get-Sha256 $target); Backup = "$target.$runId.bak" }
    }
    $mfStage = New-StagedBytes $manifestPath ([IO.File]::ReadAllBytes($bmf))
    $pending += [pscustomobject]@{ Target = $manifestPath; Stage = $mfStage; Desired = $origManifestSha; Current = (Get-Sha256 $manifestPath); Backup = "$manifestPath.$runId.bak" }
    $hashStage = New-StagedText $hashPath (([IO.File]::ReadAllText((Join-Path $backupDir '0release_default_package_3219598.hash'))).Trim())
    $pending += [pscustomobject]@{ Target = $hashPath; Stage = $hashStage; Desired = (Get-Sha256 $hashStage); Current = (Get-Sha256 $hashPath); Backup = "$hashPath.$runId.bak" }
    $jsonStage = New-StagedText $jsonPath ([IO.File]::ReadAllText((Join-Path $backupDir 'manifest.json')))
    $pending += [pscustomobject]@{ Target = $jsonPath; Stage = $jsonStage; Desired = (Get-Sha256 $jsonStage); Current = (Get-Sha256 $jsonPath); Backup = "$jsonPath.$runId.bak" }

    try {
        foreach ($item in $pending) {
            if ((Get-Sha256 $item.Target) -ne $item.Current) { throw "File changed during preparation: $($item.Target)" }
            [IO.File]::Replace($item.Stage, $item.Target, $item.Backup, $true)
            $changed += $item
            if ((Get-Sha256 $item.Target) -ne $item.Desired) { throw "Write verification failed: $($item.Target)" }
        }
    }
    catch {
        for ($i = $changed.Count - 1; $i -ge 0; $i--) {
            $item = $changed[$i]
            try { [IO.File]::Replace($item.Backup, $item.Target, $item.Stage, $true) } catch { }
        }
        throw
    }
    finally {
        foreach ($item in $pending) {
            foreach ($p in @($item.Stage, $item.Backup)) {
                if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -ErrorAction SilentlyContinue }
            }
        }
    }
    Write-Host 'Original files restored.' -ForegroundColor Green
}

function Show-Status() {
    $root = Find-GameRoot
    Write-Host ("Game  : " + $root)
    Write-Host ("State : " + (Get-PatchState $root))
    Show-BackupState
    Write-Host 'Patch : manifest-locked (unknown builds are rejected)'
}

try {
    switch ($mode) {
        'Install' { Install-Patch }
        'Restore' { Restore-Patch }
        'Status'  { Show-Status }
        default   { throw "Unknown mode: $mode" }
    }
}
catch {
    Write-Host ''
    Write-Host ('ERROR: ' + $_.Exception.Message) -ForegroundColor Red
    Write-Host 'If the game is installed under Program Files, run this BAT as Administrator.'
    exit 1
}
exit 0
