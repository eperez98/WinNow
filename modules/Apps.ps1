# modules/Apps.ps1
# App Manager: install / uninstall / upgrade from the catalog with winget (Chocolatey fallback).

$script:WingetCommon = @('--accept-source-agreements', '--disable-interactivity')
# winget exit codes that mean "nothing to do" rather than failure
$script:WingetAlreadyInstalled = @(-1978335189, -1978335135)   # 0x8A15002B, 0x8A150061

function Invoke-WNWinget {
    param([Parameter(Mandatory)][string[]]$Arguments)
    $wg = Find-WNWinget
    if (-not $wg) { Write-WNStatus (T 'apps.noWinget') Error 'Apps'; return -1 }
    return (Invoke-WNNative -FilePath $wg -ArgumentList ($Arguments + $script:WingetCommon) -Component 'Apps')
}

function Get-WNInstalledAppIds {
    param([switch]$Refresh)
    # The leading comma returns the set itself; a bare return would unroll it into a fixed-size array
    if (-not $Refresh -and $WN.Cache.ContainsKey('InstalledApps')) { return ,$WN.Cache.InstalledApps }
    $set = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $wg = Find-WNWinget
    if ($wg) {
        Write-WNStatus (T 'apps.reading') Info 'Apps'
        $tmp = Join-Path $env:TEMP "winnow_export_$PID.json"
        # Only the winget source: the catalog's IDs live there, while the Store source looks every package up online
        # (minutes on some PCs). A winget that hangs is stopped after 90 s.
        $proc = Start-Process -FilePath $wg -ArgumentList @('export', '-o', "`"$tmp`"", '--source', 'winget', '--accept-source-agreements', '--disable-interactivity') -WindowStyle Hidden -PassThru
        if (-not $proc.WaitForExit(90000)) { try { $proc.Kill() } catch { }; Write-WNLog 'winget export did not finish in 90 s' -Level WARN -Component 'Apps' }
        if (Test-Path $tmp) {
            try {
                $data = Get-Content $tmp -Raw | ConvertFrom-Json
                foreach ($src in $data.Sources) { foreach ($p in $src.Packages) { [void]$set.Add($p.PackageIdentifier) } }
            } catch { Write-WNLog "winget export parse failed: $_" -Level WARN -Component 'Apps' }
            Remove-Item $tmp -Force -ErrorAction SilentlyContinue
        }
        Write-WNLog "Installed apps read: $($set.Count)" -Component 'Apps'
        # Kept for the next start; a failed read falls back to the last list instead of showing nothing installed
        $cache = Join-Path $WN.DataDir 'installed-apps.json'
        if ($set.Count) { try { ConvertTo-Json @($set) | Set-Content $cache -Encoding UTF8 } catch { } }
        else { $set = Get-WNInstalledAppCache }
    }
    $WN.Cache.InstalledApps = $set
    return ,$set
}

function Get-WNInstalledAppCache {
    # The installed-app list saved by the last winget read (empty set when there is none)
    $set = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $cache = Join-Path $WN.DataDir 'installed-apps.json'
    if (Test-Path $cache) { try { foreach ($id in (Get-Content $cache -Raw | ConvertFrom-Json)) { [void]$set.Add([string]$id) } } catch { } }
    return ,$set
}

function Install-WNChoco {
    if (Get-Command choco.exe -ErrorAction SilentlyContinue) { return $true }
    Write-Host ('  ' + (T 'apps.chocoMissing')) -ForegroundColor Yellow
    if (-not (Read-WNConfirm (T 'apps.chocoAsk'))) { return $false }
    if ($WN.DryRun) { Write-WNStatus (T 'apps.chocoDry') Dry 'Apps'; return $true }
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
        Invoke-Expression ((New-Object Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
        $env:Path += ";$env:ProgramData\chocolatey\bin"
        return [bool](Get-Command choco.exe -ErrorAction SilentlyContinue)
    } catch {
        Write-WNStatus (T 'apps.chocoFail' $_.Exception.Message) Error 'Apps'
        return $false
    }
}

function Install-WNApps {
    param([Parameter(Mandatory)][object[]]$Apps)
    if (-not (Start-WNChange -Label 'install apps' -Apps -Items @($Apps | ForEach-Object Winget))) { return }
    $installed = Get-WNInstalledAppIds
    $useChoco = -not (Find-WNWinget)
    if ($useChoco -and -not (Install-WNChoco)) { return }

    $i = 0; $ok = 0; $skip = 0
    foreach ($a in $Apps) {
        $i++
        Write-Host ''
        Write-Host ("  [{0}/{1}] {2}" -f $i, $Apps.Count, $a.Name) -ForegroundColor White
        if ($installed.Contains($a.Winget)) { Write-WNStatus (T 'apps.already' $a.Name) Skip 'Apps'; $skip++; continue }
        if ($useChoco) {
            if (-not $a.Choco -or $a.Choco -eq 'na') { Write-WNStatus (T 'apps.noChoco' $a.Name) Skip 'Apps'; $skip++; continue }
            $code = Invoke-WNNative -FilePath 'choco' -ArgumentList @('install', $a.Choco, '-y', '--no-progress') -Component 'Apps'
        } else {
            $code = Invoke-WNWinget @('install', '--id', $a.Winget, '-e', '--source', 'winget', '--accept-package-agreements', '--silent')
        }
        if ($code -in 0, 3010, 1641) { Write-WNStatus (T 'apps.installed' $a.Name) Ok 'Apps'; $ok++; if (-not $WN.DryRun) { [void]$installed.Add($a.Winget) } }
        elseif ($code -in $script:WingetAlreadyInstalled) { Write-WNStatus (T 'apps.already' $a.Name) Skip 'Apps'; $skip++ }
        else { Write-WNStatus (T 'apps.installFail' $a.Name $code) Error 'Apps' }
    }
    Write-Host ''
    Write-Host ('  ' + (T 'apps.summary' $ok $skip ($Apps.Count - $ok - $skip) $Apps.Count)) -ForegroundColor Cyan
}

function Uninstall-WNApps {
    param([Parameter(Mandatory)][object[]]$Apps)
    if (-not (Start-WNChange -Label 'uninstall apps' -Apps -Items @($Apps | ForEach-Object Winget))) { return }
    $installed = Get-WNInstalledAppIds
    $i = 0
    foreach ($a in $Apps) {
        $i++
        Write-Host ''
        Write-Host ("  [{0}/{1}] {2}" -f $i, $Apps.Count, $a.Name) -ForegroundColor White
        if (-not $installed.Contains($a.Winget)) { Write-WNStatus (T 'apps.notInstalled' $a.Name) Skip 'Apps'; continue }
        $code = Invoke-WNWinget @('uninstall', '--id', $a.Winget, '-e', '--silent')
        if ($code -eq 0) { Write-WNStatus (T 'apps.uninstalled' $a.Name) Ok 'Apps'; if (-not $WN.DryRun) { [void]$installed.Remove($a.Winget) } }
        else { Write-WNStatus (T 'apps.uninstallFail' $a.Name $code) Error 'Apps' }
    }
}


function ConvertFrom-WNAppUpgradeTable {
    param([string[]]$Lines)
    $lines = @($Lines | ForEach-Object { ($_ -split [char]13)[-1] })
    $separator = [Array]::FindIndex([string[]]$lines, [Predicate[string]]{ param($line) $line -match '^-{10,}\s*$' })
    if ($separator -lt 1) { return }
    $columns = @([regex]::Matches($lines[$separator - 1], '(?<!\S)\S+(?: \S+)*') | ForEach-Object Index)
    if ($columns.Count -lt 4) { return }
    foreach ($line in $lines | Select-Object -Skip ($separator + 1)) {
        if ($line.Length -le $columns[3]) { continue }
        $id = $line.Substring($columns[1], $columns[2] - $columns[1]).Trim()
        $installed = $line.Substring($columns[2], $columns[3] - $columns[2]).Trim()
        $end = if ($columns.Count -gt 4) { [Math]::Min($line.Length, $columns[4]) } else { $line.Length }
        $available = $line.Substring($columns[3], $end - $columns[3]).Trim()
        if ($id -notmatch '^[A-Za-z0-9][A-Za-z0-9._+~-]*$' -or -not $installed -or -not $available -or
            $id.EndsWith('...') -or $available -match '^[-/]|[\s"\u2026]' -or $available.EndsWith('...')) { continue }
        [pscustomobject]@{ Id = $id; Name = $line.Substring(0,$columns[1]).Trim(); Version = $installed; Available = $available }
    }
}

function Get-WNAppUpgrades {
    $winget = Find-WNWinget
    if (-not $winget) { return [pscustomobject]@{ Items = @(); Error = (T 'apps.noWinget') } }
    $start = [Diagnostics.ProcessStartInfo]::new()
    $start.FileName = $winget
    $start.Arguments = 'upgrade --source winget --accept-source-agreements --disable-interactivity'
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $start.StandardOutputEncoding = [Text.Encoding]::UTF8
    $process = $null
    try {
        $process = [Diagnostics.Process]::Start($start)
        $output = $process.StandardOutput.ReadToEndAsync()
        $errors = $process.StandardError.ReadToEndAsync()
        if (-not $process.WaitForExit(65000)) {
            $process.Kill()
            return [pscustomobject]@{ Items = @(); Error = (T 'appUpdates.timeout') }
        }
        if ($process.ExitCode -ne 0 -and $process.ExitCode -notin $script:WingetAlreadyInstalled) {
            throw "WinGet exited with $($process.ExitCode): $($errors.GetAwaiter().GetResult())"
        }
        $items = @(ConvertFrom-WNAppUpgradeTable ($output.GetAwaiter().GetResult() -split '\r?\n') | Sort-Object Id -Unique | Sort-Object Name)
        [pscustomobject]@{ Items = $items; Error = '' }
    } catch {
        Write-WNLog $_.Exception.Message -Level WARN -Component 'Apps'
        [pscustomobject]@{ Items = @(); Error = (T 'appUpdates.scanFailed') }
    } finally {
        if ($process) { $process.Dispose() }
    }
}

function Update-WNAppPackages {
    param([object[]]$Packages)
    if (-not $Packages.Count) { return }
    $i = 0; $ok = 0; $failed = 0
    foreach ($package in $Packages) {
        $i++
        if (Get-Command Write-WNStep -ErrorAction SilentlyContinue) { Write-WNStep $i $Packages.Count $package.Name }
        else { Write-Host "  [$i/$($Packages.Count)] $($package.Name)" -ForegroundColor White }
        $code = Invoke-WNWinget @('upgrade','--id',$package.Id,'--exact','--source','winget',
            '--version',$package.Available,'--accept-package-agreements','--silent')
        if ($code -in 0, 3010, 1641) { Write-WNStatus (T 'apps.upgraded' $package.Name) Ok 'Apps'; $ok++ }
        elseif ($code -in $script:WingetAlreadyInstalled) { Write-WNStatus (T 'apps.upToDate' $package.Name) Skip 'Apps'; $ok++ }
        else { Write-WNStatus (T 'apps.upgradeFail' $package.Name $code) Error 'Apps'; $failed++ }
    }
    Write-Host ('  ' + (T 'apps.upgradeSummary' $ok $failed $Packages.Count)) -ForegroundColor Cyan
}

function Update-WNAllApps {
    $scan = Get-WNAppUpgrades
    if ($scan.Error) { Write-WNStatus $scan.Error Error 'Apps'; return }
    if (-not $scan.Items.Count) { Write-WNStatus (T 'apps.upgradeNone') Ok 'Apps'; return }
    Update-WNAppPackages -Packages $scan.Items
}


function ConvertFrom-WNWingetTable {
    # Parses winget's text table (search/list). Column starts come from the header words, which
    # winget localizes, so they are found by position rather than by name.
    # shortcut: wide (CJK) characters shift columns; switch to the Microsoft.WinGet.Client module if that matters.
    param([string[]]$Lines)
    $Lines = @($Lines | ForEach-Object { ($_ -split "`r")[-1] })
    $dash = [Array]::FindIndex([string[]]$Lines, [Predicate[string]] { param($l) $l -match '^-{10,}$' })
    if ($dash -lt 1 -or $dash -ge $Lines.Count - 1) { return }
    $starts = @([regex]::Matches($Lines[$dash - 1], '\S+') | ForEach-Object Index)
    if ($starts.Count -lt 3) { return }
    foreach ($l in $Lines[($dash + 1)..($Lines.Count - 1)]) {
        if ($l.Length -le $starts[2]) { continue }
        $id = $l.Substring($starts[1], $starts[2] - $starts[1]).Trim()
        # Ids cut with an ellipsis (narrow output) cannot be installed
        if (-not $id -or $id -match '\s' -or $id.EndsWith([string][char]0x2026)) { continue }
        $verEnd = if ($starts.Count -gt 3 -and $l.Length -gt $starts[3]) { $starts[3] } else { $l.Length }
        [pscustomobject]@{
            Name    = $l.Substring(0, $starts[1]).Trim()
            Id      = $id
            Version = $l.Substring($starts[2], $verEnd - $starts[2]).Trim()
        }
    }
}

function Search-WNWinget {
    # Returns catalog-shaped app objects so Show-WNAppList / Install-WNApps can use them as is
    param([Parameter(Mandatory)][string]$Query)
    $wg = Find-WNWinget
    if (-not $wg) { Write-WNStatus (T 'apps.noWinget') Error 'Apps'; return }
    Write-WNStatus (T 'apps.searching' $Query) Info 'Apps'
    $enc = [Console]::OutputEncoding
    try {
        [Console]::OutputEncoding = [Text.Encoding]::UTF8
        $out = & $wg search --query $Query --source winget --accept-source-agreements --disable-interactivity 2>$null
    } finally { [Console]::OutputEncoding = $enc }
    foreach ($r in (ConvertFrom-WNWingetTable @($out))) {
        [pscustomobject]@{ Name = $r.Name; Winget = $r.Id; Choco = 'na'; Description = "v$($r.Version)"; Category = $null; Foss = $false }
    }
}

function Show-WNAppList {
    param([string]$Title, [object[]]$Apps)
    while ($true) {
        $installed = Get-WNInstalledAppIds
        $items = foreach ($a in ($Apps | Sort-Object Name)) {
            $isIn = $installed.Contains($a.Winget)
            $foss = if ($a.Foss) { ' [FOSS]' } else { '' }
            [pscustomobject]@{
                Label    = "$($a.Name)$foss"
                Value    = $a
                Detail   = "$($a.Description)  (winget: $($a.Winget))"
                Tag      = $(if ($isIn) { T 'apps.tagInstalled' } else { '' })
                TagColor = 'Green'
                Group    = $a.Category
            }
        }
        $r = Show-WNCheckList -Title $Title -Items @($items) -EnterLabel (T 'enter.install') -Actions ([ordered]@{ U = 'Uninstall' })
        if (-not $r) { return }
        $uninstall = $r.Action -eq 'Uninstall'
        Write-WNHeader $(if ($uninstall) { T 'apps.titleUninstall' @($r.Items).Count } else { T 'apps.titleInstall' @($r.Items).Count })
        $r.Items | ForEach-Object { Write-Host "   - $($_.Name)" }
        Write-Host ''
        if (-not (Read-WNConfirm $(if ($uninstall) { T 'apps.confirmUninstall' } else { T 'apps.confirmInstall' }) -DefaultYes)) { continue }
        if ($uninstall) { Uninstall-WNApps -Apps $r.Items } else { Install-WNApps -Apps $r.Items }
        # Re-read from winget so the INSTALLED tags match the PC when the list comes back
        if (-not $WN.DryRun) { [void](Get-WNInstalledAppIds -Refresh) }
        Wait-WNKey
    }
}

function Show-WNAppsMenu {
    while ($true) {
        $apps = @($WN.Config.apps)
        $wg = Find-WNWinget
        # Any app, not only the catalog: the winget search comes first
        $items = @(@{ Label = (T 'apps.search'); Value = 'search'; Hotkey = 'w'; Hint = (T 'apps.searchHint') }, @{ Separator = $true; Label = (T 'apps.catalogSep' $apps.Count) })
        foreach ($cat in ($apps | Group-Object Category | Sort-Object Name)) {
            $items += @{ Label = "$($cat.Name)  ($($cat.Count))"; Value = "cat:$($cat.Name)"; Hint = (T 'apps.catHint') }
        }
        $items += @{ Separator = $true; Label = '' }
        $items += @{ Label = (T 'apps.all' $apps.Count); Value = 'all'; Hotkey = 's'; Hint = (T 'apps.allHint') }
        $items += @{ Label = (T 'apps.installedMenu'); Value = 'installed'; Hotkey = 'i'; Hint = (T 'apps.installedHint') }
        $items += @{ Label = (T 'apps.upgradeAll'); Value = 'upgrade'; Hotkey = 'g'; Hint = (T 'apps.upgradeAllHint') }
        $items += @{ Label = (T 'apps.listUpgrades'); Value = 'list'; Hotkey = 'l'; Hint = 'winget upgrade' }
        $items += @{ Label = (T 'apps.refresh'); Value = 'refresh'; Hotkey = 'r'; Hint = (T 'apps.refreshHint') }

        $sub = if ($wg) { T 'apps.wingetReady' } else { T 'apps.wingetMissing' }
        $choice = Show-WNMenu -Title (T 'apps.title') -Subtitle $sub -Items $items
        if (-not $choice) { return }
        switch -Wildcard ($choice) {
            'cat:*'     { $c = $choice.Substring(4); Show-WNAppList -Title (T 'apps.catTitle' $c) -Apps @($apps | Where-Object Category -eq $c) }
            'all'       { Show-WNAppList -Title (T 'apps.allTitle') -Apps $apps }
            'search' {
                Write-WNHeader (T 'apps.searchTitle')
                $q = Read-WNText (T 'apps.searchPrompt')
                if (-not $q) { break }
                $found = @(Search-WNWinget $q)
                if ($found.Count) { Show-WNAppList -Title (T 'apps.searchResults' $q $found.Count) -Apps $found }
                else { Write-WNStatus (T 'apps.searchNone' $q) Warn 'Apps'; Wait-WNKey }
            }
            'installed' { $set = Get-WNInstalledAppIds; Show-WNAppList -Title (T 'apps.installedTitle') -Apps @($apps | Where-Object { $set.Contains($_.Winget) }) }
            'upgrade' {
                Write-WNHeader (T 'apps.upgradeTitle')
                if ((Test-WNCanChange) -and (Start-WNChange -Label 'upgrade all apps' -Apps -SkipRestorePoint)) {
                    Update-WNAllApps
                    [void](Get-WNInstalledAppIds -Refresh)
                }
                Wait-WNKey
            }
            'list'    { Write-WNHeader (T 'apps.upgradesTitle'); if ($wg) { & $wg upgrade --accept-source-agreements | Out-Host }; Wait-WNKey }
            'refresh' { [void](Get-WNInstalledAppIds -Refresh) }
        }
    }
}
