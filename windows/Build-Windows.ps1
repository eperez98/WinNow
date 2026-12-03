[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$ArchivePath,
    [Parameter(Mandatory)][string]$MakensisPath,
    [Parameter(Mandatory)][string]$OutputDirectory,
    [string]$SigningKeyPath = (Join-Path $env:APPDATA 'WinNow-signing\release-key.xml')
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$zip = (Resolve-Path -LiteralPath $ArchivePath).Path
$makensis = (Resolve-Path -LiteralPath $MakensisPath).Path
$out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
$launcherSource = Get-Content -LiteralPath (Join-Path $PSScriptRoot '..\run.ps1') -Raw
$publicKey = [regex]::Match($launcherSource, '<RSAKeyValue>[^'']+</RSAKeyValue>').Value
if (-not $publicKey) { throw 'WinNow release verification key is missing.' }

$rsa = New-Object Security.Cryptography.RSACryptoServiceProvider
$rsa.PersistKeyInCsp = $false
try {
    $rsa.FromXmlString($publicKey)
    $signature = [Convert]::FromBase64String((Get-Content -LiteralPath "$zip.sig" -Raw).Trim())
    if (-not $rsa.VerifyData([IO.File]::ReadAllBytes($zip), 'SHA256', $signature)) {
        throw 'Invalid WinNow release signature.'
    }
} finally { $rsa.Dispose() }

$kits = Join-Path ([Environment]::GetEnvironmentVariable('ProgramFiles(x86)')) 'Windows Kits\10\bin'
$rc = Get-ChildItem -LiteralPath $kits -Directory |
    Where-Object Name -match '^\d+\.\d+\.\d+\.\d+$' |
    Sort-Object { [version]$_.Name } -Descending |
    ForEach-Object { Join-Path $_.FullName 'x64\rc.exe' } |
    Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } |
    Select-Object -First 1
if (-not $rc) { throw 'Windows SDK resource compiler (rc.exe) was not found.' }

$setupName = 'WinNow-1.7.6.2-x64-setup.exe'
$destination = Join-Path $out $setupName
if ((Test-Path -LiteralPath $destination) -or (Test-Path -LiteralPath "$destination.sig")) { throw "Output already exists: $destination" }

$temp = (Resolve-Path -LiteralPath ([IO.Path]::GetTempPath())).Path.TrimEnd('\')
$stage = Join-Path $temp ('WinNow-native-' + [guid]::NewGuid().ToString('N'))
$payload = Join-Path $stage 'WinNow'
$app = Join-Path $payload 'app'
[void][IO.Directory]::CreateDirectory($app)
try {
    [IO.Compression.ZipFile]::ExtractToDirectory($zip, $app)
    if (-not (Test-Path -LiteralPath (Join-Path $app 'core\installer\Apply-WNInstallerUpdate.ps1') -PathType Leaf)) {
        throw 'Build a signed ZIP from the installer-aware WinNow source before packaging.'
    }
    [IO.File]::WriteAllText((Join-Path $app 'WinNow.installed'), 'NSIS')
    $context = Get-Content -LiteralPath (Join-Path $app 'core\Common.ps1') -Raw
    if ($context -notmatch "(?m)^\s*Version\s*=\s*'1\.7\.6B'") { throw 'Expected the signed WinNow 1.7.6B build.' }

    Copy-Item -LiteralPath (Join-Path $app 'LOGO\Winnow.ico'), (Join-Path $PSScriptRoot 'WinNow.rc') -Destination $stage
    $resource = Join-Path $stage 'WinNow.res'
    Push-Location -LiteralPath $stage
    try {
        & $rc /nologo /fo $resource WinNow.rc
        if ($LASTEXITCODE) { throw "Resource compilation failed: $LASTEXITCODE" }
    } finally { Pop-Location }

    $target = 'x86_64-pc-windows-msvc'
    $manifest = Join-Path $PSScriptRoot 'Cargo.toml'
    $cargoOutput = Join-Path $stage 'target'
    & cargo rustc --offline --locked --release --target $target --manifest-path $manifest --target-dir $cargoOutput -- -C linker=rust-lld -C "link-arg=$resource"
    if ($LASTEXITCODE) { throw "Rust compilation failed: $LASTEXITCODE" }
    Copy-Item -LiteralPath (Join-Path $cargoOutput "$target\release\WinNow.exe") -Destination $payload

    $uninstallFiles = Join-Path $stage 'uninstall-files.nsh'
    $uninstall = @(
        foreach ($file in Get-ChildItem -LiteralPath $payload -File -Recurse) {
            $path = $file.FullName.Substring($payload.Length + 1).Replace('$', '$$')
            'Delete "$INSTDIR\{0}"' -f $path
        }
        foreach ($directory in Get-ChildItem -LiteralPath $payload -Directory -Recurse | Sort-Object { $_.FullName.Length } -Descending) {
            $path = $directory.FullName.Substring($payload.Length + 1).Replace('$', '$$')
            'RMDir "$INSTDIR\{0}"' -f $path
        }
    )
    [IO.File]::WriteAllLines($uninstallFiles, [string[]]$uninstall, [Text.UTF8Encoding]::new($true))
    $setup = Join-Path $stage $setupName
    & $makensis /V3 "/DPAYLOAD_DIR=$payload" "/DSETUP_OUTPUT=$setup" "/DUNINSTALL_FILES=$uninstallFiles" (Join-Path $PSScriptRoot 'WinNow.nsi')
    if ($LASTEXITCODE) { throw "NSIS compilation failed: $LASTEXITCODE" }
    $signer = New-Object Security.Cryptography.RSACryptoServiceProvider
    $signer.PersistKeyInCsp = $false
    try {
        $signer.FromXmlString((Get-Content -LiteralPath $SigningKeyPath -Raw))
        if ($signer.ToXmlString($false) -cne $publicKey) { throw 'The installer signing key does not match the WinNow release key.' }
        $bytes = [IO.File]::ReadAllBytes($setup)
        $signature = $signer.SignData($bytes, 'SHA256')
        $signer.FromXmlString($publicKey)
        if (-not $signer.VerifyData($bytes, 'SHA256', $signature)) { throw 'Installer signature verification failed.' }
        [IO.File]::WriteAllText("$setup.sig", [Convert]::ToBase64String($signature))
    } finally { $signer.Dispose() }

    [void][IO.Directory]::CreateDirectory($out)
    Copy-Item -LiteralPath $setup -Destination $destination
    Copy-Item -LiteralPath "$setup.sig" -Destination "$destination.sig"
    Get-FileHash -LiteralPath $destination, "$destination.sig"
} finally {
    $resolvedStage = (Resolve-Path -LiteralPath $stage -ErrorAction SilentlyContinue).Path
    if ($resolvedStage -and (Split-Path -Parent $resolvedStage) -eq $temp -and (Split-Path -Leaf $resolvedStage) -match '^WinNow-native-[0-9a-f]{32}$') {
        Remove-Item -LiteralPath $resolvedStage -Recurse -Force
    }
}
