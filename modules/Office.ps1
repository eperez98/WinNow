# modules/Office.ps1
# Office Helper: remove the new Outlook app, classic Outlook and Microsoft Office 2019 to 365 with its tools and caches, and install free alternatives
# (Thunderbird, LibreOffice, Apache OpenOffice) with winget. Removal reuses the uninstall module, so every step gets
# the usual restore point and backup, and simulation mode only shows what would run.

$script:WNOfficeAlternatives = @(
    @{ Key = 'thunderbird'; Name = 'Mozilla Thunderbird'; Winget = 'Mozilla.Thunderbird'; Choco = 'thunderbird'; For = 'outlook'; Owner = 'Mozilla Foundation'; License = 'MPL 2.0' }
    @{ Key = 'libreoffice'; Name = 'LibreOffice'; Winget = 'TheDocumentFoundation.LibreOffice'; Choco = 'libreoffice-fresh'; For = 'office'; Owner = 'The Document Foundation'; License = 'MPL 2.0' }
    @{ Key = 'openoffice'; Name = 'Apache OpenOffice'; Winget = 'Apache.OpenOffice'; Choco = 'openoffice'; For = 'office'; Owner = 'Apache Software Foundation'; License = 'Apache 2.0' }
)

function Get-WNOfficeState {
    # What is on this PC: the new Outlook app, Office 2019 / 2021 / 2024 / Microsoft 365 suites and their standalone
    # apps (Outlook, OneNote, Visio, Project... Click-to-Run or MSI), classic Outlook inside a suite, and the Microsoft
    # 365 tools that come with them (Teams, the Teams meeting add-in, the Microsoft 365 app, OneNote for Windows 10)
    $progs = @(Get-WNInstalledPrograms -Refresh)
    $office = @($progs | Where-Object {
        $_.Name -match '^Microsoft (365|Office|Outlook|OneNote|Visio|Project|Access|Publisher|Word|Excel|PowerPoint|Skype for Business)' -and
        $_.Name -notmatch 'Language Pack|Proofing|Click-to-Run|Visual C\+\+|Teams|database engine|Runtime|Visual Studio'
    })
    $teams = @($progs | Where-Object { $_.Name -match '^Microsoft Teams|^Teams Machine-Wide Installer' })
    $outlookExe = @("$env:ProgramFiles\Microsoft Office\root\Office16\OUTLOOK.EXE", "${env:ProgramFiles(x86)}\Microsoft Office\root\Office16\OUTLOOK.EXE",
                    "$env:ProgramFiles\Microsoft Office\Office16\OUTLOOK.EXE") | Where-Object { Test-Path -LiteralPath $_ }
    $standalone = @($office | Where-Object Name -match '^Microsoft Outlook')
    [pscustomobject]@{
        NewOutlook     = @(Get-WNAppxMatch 'Microsoft.OutlookForWindows')
        Hub            = @(Get-WNAppxMatch 'Microsoft.MicrosoftOfficeHub')
        Office         = $office
        Outlook        = $standalone
        # Classic Outlook that is part of a suite can only leave together with the suite
        OutlookInSuite = [bool]($outlookExe -and -not $standalone.Count)
        Teams          = $teams
        ToolsAppx      = @(foreach ($p in 'MSTeams', 'Microsoft.Office.OneNote') { if (@(Get-WNAppxMatch $p).Count) { $p } })
    }
}

function ConvertTo-WNQuietOffice {
    # Click-to-Run's uninstall line opens a confirmation window; DisplayLevel=False runs it without one.
    # WinNow has already asked, and the line is otherwise the one Settings > Apps runs.
    param([Parameter(Mandatory)]$Program)
    $p = $Program.PSObject.Copy()
    if ($p.Command -match 'OfficeClickToRun\.exe' -and $p.Command -notmatch 'DisplayLevel=') { $p.Quiet = "$($p.Command) DisplayLevel=False" }
    return $p
}

function Get-WNOfficeCacheItems {
    # Caches the removed apps leave in this user's profile. Mail files (.pst, .ost, .nst) and documents are never on
    # this list, and Office's upload cache (OfficeFileCache) stays: it can hold documents not yet sent to OneDrive or
    # SharePoint.
    param([Parameter(Mandatory)][ValidateSet('newOutlook', 'classicOutlook', 'office')][string]$What)
    $la = $env:LOCALAPPDATA
    $paths = switch ($What) {
        'newOutlook'     { "$la\Microsoft\Olk", "$la\Packages\Microsoft.OutlookForWindows_8wekyb3d8bbwe" }
        'classicOutlook' { "$la\Microsoft\Outlook\RoamCache", "$la\Microsoft\Outlook\Offline Address Books", "$la\Microsoft\Windows\INetCache\Content.Outlook" }
        'office' {
            "$la\Microsoft\Outlook\RoamCache", "$la\Microsoft\Outlook\Offline Address Books", "$la\Microsoft\Windows\INetCache\Content.Outlook"
            "$la\Packages\Microsoft.MicrosoftOfficeHub_8wekyb3d8bbwe", "$la\Packages\MSTeams_8wekyb3d8bbwe", "$la\Packages\Microsoft.Office.OneNote_8wekyb3d8bbwe"
            "$env:APPDATA\Microsoft\Teams", "$la\Microsoft\TeamsMeetingAddin"
            # Everything under %LOCALAPPDATA%\Microsoft\Office except the upload cache
            @(Get-ChildItem -LiteralPath "$la\Microsoft\Office" -Force -ErrorAction SilentlyContinue | Where-Object Name -ne '16.0' | ForEach-Object FullName)
            @(Get-ChildItem -LiteralPath "$la\Microsoft\Office\16.0" -Force -ErrorAction SilentlyContinue | Where-Object Name -ne 'OfficeFileCache' | ForEach-Object FullName)
        }
    }
    foreach ($p in @($paths)) {
        $i = Get-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue
        if (-not $i) { continue }
        $bytes = if ($i.PSIsContainer) { (Get-ChildItem -LiteralPath $i.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum } else { $i.Length }
        [pscustomobject]@{ Path = $i.FullName; Bytes = [double]$bytes }
    }
}

function Clear-WNOfficeCache {
    # Deletes the caches of what was just removed. The apps are closed first so their files are not in use.
    param([Parameter(Mandatory)][ValidateSet('newOutlook', 'classicOutlook', 'office')][string]$What)
    $items = @(Get-WNOfficeCacheItems $What)
    if (-not $items.Count) { Write-WNStatus (T 'off.cacheNone') Info 'Office'; return }
    $mb = [Math]::Round(($items | Measure-Object Bytes -Sum).Sum / 1MB, 1)
    if ($WN.DryRun) {
        Write-WNStatus (T 'off.cacheDry' $items.Count $mb) Dry 'Office'
        foreach ($i in $items) { Write-WNLog "Would delete cache $($i.Path)" -Component 'Office' }
        return
    }
    $names = switch ($What) { 'newOutlook' { 'olk' } 'classicOutlook' { 'OUTLOOK' } 'office' { 'OUTLOOK', 'olk', 'WINWORD', 'EXCEL', 'POWERPNT', 'ONENOTE', 'MSACCESS', 'MSPUB', 'ms-teams', 'Teams' } }
    Get-Process -Name $names -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    $failed = 0
    foreach ($i in $items) {
        try { Remove-Item -LiteralPath $i.Path -Recurse -Force -ErrorAction Stop; Write-WNLog "Deleted cache $($i.Path)" -Component 'Office' }
        catch { $failed++; Write-WNLog "Cache not deleted $($i.Path): $($_.Exception.Message)" -Level WARN -Component 'Office' }
    }
    if ($failed) { Write-WNStatus (T 'off.cachePartial' $mb $failed) Warn 'Office' } else { Write-WNStatus (T 'off.cacheDone' $mb) Ok 'Office' }
}

function Remove-WNNewOutlook {
    if (-not (Start-WNChange -Label 'remove new Outlook')) { return }
    Remove-WNAppx @('Microsoft.OutlookForWindows')
    Clear-WNOfficeCache 'newOutlook'
}

function Remove-WNClassicOutlook {
    $s = Get-WNOfficeState
    if ($s.Outlook.Count) {
        Uninstall-WNPrograms @($s.Outlook | ForEach-Object { ConvertTo-WNQuietOffice $_ })
        Clear-WNOfficeCache 'classicOutlook'
        return
    }
    if ($s.OutlookInSuite) { Write-WNStatus (T 'off.inSuite') Warn 'Office'; return }
    Write-WNStatus (T 'off.noneClassic') Info 'Office'
}

function Remove-WNOffice {
    # Office 2019 to Microsoft 365 with its standalone apps, then the Microsoft 365 tools, then their caches
    $s = Get-WNOfficeState
    if (-not $s.Office.Count -and -not $s.Hub.Count -and -not $s.Teams.Count -and -not $s.ToolsAppx.Count) { Write-WNStatus (T 'off.noneOffice') Info 'Office'; return }
    $progs = @($s.Office) + @($s.Teams)
    if ($progs.Count) { Uninstall-WNPrograms @($progs | ForEach-Object { ConvertTo-WNQuietOffice $_ }) }
    $appx = @($(if ($s.Hub.Count) { 'Microsoft.MicrosoftOfficeHub' })) + @($s.ToolsAppx) | Where-Object { $_ }
    if ($appx.Count) { Remove-WNAppx $appx }
    Clear-WNOfficeCache 'office'
}

function Install-WNOfficeAlternative {
    param([Parameter(Mandatory)][string]$Key)
    $a = $script:WNOfficeAlternatives | Where-Object Key -eq $Key | Select-Object -First 1
    if ($a) { Install-WNApps @([pscustomobject]$a) }
}

function Get-WNOfficeRightsNote {
    param([Parameter(Mandatory)][string]$Key)
    $a = $script:WNOfficeAlternatives | Where-Object Key -eq $Key | Select-Object -First 1
    T 'off.rights' $a.Name $a.Owner $a.License
}

function Get-WNOfficeStateText {
    param($State)
    $found = @()
    if ($State.NewOutlook.Count) { $found += T 'off.foundNew' }
    if ($State.Outlook.Count) { $found += ($State.Outlook | ForEach-Object Name) }
    elseif ($State.OutlookInSuite) { $found += T 'off.foundInSuite' }
    $found += @($State.Office | Where-Object Name -notmatch '^Microsoft Outlook' | ForEach-Object Name)
    if ($State.Hub.Count) { $found += T 'off.foundHub' }
    $found += @($State.Teams | ForEach-Object Name)
    foreach ($a in @($State.ToolsAppx)) { $found += T "off.found.$a" }
    if ($found.Count) { T 'off.found' ($found -join ', ') } else { T 'off.foundNone' }
}

function Show-WNOfficeMenu {
    while ($true) {
        Write-WNStatus (T 'off.reading') Info 'Office'
        $s = Get-WNOfficeState
        $items = @(
            @{ Separator = $true; Label = (T 'off.secRemove') }
            @{ Label = (T 'off.newTitle'); Value = 'new'; Hint = (T 'off.newText') }
            @{ Label = (T 'off.classicTitle'); Value = 'classic'; Hint = (T 'off.classicText') }
            @{ Label = (T 'off.officeTitle'); Value = 'office'; Hint = (T 'off.officeText') }
            @{ Separator = $true; Label = (T 'off.secAlt') }
        )
        foreach ($a in $script:WNOfficeAlternatives) {
            $items += @{ Label = (T 'off.install' $a.Name); Value = "alt:$($a.Key)"; Hint = (T "off.for.$($a.For)") }
        }
        $choice = Show-WNMenu -Title (T 'off.title') -Subtitle (Get-WNOfficeStateText $s) -Items $items
        if (-not $choice) { return }
        Write-WNHeader (T 'off.title')
        switch -Wildcard ($choice) {
            'new'     { if (Read-WNConfirm (T 'off.newAsk')) { Remove-WNNewOutlook } }
            'classic' { if (Read-WNConfirm (T 'off.classicAsk')) { Remove-WNClassicOutlook } }
            'office'  { if (Read-WNConfirm (T 'off.officeAsk')) { Remove-WNOffice } }
            'alt:*' {
                $key = $choice.Substring(4)
                Write-Host ('  ' + (Get-WNOfficeRightsNote $key)) -ForegroundColor Yellow
                Write-Host ''
                if (Read-WNConfirm (T 'off.installAsk')) { Install-WNOfficeAlternative $key }
            }
        }
        Wait-WNKey
    }
}
