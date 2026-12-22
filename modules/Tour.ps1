# modules/Tour.ps1
# Starting point tour: what WinNow offers and what is new in the running version. It opens by itself the first time
# each version starts (window or terminal), and from About / T at any time. It only shows pages; it changes nothing.

# Page = the window page shown behind the step; Key = tour.<key>.title / tour.<key>.text
$script:WNTourSteps = @(
    @{ Page = 'home'; Key = 'welcome' }
    @{ Page = 'tweaks'; Key = 'optimize' }
    @{ Page = 'apps'; Key = 'apps' }
    @{ Page = 'office'; Key = 'office' }
    @{ Page = 'backups'; Key = 'backups' }
    @{ Page = 'profiles'; Key = 'profiles' }
    @{ Page = 'home'; Key = 'sim' }
    @{ Page = 'about'; Key = 'news' }
)

function Get-WNTourText {
    # Title and body of one step; "news" is this version's CHANGELOG section
    param([Parameter(Mandatory)][string]$Key)
    $title = T "tour.$Key.title" $WN.Version
    if ($Key -ne 'news') { return $title, (T "tour.$Key.text" @($WN.Config.apps).Count) }
    $notes = @(Get-WNReleaseNotes)
    $body = if ($notes.Count) { $notes -join "`n" } else { T 'tour.news.none' }
    return $title, $body
}

function Get-WNReleaseNotes {
    # The lines of this version's section in CHANGELOG.md, without markdown
    $file = Join-Path $WN.Root 'CHANGELOG.md'
    if (-not (Test-Path -LiteralPath $file)) { return @() }
    $out = New-Object System.Collections.Generic.List[string]
    $take = $false
    foreach ($l in Get-Content -LiteralPath $file -Encoding UTF8) {
        if ($l -match '^## \[([^\]]+)\]') { if ($take) { break }; $take = ($matches[1] -eq $WN.Version); continue }
        if (-not $take) { continue }
        $l = ($l -replace '\*\*', '') -replace '`', ''
        if ($l -match '^### (.+)') { $l = $matches[1].ToUpper() }
        $out.Add($l)
    }
    while ($out.Count -and -not $out[0].Trim()) { $out.RemoveAt(0) }
    while ($out.Count -and -not $out[$out.Count - 1].Trim()) { $out.RemoveAt($out.Count - 1) }
    return $out.ToArray()
}

function Test-WNTourDue { (Get-WNSettings).TourSeen -ne $WN.Version }

function Show-WNTour {
    # Terminal version: one screen per step
    $n = $script:WNTourSteps.Count
    $i = 0
    foreach ($s in $script:WNTourSteps) {
        $i++
        $title, $body = Get-WNTourText $s.Key
        Write-WNHeader $title
        Write-Host ('  ' + (T 'tour.step' $i $n)) -ForegroundColor DarkGray
        Write-Host ''
        foreach ($line in "$body" -split "`n") { Write-Host "  $line" }
        Write-Host ''
        if ($i -lt $n -and -not (Read-WNConfirm (T 'tour.continue') -DefaultYes)) { break }
    }
    Save-WNSetting 'TourSeen' $WN.Version
    if ($i -eq $n) { Wait-WNKey }
}
