# core/Update.ps1
# Update check against the GitHub releases, in-place updater, and the desktop shortcut.

$script:WNRepoSlug = 'eperez98/WinNow'

$script:WNReleaseKey = '<RSAKeyValue><Modulus>udlHLkTDN4uSXsc8Cl9WnIZKlUC1FnCqrrzKLn/2NU3islEa16Ap7SmL4KQiOoMIRYOQ6cqUpFzLtjtJTLzzEjQv0/6uomyH/Cb94KBUOkb5Q4yB8L5Un3Y0bjY32yaV+RTyGNwCpkXbdRaW/HKw+h7q8ur5lQEap/wYxBp0H59ncGdTgx4SWcMo73BQY2p+ngk0PSFv/Z0ZidcCyhFox1896oXdR8/SvFKItvfErAMpWf/tBp3XDpbiFfW60p0NDCUWgJkDXlnDgy9y7MgrQAk0W8tT5zxgLES/MirW3EwUz4+hNaPOzb0DCtrzEke+YOlnUZYY7VZsqGydD/gexVWw+fA6bE1upX/pZeNqrsNN9+vOZ4OQ5ak3AuifLTCvktOB+o6wZtup5AbWJiEQEhtZdO/77mEPosUB2XDoJcMtaVX0x0xL8mN+cj0yYwSyj+EusEADDVoPVFF3SeLnsSjG70byyxBR+sFtvITaQ5KTTBOJYXftmEiyp8bz4Bj1</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>'

function Test-WNSignedContent {
    param([byte[]]$Bytes, [string]$Signature, [string]$Key)
    $rsa = New-Object Security.Cryptography.RSACryptoServiceProvider
    try {
        $rsa.PersistKeyInCsp = $false
        $rsa.FromXmlString($Key)
        return $rsa.VerifyData($Bytes, 'SHA256', [Convert]::FromBase64String($Signature.Trim()))
    } catch {
        return $false
    } finally {
        $rsa.Dispose()
    }
}

function Test-WNReleaseSignature {
    param([string]$File, [string]$SigFile, [string]$Key)
    try {
        return (Test-WNSignedContent ([IO.File]::ReadAllBytes($File)) (Get-Content -LiteralPath $SigFile -Raw -ErrorAction Stop) $Key)
    } catch { return $false }
}

function Get-WNBuildFingerprint {
    param([string]$Root)
    $path = [IO.Path]::GetFullPath($Root).TrimEnd('\')
    $files = foreach ($name in 'Launch.bat','Winnow.ps1','Winnow_icon.png') {
        Get-Item -LiteralPath (Join-Path $path $name) -ErrorAction Stop
    }
    foreach ($name in 'core','modules','gui','config','LOGO') {
        $files += Get-ChildItem -LiteralPath (Join-Path $path $name) -File -Recurse -ErrorAction Stop
    }
    $lines = [string[]]@(foreach ($file in $files) {
        $relative = $file.FullName.Substring($path.Length + 1).Replace('\', '/')
        '{0}  {1}' -f (Get-FileHash -LiteralPath $file.FullName).Hash, $relative
    })
    [Array]::Sort($lines, [StringComparer]::Ordinal)
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        return [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes(($lines -join [char]10)))).Replace('-', '')
    } finally { $sha.Dispose() }
}

function Get-WNReleaseManifest {
    param($Release, [hashtable]$Headers, [int]$TimeoutSec)
    $tag = [string]$Release.tag_name
    if ($tag -notmatch '^[vV]?[0-9.]+[A-D]?$') { return }
    $base = "https://github.com/$script:WNRepoSlug/releases/download/$tag"
    $manifestAsset = $Release.assets | Where-Object { $_.name -ceq 'WinNow.build.json' -and $_.state -eq 'uploaded' } | Select-Object -First 1
    $signatureAsset = $Release.assets | Where-Object { $_.name -ceq 'WinNow.build.json.sig' -and $_.state -eq 'uploaded' } | Select-Object -First 1
    if (-not $manifestAsset -and -not $signatureAsset) { return }
    if ($manifestAsset.browser_download_url -ine "$base/WinNow.build.json" -or $signatureAsset.browser_download_url -ine "$base/WinNow.build.json.sig") {
        throw (T 'au.badSig')
    }
    if ($manifestAsset.size -gt 4096 -or $signatureAsset.size -gt 1024) { throw (T 'au.badSig') }

    $json = (Invoke-WebRequest -Uri "$base/WinNow.build.json" -Headers $Headers -TimeoutSec $TimeoutSec -UseBasicParsing -ErrorAction Stop).Content
    $sig = (Invoke-WebRequest -Uri "$base/WinNow.build.json.sig" -Headers $Headers -TimeoutSec $TimeoutSec -UseBasicParsing -ErrorAction Stop).Content
    $bytes = if ($json -is [byte[]]) { $json } else { [Text.Encoding]::UTF8.GetBytes([string]$json) }
    if ($sig -is [byte[]]) { $sig = [Text.Encoding]::ASCII.GetString($sig) }
    if (-not (Test-WNSignedContent $bytes $sig $script:WNReleaseKey)) { throw (T 'au.badSig') }
    $manifest = [Text.Encoding]::UTF8.GetString($bytes) | ConvertFrom-Json -ErrorAction Stop
    if ($manifest.Tag -cne $tag -or $manifest.ContentHash -notmatch '^[0-9a-fA-F]{64}$' -or $manifest.ZipHash -notmatch '^[0-9a-fA-F]{64}$') {
        throw (T 'au.badSig')
    }
    return $manifest
}

function ConvertTo-WNVersion {
    param([string]$Text)
    $label = "$Text".Trim() -replace '^[vV]', ''
    if ($label -match '^1\.8([A-D])$') {
        $patch = 'ABCD'.IndexOf($matches[1].ToUpperInvariant())
        return [version]::new(1, 8, $patch, 1)
    }
    if ($label -match '^1\.7\.6B$') { return [version]::new(1, 7, 6, 2) }
    if ($label -match '^1\.7\.([468])A$') { return [version]::new(1, 7, [int]$matches[1], 1) }
    $numeric = $null
    if ([version]::TryParse($label, [ref]$numeric)) { return $numeric }
    return $null
}

function ConvertFrom-WNChangelog {
    # CHANGELOG.md lines -> the sections of every version newer than $Since, without markdown noise
    param([string[]]$Lines, [version]$Since)
    $out = New-Object System.Collections.Generic.List[string]
    $take = $false
    foreach ($l in $Lines) {
        if ($l -match '^## \[([^\]]+)\]') {
            $v = ConvertTo-WNVersion $matches[1]
            $take = [bool]($v -and $v -gt $Since)
            if ($take) { $out.Add(($l -replace '^## ', '')) }
            continue
        }
        if ($l -match '^\[[^\]]+\]: ') { continue }
        if ($take) { $out.Add((($l -replace '\*\*', '') -replace '`', '')) }
    }
    # Drop the blank line that ends the last section
    while ($out.Count -and -not $out[$out.Count - 1].Trim()) { $out.RemoveAt($out.Count - 1) }
    return $out.ToArray()
}

function Get-WNInstallerRelease {
    param([hashtable]$Headers, [int]$TimeoutSec)
    $releases = Invoke-RestMethod -Uri "https://api.github.com/repos/$script:WNRepoSlug/releases?per_page=30" -Headers $Headers -TimeoutSec $TimeoutSec -UseBasicParsing
    $available = foreach ($release in $releases) {
        $version = ConvertTo-WNVersion $release.tag_name
        if (-not $version -or $release.draft -or $release.prerelease -or $release.tag_name -notmatch '^[vV]?[0-9.]+[A-D]?$') { continue }
        $setup = $release.assets | Where-Object {
            $_.state -eq 'uploaded' -and $_.name -match '^WinNow-([0-9.]+[A-D]?)-x64-setup\.exe$' -and
            (ConvertTo-WNVersion $Matches[1]) -eq $version
        } | Select-Object -First 1
        if (-not $setup) { continue }
        $sig = $release.assets | Where-Object { $_.state -eq 'uploaded' -and $_.name -ceq "$($setup.name).sig" } | Select-Object -First 1
        if (-not $sig) { continue }
        $base = "https://github.com/$script:WNRepoSlug/releases/download/$($release.tag_name)"
        $setupUrl = "$base/$($setup.name)"
        $sigUrl = "$base/$($sig.name)"
        if ($setup.browser_download_url -ine $setupUrl -or $sig.browser_download_url -ine $sigUrl) { continue }
        [pscustomobject]@{ Release = $release; Version = $version; Label = ($setup.name -replace '^WinNow-|-x64-setup\.exe$', ''); Setup = $setupUrl; Sig = $sigUrl }
    }
    $available | Sort-Object Version -Descending | Select-Object -First 1
}

function Test-WNInstallerStagePath {
    param([string]$Path, [string]$DataDir)
    if (-not $Path -or -not $DataDir) { return $false }
    $full = [IO.Path]::GetFullPath($Path)
    return ((Split-Path -Parent $full) -eq [IO.Path]::GetFullPath($DataDir).TrimEnd('\') -and
        (Split-Path -Leaf $full) -cmatch '^Winnow-setup-[0-9a-f]{32}$')
}

function Remove-WNInstallerStage {
    param([string]$Path, [string]$DataDir)
    if (-not (Test-WNInstallerStagePath $Path $DataDir)) { return }
    Remove-Item -LiteralPath (Join-Path $Path 'setup.exe'), (Join-Path $Path 'setup.exe.sig') -Force -ErrorAction SilentlyContinue
    if ((Test-Path -LiteralPath $Path -PathType Container) -and -not (Get-ChildItem -LiteralPath $Path -Force)) {
        Remove-Item -LiteralPath $Path -ErrorAction SilentlyContinue
    }
}

function Save-WNInstallerUpdate {
    param($Update)
    if (-not $WN.IsAdmin) { Write-WNStatus (T 'common.needAdmin') Error 'Update'; return $null }
    $stage = Join-Path $WN.DataDir ('Winnow-setup-' + [guid]::NewGuid().ToString('N'))
    try {
        if (-not $Update.Setup -or -not $Update.Sig) { throw (T 'au.unsigned') }
        $setup = Join-Path $stage 'setup.exe'
        [void](New-Item -ItemType Directory -Path $stage -ErrorAction Stop)
        Write-WNStatus (T 'au.downloading' $Update.Version) Step 'Update'
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $Update.Setup -OutFile $setup -UseBasicParsing -TimeoutSec 120 -ErrorAction Stop
        Invoke-WebRequest -Uri $Update.Sig -OutFile "$setup.sig" -UseBasicParsing -TimeoutSec 30 -ErrorAction Stop
        if (-not (Test-WNReleaseSignature $setup "$setup.sig" $script:WNReleaseKey)) { throw (T 'au.badSig') }
        if ($Update.Sha256 -and (Get-FileHash -LiteralPath $setup).Hash -ne $Update.Sha256) { throw (T 'au.packageChanged') }
        [pscustomobject]@{ Path = $stage; Hashes = (Get-WNTreeHashes $stage) }
    } catch {
        Remove-WNInstallerStage $stage $WN.DataDir
        Write-WNStatus (T 'au.failed' $_.Exception.Message $WN.Version) Error 'Update'
    }
}

function Start-WNInstallerUpdate {
    param($Update, $Staged)
    if (-not $WN.IsAdmin) { Write-WNStatus (T 'common.needAdmin') Error 'Update'; return $false }
    $stage = if ($Staged) { $Staged } else { Save-WNInstallerUpdate $Update }
    if (-not $stage -or -not (Test-WNInstallerStagePath $stage.Path $WN.DataDir)) { return $false }
    try {
        $setup = Join-Path $stage.Path 'setup.exe'
        if (-not (Test-WNReleaseSignature $setup "$setup.sig" $script:WNReleaseKey)) { throw (T 'au.badSig') }
        if ($Update.Sha256 -and (Get-FileHash -LiteralPath $setup).Hash -ne $Update.Sha256) { throw (T 'au.packageChanged') }
        $helper = Join-Path $WN.Root 'core\installer\Apply-WNInstallerUpdate.ps1'
        $mode = if ($WN.Gui) { 'GUI' } else { 'Terminal' }
        $lang = if ($WN.Lang -eq 'es') { 'es' } else { 'en' }
        $launcherId = 0
        [void][int]::TryParse($env:WINNOW_LAUNCHER_PID, [ref]$launcherId)
        $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"{0}"' -f $helper),
            '-StagePath', ('"{0}"' -f $stage.Path), '-OwnerId', $PID, '-LauncherId', $launcherId,
            '-Mode', $mode, '-Language', $lang)
        Start-Process -FilePath (Join-Path $PSHOME 'powershell.exe') -ArgumentList $arguments -WindowStyle Hidden -ErrorAction Stop
        return $true
    } catch {
        Remove-WNInstallerStage $stage.Path $WN.DataDir
        Write-WNStatus (T 'au.failed' $_.Exception.Message $WN.Version) Error 'Update'
        return $false
    }
}


function Get-WNUpdateInfo {
    # Asks GitHub for the latest release. Never throws: $null when offline, otherwise
    # @{ Newer; Version; Tag; Url; Zip; Notes } where Notes are the CHANGELOG sections since this version.
    param([int]$TimeoutSec = 5)
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
        $headers = @{ 'User-Agent' = 'Winnow'; 'Accept' = 'application/vnd.github+json' }
        $installer = $null
        if ($WN.Installer) {
            $installer = Get-WNInstallerRelease -Headers $headers -TimeoutSec $TimeoutSec
            if (-not $installer) { return [pscustomobject]@{ Newer = $false; Version = $WN.Version } }
            $rel = $installer.Release
        } else {
            $rel = Invoke-RestMethod -Uri "https://api.github.com/repos/$script:WNRepoSlug/releases/latest" -Headers $headers -TimeoutSec $TimeoutSec -UseBasicParsing
        }
        $latest = ConvertTo-WNVersion $rel.tag_name
        # The package carries both editions; it is as new as the newer of the two labels
        $current = @((ConvertTo-WNVersion $WN.BuildVersion), (ConvertTo-WNVersion $WN.Version), (ConvertTo-WNVersion $WN.GuiVersion)) |
            Sort-Object -Descending | Select-Object -First 1
        $display = if ($latest -and $latest.Major -eq 1 -and $latest.Minor -eq 7 -and $latest.Build -eq 6 -and $latest.Revision -ge 2) { '1.7.6B' }
            elseif ($latest -eq [version]'1.7.6.1') { '1.7.6A' }
            elseif ($latest -and $latest.Major -eq 1 -and $latest.Minor -eq 8 -and $latest.Build -in 0..3 -and $latest.Revision -eq 1) { '1.8' + 'ABCD'[$latest.Build] }
            elseif ($installer) { $installer.Label }
            else { $rel.tag_name -replace '^[vV]', '' }
        $manifest = if ($latest -and $current -and $latest -ge $current) {
            Get-WNReleaseManifest -Release $rel -Headers $headers -TimeoutSec $TimeoutSec
        }
        $hash = if ($installer) { $manifest.SetupHash } else { $manifest.ZipHash }
        if ($manifest -and $hash -notmatch '^[0-9a-fA-F]{64}$') { throw (T 'au.badSig') }
        $changedBuild = $latest -eq $current -and $manifest -and (Get-WNBuildFingerprint $WN.Root) -ne $manifest.ContentHash
        $newer = [bool]($latest -and $current -and ($latest -gt $current -or $changedBuild))
        Write-WNLog "Update check: latest $($rel.tag_name), installed $($WN.Version), newer=$newer" -Component 'Update'
        $notes = @()
        if ($newer) {
            try {
                $md = Invoke-RestMethod -Uri "https://raw.githubusercontent.com/$script:WNRepoSlug/$($rel.tag_name)/CHANGELOG.md" -Headers @{ 'User-Agent' = 'Winnow' } -TimeoutSec $TimeoutSec -UseBasicParsing
                $notes = ConvertFrom-WNChangelog ($md -split "`r?`n") $current
            } catch { }
            # Older tags may not have a CHANGELOG; the release text is the fallback
            if (-not $notes.Count) { $notes = @("$($rel.body)" -split "`r?`n" | Where-Object { $_ -notmatch '^\s*!\[' }) }
            if ($display -eq $WN.Version) { $notes = @(T 'au.sameBuild' $display) + @('') + $notes }
        }
        $zipAsset = $null
        if ($installer) {
            $signature = $installer.Sig
        } else {
            $zipAsset = ($rel.assets | Where-Object { $_.name -eq 'Winnow.zip' } | Select-Object -First 1).browser_download_url
            $signature = ($rel.assets | Where-Object { $_.name -eq 'Winnow.zip.sig' } | Select-Object -First 1).browser_download_url
        }
        return [pscustomobject]@{
            Newer   = $newer
            Version = $display
            Identity = if ($manifest) { "$($rel.tag_name)/$($manifest.ContentHash)" } else { $display }
            Sha256 = $hash
            Tag     = $rel.tag_name
            Url     = $rel.html_url
            Setup   = $installer.Setup
            Zip     = $zipAsset
            Sig     = $signature
            Notes   = @($notes)
        }
    } catch {
        Write-WNLog "Update check failed: $($_.Exception.Message)" -Level WARN -Component 'Update'
        return $null
    }
}

function Get-WNTreeHashes {
    # SHA256 of every file under a folder, keyed by its relative path
    param([Parameter(Mandatory)][string]$Path)
    $h = @{}
    $cut = ([IO.Path]::GetFullPath($Path).TrimEnd('\')).Length + 1
    foreach ($f in Get-ChildItem -LiteralPath $Path -Recurse -File -Force) { $h[$f.FullName.Substring($cut)] = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash }
    return $h
}

function Save-WNUpdate {
    # Downloads and unpacks the release in %TEMP%. Returns @{ Path; Hashes } (Hashes are checked again before the
    # files are installed), or $null; this copy is not touched yet.
    param([Parameter(Mandatory)]$Update)
    if ($WN.Installer) { return (Save-WNInstallerUpdate $Update) }
    if (-not $Update.Zip) { Write-WNStatus (T 'au.failed' 'Winnow.zip' $WN.Version) Error 'Update'; return $null }
    $tmp = Join-Path $env:TEMP ("Winnow-update-" + [guid]::NewGuid().ToString('N'))
    $zip = "$tmp.zip"
    try {
        Write-WNStatus (T 'au.downloading' $Update.Version) Step 'Update'
        $ProgressPreference = 'SilentlyContinue'
        if (-not $Update.Sig) { throw (T 'au.unsigned') }
        Invoke-WebRequest -Uri $Update.Zip -OutFile $zip -UseBasicParsing -TimeoutSec 120 -ErrorAction Stop
        Invoke-WebRequest -Uri $Update.Sig -OutFile "$zip.sig" -UseBasicParsing -TimeoutSec 30 -ErrorAction Stop
        if (-not (Test-WNReleaseSignature $zip "$zip.sig" $script:WNReleaseKey)) { throw (T 'au.badSig') }
        if ($Update.Sha256 -and (Get-FileHash -LiteralPath $zip).Hash -ne $Update.Sha256) { throw (T 'au.packageChanged') }
        Expand-Archive -LiteralPath $zip -DestinationPath $tmp -ErrorAction Stop
        if (-not (Test-Path -LiteralPath (Join-Path $tmp 'Winnow.ps1') -PathType Leaf)) { throw 'Winnow.ps1 is missing from the package' }
        Get-ChildItem $tmp -Recurse -File | Unblock-File -ErrorAction SilentlyContinue
        return [pscustomobject]@{ Path = $tmp; Hashes = (Get-WNTreeHashes $tmp) }
    } catch {
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
        Write-WNStatus (T 'au.failed' $_.Exception.Message $WN.Version) Error 'Update'
        return $null
    } finally {
        Remove-Item -LiteralPath $zip, "$zip.sig" -Force -ErrorAction SilentlyContinue
    }
}

function Install-WNUpdate {
    # Puts a release in place of this copy: downloads it first unless -Staged gives what Save-WNUpdate returned.
    # Every top-level file and folder the package brings is set aside before the copy and put back if anything
    # fails, so a failed update never leaves a mix of two versions.
    param([Parameter(Mandatory)]$Update, [string]$Root = $WN.Root, $Staged)
    if ($WN.DryRun) { Write-WNStatus (T 'au.dry' $Update.Version) Dry 'Update'; return $false }
    if ($WN.Installer) { return (Start-WNInstallerUpdate $Update $Staged) }
    $stage = if ($Staged) { $Staged } else { Save-WNUpdate $Update }
    if (-not $stage -or -not (Test-Path -LiteralPath (Join-Path $stage.Path 'Winnow.ps1') -PathType Leaf)) { return $false }
    $tmp = $stage.Path
    $stamp = Get-Date -Format 'yyyyMMddHHmmss'
    $moved = @(); $added = @()
    try {
        # The staged files waited in a folder this user can write: install them only if they are unchanged
        $now = Get-WNTreeHashes $tmp
        $changed = @($stage.Hashes.Keys | Where-Object { $now[$_] -ne $stage.Hashes[$_] })
        if ($now.Count -ne $stage.Hashes.Count -or $changed.Count) { throw (T 'au.tampered') }
        $items = @(Get-ChildItem -LiteralPath $tmp -Force | ForEach-Object Name)
        $added = @($items | Where-Object { -not (Test-Path -LiteralPath (Join-Path $Root $_)) })
        foreach ($n in $items) {
            if ($n -in $added) { continue }
            Rename-Item -LiteralPath (Join-Path $Root $n) -NewName "$n.old-$stamp" -ErrorAction Stop
            $moved += $n
        }
        foreach ($n in $items) {
            Copy-Item -LiteralPath (Join-Path $tmp $n) -Destination $Root -Recurse -Force -ErrorAction Stop
        }
        foreach ($n in $moved) { Remove-Item -LiteralPath (Join-Path $Root "$n.old-$stamp") -Recurse -Force -ErrorAction SilentlyContinue }
        Write-WNStatus (T 'au.done' $Update.Version) Ok 'Update'
        return $true
    } catch {
        foreach ($n in $moved + $added) {
            $new = Join-Path $Root $n
            if (Test-Path -LiteralPath $new) { Remove-Item -LiteralPath $new -Recurse -Force -ErrorAction SilentlyContinue }
        }
        foreach ($n in $moved) { Rename-Item -LiteralPath (Join-Path $Root "$n.old-$stamp") -NewName $n -ErrorAction SilentlyContinue }
        Write-WNStatus (T 'au.failed' $_.Exception.Message $WN.Version) Error 'Update'
        return $false
    } finally {
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Get-WNLaunchArgs {
    # powershell.exe arguments that start this copy in a given mode: the one place every relaunch builds them
    param([Parameter(Mandatory)][ValidateSet('GUI', 'Terminal')][string]$Mode, [string]$Lang = $WN.Lang, [switch]$NoUpdateCheck)
    $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$(Join-Path $WN.Root 'Winnow.ps1')`"", "-$Mode")
    if ($Mode -eq 'GUI') { $a = @('-STA') + $a + '-NoElevate' }
    if ($Lang) { $a += '-Lang', $Lang }
    if ($WN.DryRun) { $a += '-DryRun' }
    if ($NoUpdateCheck) { $a += '-NoUpdateCheck' }
    return $a
}

function Restart-WNApp {
    # Starts the (updated) copy again with the same language and mode; this process should exit after it
    param([switch]$Gui)
    if ($WN.Installer) { return }
    $mode = if ($Gui) { 'GUI' } else { 'Terminal' }
    Start-Process powershell.exe -ArgumentList (Get-WNLaunchArgs $mode -NoUpdateCheck) -WindowStyle $(if ($Gui) { 'Minimized' } else { 'Normal' })
}

function Get-WNSkipUpdateKey {
    if ($WN.Installer) { 'SkipInstallerVersion' } else { 'SkipVersion' }
}

function Show-WNUpdatePrompt {
    # Terminal: release notes and the three choices. Returns $true when WinNow was updated (caller restarts).
    param([Parameter(Mandatory)]$Update)
    Write-WNHeader (T 'au.title' $Update.Version)
    Write-Host ('  ' + (T 'au.versions' $WN.Version $Update.Version)) -ForegroundColor White
    Write-Host ''
    Write-Host ('  ' + (T 'au.notes')) -ForegroundColor Cyan
    $max = 34
    foreach ($l in @($Update.Notes | Select-Object -First $max)) {
        $color = if ($l -match '^\[') { 'Yellow' } elseif ($l -match '^###') { 'Cyan' } else { 'Gray' }
        Write-Host "   $($l -replace '^### ', '')" -ForegroundColor $color
    }
    if (@($Update.Notes).Count -gt $max) { Write-Host ('   ' + (T 'au.more' $Update.Url)) -ForegroundColor DarkGray }
    Write-Host ''
    Write-Host ('   1) ' + (T 'au.optUpdate' $Update.Version)) -ForegroundColor Green
    Write-Host ('   2) ' + (T 'au.optKeep' $WN.Version))
    Write-Host ('   3) ' + (T 'au.optSkip'))
    Write-Host ''
    $choice = $null
    if ($WN.Interactive) {
        Write-Host ('  ' + (T 'au.prompt')) -ForegroundColor Yellow -NoNewline
        Clear-WNKeyBuffer
        while (-not $choice) {
            $k = Read-WNKey
            if ("$($k.KeyChar)" -in '1', '2', '3') { $choice = "$($k.KeyChar)" }
            elseif ($k.Key -in 'Escape', 'Enter') { $choice = '2' }
        }
        Write-Host " $choice"
    } else {
        $choice = Read-Host ('  ' + (T 'au.prompt'))
    }
    switch ($choice) {
        '1' { $ok = Install-WNUpdate $Update; if (-not $ok) { Wait-WNKey }; return $ok }
        '3' { Save-WNSetting (Get-WNSkipUpdateKey) $Update.Identity; Write-WNStatus (T 'au.skipped' $Update.Version) Info 'Update'; Wait-WNKey }
    }
    return $false
}

function Invoke-WNUpdateCheck {
    # Startup (quiet unless there is something new) or manual (-Manual reports every outcome).
    # Returns $true when WinNow was updated and must restart.
    param([switch]$Manual)
    if ($Manual) { Write-WNHeader (T 'main.update') }
    Write-WNStatus (T 'au.checking') Info 'Update'
    $u = Get-WNUpdateInfo
    if (-not $u) { if ($Manual) { Write-WNStatus (T 'au.offline') Warn 'Update'; Wait-WNKey }; return $false }
    if (-not $u.Newer) { if ($Manual) { Write-WNStatus (T 'au.upToDate' $WN.Version) Ok 'Update'; Wait-WNKey }; return $false }
    if (-not $Manual -and (Get-WNSettings).(Get-WNSkipUpdateKey) -eq $u.Identity) { return $false }
    return (Show-WNUpdatePrompt $u)
}

function Test-WNTempCopy {
    # True for a copy the one-line launcher extracted below %TEMP% (replaced on every run, safe to remove)
    $temp = [IO.Path]::GetFullPath($env:TEMP).TrimEnd('\')
    $root = [IO.Path]::GetFullPath($WN.Root).TrimEnd('\')
    return ($root.StartsWith("$temp\", [StringComparison]::OrdinalIgnoreCase) -and (Test-Path -LiteralPath (Join-Path $root 'Winnow.ps1')))
}

function New-WNShortcut {
    # Desktop shortcut with the WinNow logo that opens this copy directly. A copy started by the one-line
    # launcher lives in %TEMP% (replaced on every run), so it is first copied to a permanent folder.
    param(
        [string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'Programs\Winnow'),
        [string]$Path = (Join-Path ([Environment]::GetFolderPath('Desktop')) 'WinNow.lnk')
    )
    $target = if (Test-WNTempCopy) { $InstallDir } else { $WN.Root }
    if ($WN.DryRun) { Write-WNStatus (T 'sc.dry' $Path (Join-Path $target 'Winnow.ps1')) Dry 'Shortcut'; return $true }
    try {
        if ($target -ne $WN.Root) {
            Write-WNStatus (T 'sc.copying' $target) Step 'Shortcut'
            if (-not (Test-Path $target)) { New-Item -ItemType Directory -Path $target -Force | Out-Null }
            # Same idea as the updater: code folders replaced as a whole, nothing stale left behind
            foreach ($d in 'core', 'modules', 'gui', 'config') { Remove-Item (Join-Path $target $d) -Recurse -Force -ErrorAction SilentlyContinue }
            Copy-Item -Path (Join-Path $WN.Root '*') -Destination $target -Recurse -Force -ErrorAction Stop
        }
        $shell = New-Object -ComObject WScript.Shell
        $s = $shell.CreateShortcut($Path)
        $s.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $s.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$(Join-Path $target 'Winnow.ps1')`""
        $s.WorkingDirectory = $target
        $theme = Get-WNEffectiveTheme (Get-WNSettings).GuiTheme
        $ico = Join-Path $target "LOGO\$(if ($theme -eq 'Navidad') { 'Winnow_navidad.ico' } else { 'Winnow.ico' })"
        if (Test-Path $ico) { $s.IconLocation = "$ico,0" }
        $s.Description = 'WinNow'
        $s.Save()
        Write-WNStatus (T 'sc.done' $Path) Ok 'Shortcut'
        return $true
    } catch {
        Write-WNStatus (T 'sc.failed' $_.Exception.Message) Error 'Shortcut'
        return $false
    }
}

function Show-WNShortcutOffer {
    # Asked once, on the first interactive start; K in the main menu creates it later
    Write-WNHeader (T 'sc.title')
    Write-Host ('  ' + (T 'sc.offerNote')) -ForegroundColor DarkGray
    Write-Host ''
    if (Read-WNConfirm (T 'sc.ask') -DefaultYes) { [void](New-WNShortcut); Wait-WNKey }
    Save-WNSetting 'ShortcutAsked' $true
}

function Get-WNInstallDir { Join-Path $env:LOCALAPPDATA 'Programs\Winnow' }

function Test-WNManagedCopy {
    # Copies WinNow itself put on this PC (the download in %TEMP% or the shortcut copy); only these are ever deleted
    if (Test-WNTempCopy) { return $true }
    $install = [IO.Path]::GetFullPath((Get-WNInstallDir)).TrimEnd('\')
    return ([IO.Path]::GetFullPath($WN.Root).TrimEnd('\') -eq $install)
}

function Register-WNInstance {
    # Copies WinNow may delete on exit note every WinNow process running from them (one empty file per PID),
    # so the delete waits for all of them however they were started
    if (-not (Test-WNManagedCopy)) { return }
    $dir = Join-Path $WN.Root '.instances'
    try { New-Item -ItemType File -Path (Join-Path $dir "$PID") -Force | Out-Null } catch { }
}

function Remove-WNPathsOnExit {
    # A hidden helper waits until no WinNow process registered in these folders is alive (30 minutes at most),
    # then deletes the folders.
    param([Parameter(Mandatory)][string[]]$Paths)
    $list = ($Paths | ForEach-Object { "'" + ($_ -replace "'", "''") + "'" }) -join ', '
    $cmd = @"
`$dirs = @($list)
`$end = (Get-Date).AddMinutes(30)
do {
    Start-Sleep -Seconds 2
    `$busy = @(foreach (`$d in `$dirs) {
        Get-ChildItem -LiteralPath (Join-Path `$d '.instances') -Name -ErrorAction SilentlyContinue |
            Where-Object { `$_ -match '^\d+$' -and `$_ -ne "`$PID" -and (Get-Process -Id `$_ -ErrorAction SilentlyContinue | Where-Object { `$_.ProcessName -in 'powershell', 'pwsh' }) }
    })
} while (`$busy.Count -and (Get-Date) -lt `$end)
foreach (`$d in `$dirs) { Remove-Item -LiteralPath `$d -Recurse -Force -ErrorAction SilentlyContinue }
"@
    $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($cmd))
    Start-Process powershell.exe -ArgumentList '-NoProfile', '-NonInteractive', '-EncodedCommand', $enc -WindowStyle Hidden -WorkingDirectory $env:SystemRoot
    Write-WNLog "Scheduled for removal after exit: $($Paths -join '; ')" -Component 'Cleanup'
}

function Uninstall-WNLocalCopy {
    # "No" on exit: remove what WinNow put on this PC, like an uninstall: the download in %TEMP%, the shortcut
    # copy in %LOCALAPPDATA%\Programs\Winnow and its desktop shortcut. Logs and backups in ProgramData are kept.
    $install = [IO.Path]::GetFullPath((Get-WNInstallDir)).TrimEnd('\')
    $dirs = @()
    if (Test-WNTempCopy) { $dirs += [IO.Path]::GetFullPath($WN.Root).TrimEnd('\') }
    if (Test-Path -LiteralPath (Join-Path $install 'Winnow.ps1')) { $dirs += $install }
    $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'WinNow.lnk'
    $ourLnk = $false
    if (Test-Path -LiteralPath $lnk) {
        try { $ourLnk = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk).Arguments.IndexOf($install, [StringComparison]::OrdinalIgnoreCase) -ge 0 } catch { }
    }
    if ($WN.DryRun) {
        foreach ($d in $dirs) { Write-WNStatus (T 'dl.dryDelete' $d) Dry 'Cleanup' }
        if ($ourLnk) { Write-WNStatus (T 'dl.dryDelete' $lnk) Dry 'Cleanup' }
        return
    }
    if ($ourLnk) { Remove-Item -LiteralPath $lnk -Force -ErrorAction SilentlyContinue }
    if ($dirs) { Remove-WNPathsOnExit -Paths $dirs }
    Save-WNSetting 'ShortcutAsked' $false
}

function Show-WNExitPrompt {
    # On exit, while there is no desktop shortcut yet (or from the download in %TEMP%): Yes = create it and keep
    # the files, No = remove WinNow's own copies. A folder you extracted yourself is never deleted, and No is
    # remembered for it. Skipped when another WinNow process takes over from these files (update restart).
    # -Owner: the window the dialogs belong to (the GUI asks while it is closing).
    param([switch]$Gui, $Owner)
    if ($WN.Handoff -or $WN.Installer) { return }
    $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'WinNow.lnk'
    if (-not (Test-WNTempCopy) -and (Test-Path -LiteralPath $lnk)) { return }
    $managed = Test-WNManagedCopy
    $dir = [IO.Path]::GetFullPath($WN.Root).TrimEnd('\')
    if (-not $managed -and (Get-WNSettings).ShortcutDeclined -eq $dir) { return }
    $target = if (Test-WNTempCopy) { Get-WNInstallDir } else { $dir }
    $box = {
        param($text, $buttons = 'OK', $icon = 'Information')
        if ($Owner) { [Windows.MessageBox]::Show($Owner, $text, 'WinNow', $buttons, $icon) } else { [Windows.MessageBox]::Show($text, 'WinNow', $buttons, $icon) }
    }
    $no = if ($managed) { @{ Label = (T 'dl.delete'); Value = 'no'; Icon = 'E74D'; Hint = (T 'dl.deleteHint' (Get-WNInstallDir)) } }
          else { @{ Label = (T 'dl.no'); Value = 'no'; Icon = 'E711'; Hint = (T 'dl.noHint') } }
    $items = @(@{ Label = (T 'dl.shortcut'); Value = 'shortcut'; Icon = 'E71B'; Hint = (T 'dl.shortcutHint' $target) }, $no)
    # The window has its own closing dialog: same choices, and the result is shown in it
    if ($Gui -and (Get-Command Show-WNGuiExitDialog -ErrorAction SilentlyContinue)) {
        $act = { param($c) Invoke-WNExitChoice $c $managed $dir }
        # If the dialog cannot be built, the plain question below still asks
        try { Show-WNGuiExitDialog -Owner $Owner -Title (T 'dl.title') -Text (T 'dl.text' $dir) -Items $items -KeepLabel (T 'dl.keep') -Act $act; return }
        catch { Write-WNLog "Exit dialog failed: $($_.Exception.Message)" -Level WARN -Component 'Gui' }
    }
    if ($Gui) {
        $msg = if ($managed) { T 'dl.gui' $dir (Get-WNInstallDir) } else { T 'dl.guiOwn' $dir }
        $choice = @{ Yes = 'shortcut'; No = 'no' }["$(& $box $msg 'YesNo' 'Question')"]
    } else {
        $choice = Show-WNMenu -Title (T 'dl.title') -Subtitle (T 'dl.text' $dir) -Items $items -BackLabel (T 'dl.keep')
    }
    $msg = Invoke-WNExitChoice $choice $managed $dir
    if ($Gui) { if ($msg) { [void](& $box $msg) } }
    elseif ($choice -eq 'shortcut') { Wait-WNKey }
    elseif ($msg) { Write-WNStatus $msg Ok 'Cleanup' }
}

function Invoke-WNExitChoice {
    # Does what the exit question chose. Returns the sentence to show the user, or $null when there is nothing to say.
    param([string]$Choice, [bool]$Managed, [string]$Dir)
    if ($Choice -eq 'shortcut') {
        $ok = New-WNShortcut
        if ($ok) { Save-WNSetting 'ShortcutAsked' $true }
        if (-not $ok) { return (T 'sc.failedGui') }
        if ($WN.DryRun) { return (T 'sc.dryGui') }
        return (T 'dl.shortcutDone')
    }
    if ($Choice -eq 'no' -and -not $Managed) { Save-WNSetting 'ShortcutDeclined' $Dir; return $null }
    if ($Choice -eq 'no') {
        Uninstall-WNLocalCopy
        if (-not $WN.DryRun) { return (T 'dl.deleting') }
    }
    return $null
}
