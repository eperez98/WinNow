[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Source,
    [Parameter(Mandatory)][string]$AssetDirectory,
    [Parameter(Mandatory)][string]$Tag,
    [string]$KeyFile = (Join-Path $env:APPDATA 'WinNow-signing\release-key.xml')
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $Source).Path
$assets = (Resolve-Path -LiteralPath $AssetDirectory).Path
. (Join-Path $root 'core\Update.ps1')
$context = Get-Content -LiteralPath (Join-Path $root 'core\Common.ps1') -Raw
$build = [regex]::Match($context, "(?m)^\s*BuildVersion\s*=\s*'([0-9.]+)'").Groups[1].Value
if (-not $build -or $Tag -cne "v$build") { throw 'The tag must match BuildVersion in core\Common.ps1.' }

$zip = Join-Path $assets 'Winnow.zip'
$setup = Join-Path $assets "WinNow-$build-x64-setup.exe"
$manifest = Join-Path $assets 'WinNow.build.json'
if ((Test-Path -LiteralPath $manifest) -or (Test-Path -LiteralPath "$manifest.sig")) { throw 'Build manifest already exists.' }
foreach ($package in $zip, $setup) {
    if (-not (Test-WNReleaseSignature $package "$package.sig" $script:WNReleaseKey)) {
        throw "Package signature invalid: $package"
    }
}

$temp = Join-Path ([IO.Path]::GetTempPath()) ('WinNow-manifest-' + [guid]::NewGuid().ToString('N'))
$rsa = [Security.Cryptography.RSACryptoServiceProvider]::new()
$rsa.PersistKeyInCsp = $false
try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($zip, $temp)
    $content = Get-WNBuildFingerprint $temp
    if ($content -ne (Get-WNBuildFingerprint $root)) { throw 'The signed ZIP differs from the release source.' }
    $metadata = [ordered]@{
        Tag = $Tag
        ContentHash = $content
        ZipHash = (Get-FileHash -LiteralPath $zip).Hash
        SetupHash = (Get-FileHash -LiteralPath $setup).Hash
    }
    $json = $metadata | ConvertTo-Json -Compress
    $bytes = [Text.Encoding]::UTF8.GetBytes($json)
    $rsa.FromXmlString((Get-Content -LiteralPath $KeyFile -Raw))
    if ($rsa.ToXmlString($false) -cne $script:WNReleaseKey) { throw 'Release key does not match the updater.' }
    $signature = [Convert]::ToBase64String($rsa.SignData($bytes, 'SHA256'))
    if (-not (Test-WNSignedContent $bytes $signature $script:WNReleaseKey)) { throw 'Generated manifest signature failed verification.' }
    [IO.File]::WriteAllBytes($manifest, $bytes)
    [IO.File]::WriteAllText("$manifest.sig", $signature)
    Get-FileHash -LiteralPath $manifest, "$manifest.sig"
} finally {
    $rsa.Dispose()
    if (Test-Path -LiteralPath $temp) {
        $resolved = (Resolve-Path -LiteralPath $temp).Path
        if ($resolved -eq $temp -and (Split-Path -Leaf $resolved) -cmatch '^WinNow-manifest-[0-9a-f]{32}$') {
            Remove-Item -LiteralPath $resolved -Recurse -Force
        }
    }
}
