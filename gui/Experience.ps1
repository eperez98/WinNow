# gui/Experience.ps1
# Glassware palettes share the same surfaces and use separate accents for primary actions and text.
$glassware = @{
    NewYear = @{
        Bg = '#FF151327'; GlassBg = '#EE151327'; Card = '#FF29253E'; CardBorder = '#52D5BC88'; Hover = '#FF3B3355'
        Layer = '#F0201A33'; LayerBorder = '#4B9987B6'; Fg = '#FFFFFAF4'; FgDim = '#FFD6CBE3'
        AccentSolid = '#FFEAC67A'; Accent = '#FFEAC67A'; AccentFg = '#FF241832'; AccentText = '#FFFFDB8E'; Selected = '#9B675384'
        Code = '#FF181426'; IconBg = '#FF3C3154'; IconFg = '#FFF6D68F'
    }
    Linux = @{
        Bg = '#FF17231F'; GlassBg = '#EE17231F'; Card = '#FF22372F'; CardBorder = '#4D7BB49D'; Hover = '#FF324C41'
        Layer = '#FF1B2B25'; LayerBorder = '#4A77AA96'; Fg = '#FFF0FAF4'; FgDim = '#FFB3CDBF'
        AccentSolid = '#FF258169'; Accent = '#FF74DEBA'; AccentFg = '#FF10241D'; AccentText = '#FF8CE4C4'; Selected = '#AA315E50'
        Code = '#FF101C18'; IconBg = '#FF2A4338'; IconFg = '#FFB9F3DB'
    }
    Light = @{
        Bg = '#FFF0F2F7'; GlassBg = '#EEF0F2F7'; Card = '#EFFFFFFF'; CardBorder = '#260D274E'; Hover = '#FFF4F8FF'
        Layer = '#D9FAFAFC'; LayerBorder = '#2B6480A8'; Fg = '#FF152137'; FgDim = '#FF495970'
        AccentSolid = '#FF1556BF'; Accent = '#FF1556BF'; AccentText = '#FF174FAA'; Selected = '#262765CF'
    }
    Dark = @{
        Bg = '#FF111D2B'; GlassBg = '#EE111D2B'; Card = '#FF263447'; CardBorder = '#38BCCFEC'; Hover = '#FF34475F'
        Layer = '#E6192636'; LayerBorder = '#3BA2B9D9'; Fg = '#FFF4F7FC'; FgDim = '#FFBECCDF'
        AccentSolid = '#FF205DC0'; Accent = '#FF74ADFF'; AccentText = '#FFA8CDFF'; Selected = '#735383DD'
    }
    Navidad = @{
        Bg = '#FF101F1C'; GlassBg = '#EE101F1C'; Card = '#FF263B34'; CardBorder = '#4CD2CAAD'; Hover = '#FF354B41'
        Layer = '#E61C2D26'; LayerBorder = '#49ACBAA3'; Fg = '#FFFCF8EF'; FgDim = '#FFD7DDCD'
        AccentSolid = '#FFA62D46'; Accent = '#FFF0CC81'; AccentText = '#FFFFDF9F'; Selected = '#779A3E50'
    }
}
$script:WNGuiThemes['Linux'] = $script:WNGuiThemes['Dark'].Clone()
$script:WNGuiThemes['NewYear'] = $script:WNGuiThemes['Dark'].Clone()
foreach ($name in $glassware.Keys) {
    foreach ($token in $glassware[$name].Keys) { $script:WNGuiThemes[$name][$token] = $glassware[$name][$token] }
    $script:WNGuiThemeSwatch[$name] = @($glassware[$name].Bg, $glassware[$name].AccentSolid)
}

# Colour blobs behind the glass and the surface of the open navigation pane
$script:WNGuiGlass = @{
    NewYear = @{ Blobs = @('#FF655385'); NavBg = @('#F235294B@0', '#F01D182E@1'); Popup = '#FF292238' }
    Linux   = @{ Blobs = @('#FF39644F'); NavBg = @('#F2334B3D@0', '#F0182921@1'); Popup = '#FF202F29' }
    Dark    = @{ Blobs = @('#FF45638A'); NavBg = @('#EE2D425B@0', '#ED142236@1'); Popup = '#FF233147' }
    Light   = @{ Blobs = @('#FFACCBED'); NavBg = @('#F5EDF3FB@0', '#E2C9D9F2@1'); Popup = '#FFFBFAF8' }
    Navidad = @{ Blobs = @('#FF56765B'); NavBg = @('#EF31483D@0', '#F02C2023@1'); Popup = '#FF26362F' }
}

function Test-WNGuiLight { $script:WNGui.ThemeName -eq 'Light' }

function Update-WNGuiGlass {
    # The current theme's blobs and pane surface (called by Set-WNGuiTheme)
    $g = $script:WNGui
    $gl = $script:WNGuiGlass[$g.ThemeName]
    if (-not $gl) { return }
    $g.Window.Resources['NavBg'] = [Windows.Media.Brush](ConvertTo-WNBrush $gl.NavBg)
    $g.Window.Resources['Popup'] = [Windows.Media.Brush](ConvertTo-WNBrush $gl.Popup)
    $cv = $g.Window.FindName('Blobs')
    if (-not $cv) { return }
    $i = 0
    foreach ($e in $cv.Children) {
        $c = @($gl.Blobs)[$i++]
        if (-not $c) { $e.Visibility = 'Collapsed'; continue }
        $col = [Windows.Media.ColorConverter]::ConvertFromString($c)
        $rg = New-Object Windows.Media.RadialGradientBrush
        $rg.GradientStops.Add((New-Object Windows.Media.GradientStop ([Windows.Media.Color]::FromArgb(150, $col.R, $col.G, $col.B)), 0))
        $rg.GradientStops.Add((New-Object Windows.Media.GradientStop ([Windows.Media.Color]::FromArgb(0, $col.R, $col.G, $col.B)), 1))
        $e.Fill = $rg
        $e.Visibility = 'Visible'
    }
}

function Update-WNGuiTweakSelection {
    $g = $script:WNGui
    $selected = @($g.TweakList.Rows | Where-Object Selected)
    $g.TweakSelectionTitle.Text = T 'glassware.selected' $selected.Count
    $g.TweakReview.Content.Children[1].Text = T 'glassware.reviewCount' $selected.Count
    [Windows.Automation.AutomationProperties]::SetName($g.TweakReview, $g.TweakReview.Content.Children[1].Text)
    $hidden = @($selected | Where-Object { -not $g.TweakList.View.Contains($_) }).Count
    $g.TweakHidden.Text = T 'glassware.hidden' $hidden
    $g.TweakHidden.Visibility = if ($hidden) { 'Visible' } else { 'Collapsed' }
    $g.TweakSelectionItems.Children.Clear()
    if (-not $selected.Count) {
        [void]$g.TweakSelectionItems.Children.Add((New-WNGuiText (T 'glassware.empty') -Dim -Wrap))
    }
    foreach ($row in $selected) {
        $item = New-Object Windows.Controls.DockPanel
        $item.Margin = '0,0,0,8'
        $remove = New-WNGuiButton (T 'glassware.remove') -Tag $row -Always -OnClick { $this.Tag.Selected = $false }
        $remove.ToolTip = T 'glassware.removeNamed' $row.Name
        [Windows.Automation.AutomationProperties]::SetName($remove, $remove.ToolTip)
        [Windows.Controls.DockPanel]::SetDock($remove, 'Right')
        [void]$item.Children.Add($remove)
        [void]$item.Children.Add((New-WNGuiText $row.Name -Wrap -Margin '0,0,6,0'))
        [void]$g.TweakSelectionItems.Children.Add($item)
    }
}

function Update-WNGuiGlasswareLayout {
    $g = $script:WNGui
    if (-not $g.Ctl.SidebarColumn) { return }
    $wide = $g.Window.ActualWidth -ge 1060
    Set-WNGuiNavExpanded ($wide -and -not $g.NavCompactPreferred)
    if (-not $g.TweakSide) { return }
    [Windows.Controls.DockPanel]::SetDock($g.TweakSide, $(if ($wide) { 'Right' } else { 'Bottom' }))
    $g.TweakSide.Width = if ($wide) { 250 } else { [double]::NaN }
    $showDetails = $wide -or $g.TweakSelectionExpanded
    $g.TweakSelectionToggle.Visibility = if ($wide) { 'Collapsed' } else { 'Visible' }
    $g.TweakSelectionScroll.Visibility = if ($showDetails) { 'Visible' } else { 'Collapsed' }
    $g.TweakSide.Height = if ($wide -or -not $showDetails) { [double]::NaN } else { 178 }
    $g.TweakSide.Margin = if ($wide) { '12,0,0,0' } else { '0,8,0,0' }
}

function Show-WNGuiTweakResults {
    param([object[]]$Results)
    $g = $script:WNGui
    $g.Ctl.LogToggle.IsChecked = $true
    $g.Log.Visibility = 'Visible'
    $g.LastTweakResults = @($Results)
    Add-WNGuiLog (T 'glassware.results')
    foreach ($result in $Results) {
        Add-WNGuiLog ("{0}: {1}" -f (T "glassware.plan$($result.Status)" $result.Detail), $result.Name)
    }
    $backup = $Results | Where-Object BackupFile | Select-Object -First 1
    if ($backup) {
        $g.TweakRestoreBatch.Tag = $backup.BackupFile
        $g.TweakRestoreBatch.Visibility = 'Visible'
    }
}

function Restore-WNGuiTweakBatch {
    param([string]$Path)
    $g = $script:WNGui
    if ($g.Job -or -not $Path -or -not (Confirm-WNGui (T 'glassware.restoreBatchAsk') -Plain)) { return }
    Start-WNGuiJob -Label (T 'glassware.restoreBatch') -Arguments @($Path, $WN.DryRun) -Script {
        param($file, $dry)
        $WN.DryRun = $dry
        $backup = Get-WNBackups | Where-Object File -eq $file | Select-Object -First 1
        if ($backup) { Restore-WNBackup -Backup $backup }
        else { Write-WNStatus (T 'glassware.restoreBatchMissing') Warn 'Backup' }
    }.ToString() -OnDone { Update-WNGuiTweakStates }
}

function Show-WNGuiChangeReview {
    param([string]$Message, [object[]]$Rows, [switch]$RestorePoint, [object[]]$Results)
    $g = $script:WNGui
    $dialog = New-Object Windows.Window
    $dialog.Owner = $g.Window
    $dialog.WindowStartupLocation = 'CenterOwner'
    $dialog.SizeToContent = 'Height'
    $dialog.Width = 700
    $dialog.MaxHeight = [Windows.SystemParameters]::WorkArea.Height
    $dialog.ResizeMode = 'NoResize'
    $dialog.ShowInTaskbar = $false
    $dialog.Title = if ($Results.Count) { T 'glassware.results' } else { T 'glassware.review' }
    $dialog.FontFamily = $g.Window.FontFamily
    $dialog.FontSize = $g.Window.FontSize
    $dialog.Resources.MergedDictionaries.Add($g.Window.Resources)
    $dialog.SetResourceReference([Windows.Controls.Control]::BackgroundProperty, 'Popup')
    $dialog.SetResourceReference([Windows.Controls.Control]::ForegroundProperty, 'Fg')
    $heading = New-WNGuiText $dialog.Title -Bold -Size 24
    $intro = New-WNGuiText $Message -Dim -Wrap -Margin '0,6,0,14'
    $items = New-Object Windows.Controls.ItemsControl
    $items.ItemTemplate = $g.Window.Resources['ReviewTableRow']
    if ($Results.Count) {
        $items.ItemsSource = @($Results | ForEach-Object {
            [pscustomobject]@{
                Name = $_.Name; Group = T "cat.$($_.Tweak.Category)"; RiskLabel = T "risk.$($_.Tweak.Risk)"; Item = $_.Tweak
                Plan = T "glassware.plan$($_.Status)" $_.Detail
            }
        })
    } else {
        $cached = @{}
        foreach ($row in $Rows) { $cached[$row.Key] = $row.State }
        $byKey = @{}
        foreach ($step in (Get-WNTweakBatchPlan -Tweaks @($Rows | ForEach-Object Item) -CachedStates $cached)) { $byKey[$step.Key] = $step }
        $items.ItemsSource = @($Rows | ForEach-Object {
            $step = $byKey[$_.Key]
            [pscustomobject]@{
                Name = $_.Name; Group = $_.Group; RiskLabel = $_.RiskLabel; Item = $_.Item
                Plan = T "glassware.plan$($step.Status)" $step.Detail
            }
        })
    }
    $scroll = New-WNGuiScroll $items
    $scroll.MaxHeight = [Math]::Max(90, [Windows.SystemParameters]::WorkArea.Height - 450)
    $table = New-WNGuiTweakTable $scroll (T 'glassware.change')
    if ($Results.Count) {
        $close = New-WNGuiButton (T 'glassware.closeResults') -Accent -Always
        $close.IsCancel = $true
        $close.HorizontalAlignment = 'Right'
        $close.Margin = '0,14,0,0'
        $dialog.Content = New-WNGuiPanel -Orientation Vertical -Children @($heading, $intro, $table, $close)
        $dialog.Content.Margin = '24'
        [void]$dialog.ShowDialog()
        return
    }
    $restore = New-Object Windows.Controls.CheckBox
    Initialize-WNGuiSwitch $restore
    $restore.Content = T 'glassware.restore'
    $restore.IsChecked = $true
    $restore.SetResourceReference([Windows.Controls.Control]::ForegroundProperty, 'Fg')
    $restore.Margin = '0,10,0,0'
    $note = New-WNGuiText (T $(if ($WN.DryRun) { 'gui.noteSim' } else { 'gui.noteBackup' })) -Dim -Wrap -Margin '0,12,0,0'
    $cancel = New-WNGuiButton (T 'glassware.cancel') -Always
    $cancel.IsCancel = $true
    $action = T $(if ($WN.DryRun) { 'glassware.simulate' } else { 'glassware.applyCount' }) $Rows.Count
    $apply = New-WNGuiButton $action -Accent -Always -OnClick { [Windows.Window]::GetWindow($this).DialogResult = $true }
    $buttons = New-WNGuiPanel -Children @($cancel, $apply)
    $buttons.HorizontalAlignment = 'Right'
    $buttons.Margin = '0,18,0,0'
    $dialog.Content = New-WNGuiPanel -Orientation Vertical -Children @($heading, $intro, $table, $(if ($RestorePoint) { $restore }), $note, $buttons)
    $dialog.Content.Margin = '24'
    if ($dialog.ShowDialog() -ne $true) { return $false }
    $g.SkipRp = $RestorePoint -and -not $restore.IsChecked
    return $true
}

#region Navigation pane
function New-WNGuiNavItem {
    param([string]$Key, [string]$Glyph, [string]$Label)
    $r = New-Object Windows.Controls.RadioButton
    $r.Style = $script:WNGui.Window.Resources['NavItem']
    $r.Tag = [string][char][Convert]::ToInt32($Glyph, 16)
    $r.Name = 'Nav_' + $Key
    $r.GroupName = $r.Name
    $r.Content = New-WNGuiText $Label -Size 13.5
    $r.Content.TextTrimming = 'CharacterEllipsis'
    $r.ToolTip = $Label
    [Windows.Automation.AutomationProperties]::SetName($r, $Label)
    return $r
}



function Set-WNGuiNavSelection {
    # The page's item is marked, and for a tool its group as well, so the compact pane still shows where you are
    param([string]$Id)
    $g = $script:WNGui
    $target = if ($g.NavGroupOf[$Id]) { $g.NavGroupOf[$Id] } else { $g.NavButtons[$Id] }
    $previous = $g.NavSelected
    $g.NavSelected = $target
    foreach ($button in $g.NavAll) {
        $selected = $button -eq $target
        if ($button.IsChecked -ne $selected) { $button.IsChecked = $selected }
    }
    Move-WNGuiSelection $previous $target $g.Ctl.NavPane
}

function Set-WNGuiNavWidth {
    # Compact: every item is just its 48 px icon column, so its rounded selection fits the pane; expanded: full width
    $g = $script:WNGui
    foreach ($panel in @($g.Ctl.NavPanel, $g.Ctl.NavFooter)) {
        foreach ($it in $panel.Children) { if ($it -is [Windows.Controls.RadioButton]) { $it.Width = if ($g.NavExpanded) { [double]::NaN } else { 48 }; $it.HorizontalAlignment = if ($g.NavExpanded) { 'Stretch' } else { 'Left' } } }
    }
}

function Set-WNGuiNavExpanded {
    param([bool]$On)
    $g = $script:WNGui
    $g.NavExpanded = $On
    $g.Ctl.SidebarColumn.Width = [Windows.GridLength]::new($(if ($On) { 204 } else { 72 }))
    $g.Ctl.SidebarBrand.Visibility = if ($On) { 'Visible' } else { 'Collapsed' }
    $g.Ctl.NavToggle.Width = if ($On) { 36 } else { 44 }
    $g.Ctl.NavToggle.HorizontalAlignment = if ($On) { 'Right' } else { 'Center' }
    Set-WNGuiNavWidth
}

function Build-WNGuiNav {
    $g = $script:WNGui
    $ctl = $g.Ctl
    $g.NavAll = New-Object 'System.Collections.Generic.List[object]'
    $g.NavGroupOf = @{}
    $sections = [ordered]@{
        home = @{ Label = 'gui.navHome'; Pages = @('home') }
        tweaks = @{ Label = 'glassware.adjustments'; Pages = @('tweaks', 'prefs', 'startup', 'services') }
        apps = @{ Label = 'glassware.apps'; Pages = @('apps', 'uninstall', 'appUpdates', 'office') }
        repair = @{ Label = 'main.secMaintain'; Pages = @('repair', 'updates', 'profiles') }
        backups = @{ Label = 'glassware.recovery'; Pages = @('backups') }
        system = @{ Label = 'glassware.tools'; Pages = @('system', 'dns', 'hosts', 'logs' ) }
        wsl = @{ Label = 'wsl.nav'; Pages = @('wsl') }
    }
    foreach ($id in $sections.Keys) {
        $section = $sections[$id]
        $item = New-WNGuiNavItem $id $g.Pages[$id].Icon (T $section.Label)
        $item.Resources['DefaultNavGlyph'] = $item.Tag
        if ($id -eq 'wsl') {
            $icon = Get-WNGuiWslLogo 'tux'
            if ($icon) {
                $item.Resources['WNNavigationIcon'] = $icon.PSObject.BaseObject
                $item.Tag = ''
            }
        }
        $item.Add_Click({
            $id = $this.Name.Substring(4)
            if ($script:WNGui.Current -ne $id) { Show-WNGuiPage $id }
        })
        $g.NavButtons[$id] = $item
        $g.NavAll.Add($item)
        [void]$ctl.NavPanel.Children.Add($item)
        foreach ($page in $section.Pages) {
            if ($page -ne $id) { $g.NavGroupOf[$page] = $item }
            $g.Pages[$page].Navigation = $section
        }
    }
    $news = New-WNGuiNavItem 'news' 'E789' (T 'gui.railNews')
    $news.Add_Click({ $this.IsChecked = $false; Show-WNGuiNews -All })
    $term = New-WNGuiNavItem 'terminal' 'E756' (T 'nav.terminal')
    $term.Add_Click({ $this.IsChecked = $false; Switch-WNGuiToTerminal })
    $about = New-WNGuiNavItem 'about' 'E946' (T 'gui.railAbout')
    $about.Add_Click({ Show-WNGuiPage 'about' })
    $g.NavButtons['about'] = $about
    $g.NavAll.Add($about)
    foreach ($item in $news, $term, $about) { [void]$ctl.NavFooter.Children.Add($item) }
    Set-WNGuiThemeNavIcons
    Set-WNGuiNavExpanded $true
    $ctl.NavToggle.ToolTip = T 'nav.toggle'
    [Windows.Automation.AutomationProperties]::SetName($ctl.NavToggle, $ctl.NavToggle.ToolTip)
    $ctl.NavToggle.Add_Click({
        $g = $script:WNGui
        $g.NavCompactPreferred = $g.NavExpanded
        Set-WNGuiNavExpanded (-not $g.NavExpanded)
    })
    $g.Window.Add_SizeChanged({ if ($_.WidthChanged) { Update-WNGuiGlasswareLayout } })
}

function Set-WNGuiThemeNavIcons {
    $g = $script:WNGui
    if (-not $g.NavButtons) { return }
    $linux = @{ home = 'E8B0'; tweaks = 'E9E9'; apps = 'E74C'; repair = 'E90F'; backups = 'E7B8'; system = 'E756' }
    foreach ($id in $linux.Keys) {
        $button = $g.NavButtons[$id]
        if (-not $button) { continue }
        $button.Tag = if ($g.ThemeName -eq 'Linux') { [string][char][Convert]::ToInt32($linux[$id], 16) } else { $button.Resources['DefaultNavGlyph'] }
    }
}

function Update-WNGuiSectionTabs {
    param($Page)
    $tabs = $script:WNGui.Ctl.SectionTabs
    $ids = @($Page.Navigation.Pages | Where-Object { $_ })
    if ($ids.Count -le 1) { $tabs.Content = $null; $tabs.Visibility = 'Collapsed'; return }
    $section = $Page.Navigation
    if (-not $section.Buttons) {
        $labels = @{ apps = 'glassware.catalog'; repair = 'glassware.repair'; system = 'glassware.thisPc' }
        $options = foreach ($id in $ids) {
            $text = if ($labels[$id]) { T $labels[$id] } else { $script:WNGui.Pages[$id].Title }
            @{ Text = $text; Value = $id }
        }
        $section.Buttons = New-WNGuiSegments "section_$($ids[0])" $options {
            if ($script:WNGui.Current -ne $this.Tag) { Show-WNGuiPage $this.Tag }
        } -NoBodyMotion -Wrap
    }
    $tabs.Content = $section.Buttons
    $tabs.Visibility = 'Visible'
    $active = $section.Buttons.Children | Where-Object Tag -eq $Page.Id | Select-Object -First 1
    if ($active -and -not $active.IsChecked) { $active.IsChecked = $true }
}
#endregion

#region What's new slides
# Slides per version, in order. Each id has news.<id>.t / news.<id>.x in i18n.json and an optional picture,
# gui/news/<lang>/<id>.png. 'design' lets you pick a theme; 'end' (always last) asks how WinNow starts.
$script:WNNewsByVersion = [ordered]@{
    '1.7' = @('design', 'nav', 'start', 'profiles')
    '1.7.1' = @('winget')
    '1.7.2' = @('upgrade')
    '1.7.3' = @('glassware')
    '1.7.4A' = @('glasswarePolish')
    '1.8A' = @('wsl', 'history', 'trusted')
    '1.8B' = @('exit')
    '1.8C' = @('tour', 'office', 'newYear', 'linuxRelease')
    '1.7.6B' = @('linuxRelease', 'wsl176b', 'exit176b')
    '1.7.6A' = @('adjustmentPlan')
}

function Get-WNGuiNewsSlides {
    param([switch]$All)
    $current = (ConvertTo-WNVersion $WN.Version)
    $settings = Get-WNSettings
    $seen = ConvertTo-WNVersion $settings.NewsSeen
    $versions = @($script:WNNewsByVersion.Keys | Where-Object { (ConvertTo-WNVersion $_) -le $current } | Sort-Object { (ConvertTo-WNVersion $_) } -Descending)
    $slides = foreach ($version in $versions) {
        if ($All -or (ConvertTo-WNVersion $version) -eq $current -or ($seen -and (ConvertTo-WNVersion $version) -gt $seen)) {
            $script:WNNewsByVersion[$version]
        }
    }
    @($slides) + 'end'
}

function Test-WNGuiNewsDue {
    $settings = Get-WNSettings
    $seen = ConvertTo-WNVersion $settings.NewsSeen
    if ($seen -and $seen -gt (ConvertTo-WNVersion $WN.Version)) { return $false }
    return $settings.NewsRevision -ne "$($WN.Version)/5"
}

function New-WNGuiNewsSlide {
    param([string]$Id, [double]$Width)
    $g = $script:WNGui
    $sp = New-Object Windows.Controls.StackPanel
    $sp.Width = $Width
    # Pictures in the interface language, else English
    $pic = @("gui\news\$($WN.Lang)\$Id.png", "gui\news\en\$Id.png") | ForEach-Object { Join-Path $WN.Root $_ } |
        Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    $frame = New-Object Windows.Controls.Border
    $frame.Height = 268
    $frame.CornerRadius = 12
    $frame.BorderThickness = 1
    $frame.SetResourceReference([Windows.Controls.Border]::BorderBrushProperty, 'CardBorder')
    $frame.Margin = '28,0,28,0'
    if ($pic) {
        $bmp = New-Object Windows.Media.Imaging.BitmapImage
        $bmp.BeginInit(); $bmp.CacheOption = 'OnLoad'; $bmp.UriSource = New-Object Uri $pic; $bmp.EndInit(); $bmp.Freeze()
        if ($Id -in 'start', 'end', 'exit', 'task', 'glassware', 'glasswarePolish', 'adjustmentPlan', 'wsl176b', 'exit176b') {
            # The launcher and the dialogs show whole, on the card surface
            $frame.SetResourceReference([Windows.Controls.Border]::BackgroundProperty, 'Card')
            $img = New-Object Windows.Controls.Image
            $img.Source = $bmp
            $img.Margin = '12'
            $frame.Child = $img
        } else {
            # Window shots fill the frame from the top
            $ib = New-Object Windows.Media.ImageBrush $bmp
            $ib.Stretch = 'UniformToFill'
            $ib.AlignmentY = 'Top'
            $frame.Background = $ib
        }
    } else {
        $frame.SetResourceReference([Windows.Controls.Border]::BackgroundProperty, 'Card')
        $frame.Child = New-WNGuiIcon 'E789' 64 -Accent
        $frame.Child.HorizontalAlignment = 'Center'
    }
    [void]$sp.Children.Add($frame)
    $title = New-WNGuiText (T "news.$Id.t") -Size 21 -Bold -Margin '28,18,28,0'
    $title.FontFamily = 'Segoe UI Variable Display, Segoe UI'
    [void]$sp.Children.Add($title)
    [void]$sp.Children.Add((New-WNGuiText (T "news.$Id.x") -Dim -Wrap -Size 13.5 -Margin '28,6,28,0'))
    if ($Id -in 'design', 'glassware') {
        # Pick the new look right here
        $row = New-WNGuiPanel -Wrap
        $row.Margin = '24,12,24,0'
        $names = $script:WNGuiThemeNames
        foreach ($n in $names) {
            $b = New-Object Windows.Controls.Button
            $b.Style = $g.Window.Resources['PillBtn']
            $b.Margin = '4'
            $b.Padding = '12,6'
            $b.Tag = $n
            $c = $script:WNGuiThemeSwatch[$n]
            $sw = New-Object Windows.Shapes.Ellipse
            $sw.Width = 14; $sw.Height = 14; $sw.Margin = '0,0,8,0'
            $sw.Fill = [Windows.Media.Brush](ConvertTo-WNBrush @("$($c[0])@0", "$($c[0])@0.5", "$($c[1])@0.5", "$($c[1])@1") -Diagonal)
            $b.Content = New-WNGuiPanel -Children @($sw, (New-WNGuiText (T "gui.themeOpt$n") -Size 12.5))
            [Windows.Automation.AutomationProperties]::SetName($b, (T "gui.themeOpt$n"))
            $b.Add_Click({ Set-WNGuiTheme $this.Tag -Save })
            [void]$row.Children.Add($b)
        }
        [void]$sp.Children.Add($row)
    }
    if ($Id -eq 'end') {
        # How WinNow starts next time, and the start sound
        $s = Get-WNSettings
        $row = New-WNGuiPanel
        $row.Margin = '28,14,28,0'
        [void]$row.Children.Add((New-WNGuiText (T 'news.startIn') -Bold -Margin '0,0,12,0'))
        foreach ($m in 'gui', 'terminal') {
            $rb = New-Object Windows.Controls.RadioButton
            $rb.Style = $g.Window.Resources['Seg']
            $rb.GroupName = 'newsStart'
            $rb.Margin = '0,0,6,0'
            $rb.Content = T $(if ($m -eq 'gui') { 'news.startGui' } else { 'news.startTerm' })
            $rb.Tag = $m
            $rb.IsChecked = ($m -eq 'terminal') -eq ($s.Mode -eq 'terminal')
            $rb.Add_Checked({ Save-WNSetting 'Mode' $this.Tag })
            [void]$row.Children.Add($rb)
        }
        [void]$sp.Children.Add($row)
        $snd = New-Object Windows.Controls.CheckBox
        Initialize-WNGuiSwitch $snd
        $snd.Content = T 'news.sound'
        $snd.SetResourceReference([Windows.Controls.Control]::ForegroundProperty, 'Fg')
        $snd.Margin = '28,12,28,0'
        $snd.IsChecked = $s.Sound -ne $false
        $snd.Add_Click({ Save-WNSetting 'Sound' ([bool]$this.IsChecked) })
        [void]$sp.Children.Add($snd)
    }
    return $sp
}

function Show-WNGuiNewsSlide {
    # Slides move sideways: the strip glides to the chosen slide
    param([int]$Index)
    $n = $script:WNGui.News
    $count = $script:WNGui.News.List.Count
    $Index = [Math]::Max(0, [Math]::Min($count - 1, $Index))
    $n.Index = $Index
    $a = New-Object Windows.Media.Animation.DoubleAnimation (-$Index * $n.Width), ([Windows.Duration][TimeSpan]::FromMilliseconds(420))
    $a.EasingFunction = New-Object Windows.Media.Animation.CubicEase -Property @{ EasingMode = 'EaseInOut' }
    $n.Shift.BeginAnimation([Windows.Media.TranslateTransform]::XProperty, $a)
    $i = 0
    foreach ($d in $n.Dots.Children) {
        $on = $i++ -eq $Index
        $d.SetResourceReference([Windows.Shapes.Shape]::FillProperty, $(if ($on) { 'AccentSolid' } else { 'CardBorder' }))
        $d.Width = if ($on) { 22 } else { 8 }
    }
    $n.Back.Visibility = if ($Index -gt 0) { 'Visible' } else { 'Hidden' }
    $last = $Index -eq $count - 1
    $n.NextText.Text = if ($last) { T 'news.done' } else { T 'news.next' }
    $n.Step.Text = T 'news.step' ($Index + 1) $count
}

function Hide-WNGuiNews {
    $g = $script:WNGui
    if (-not $g.News) { return }
    Save-WNSetting 'NewsSeen' $WN.Version
    Save-WNSetting 'NewsRevision' "$($WN.Version)/5"
    $out = New-Object Windows.Media.Animation.DoubleAnimation 0, ([Windows.Duration][TimeSpan]::FromMilliseconds(180))
    $out.Add_Completed({ $l = $script:WNGui.News; if ($l) { $script:WNGui.Window.FindName('Root').Children.Remove($l.Layer); $script:WNGui.News = $null } })
    $g.News.Layer.BeginAnimation([Windows.UIElement]::OpacityProperty, $out)
}

function Show-WNGuiNews {
    # What's new: a card over the window with slides that move sideways (Next / Back, arrow keys). At start it shows
    # the versions after the last one seen; -All (the menu) shows every slide.
    param([switch]$All)
    $g = $script:WNGui
    if ($g.News) { return }
    $slides = Get-WNGuiNewsSlides -All:$All
    $root = $g.Window.FindName('Root')
    $w = 760
    $layer = New-Object Windows.Controls.Grid
    $layer.Background = [Windows.Media.Brush](ConvertTo-WNBrush '#80000000')
    [Windows.Controls.Grid]::SetColumnSpan($layer, 2)
    [Windows.Controls.Panel]::SetZIndex($layer, 60)
    $card = New-Object Windows.Controls.Border
    $card.Width = $w
    $card.HorizontalAlignment = 'Center'; $card.VerticalAlignment = 'Center'
    $card.CornerRadius = 18
    $card.BorderThickness = 1
    $card.Padding = '0,20,0,18'
    $card.SetResourceReference([Windows.Controls.Border]::BackgroundProperty, 'Popup')
    $card.SetResourceReference([Windows.Controls.Border]::BorderBrushProperty, 'CardBorder')
    $card.Effect = New-Object Windows.Media.Effects.DropShadowEffect -Property @{ BlurRadius = 40; ShadowDepth = 8; Opacity = 0.4; Direction = 270 }
    $grid = New-Object Windows.Controls.Grid
    foreach ($h in 'Auto', '*', 'Auto') { $rd = New-Object Windows.Controls.RowDefinition; $rd.Height = $h; $grid.RowDefinitions.Add($rd) }

    # Header: title and Skip
    $head = New-Object Windows.Controls.DockPanel
    $head.Margin = '28,0,20,14'
    $skip = New-WNGuiButton (T 'news.skip') -Always -OnClick { Hide-WNGuiNews }
    [Windows.Controls.DockPanel]::SetDock($skip, 'Right')
    [void]$head.Children.Add($skip)
    $ht = New-WNGuiText (T 'news.title' $WN.Version) -Size 15 -Bold
    [void]$head.Children.Add($ht)
    [void]$grid.Children.Add($head)

    # The strip of slides inside a clipped viewport
    $view = New-Object Windows.Controls.Border
    $view.ClipToBounds = $true
    $view.Height = 470
    [Windows.Controls.Grid]::SetRow($view, 1)
    $strip = New-Object Windows.Controls.StackPanel
    $strip.Orientation = 'Horizontal'
    $strip.HorizontalAlignment = 'Left'
    $shift = New-Object Windows.Media.TranslateTransform 0, 0
    $strip.RenderTransform = $shift
    foreach ($id in $slides) { [void]$strip.Children.Add((New-WNGuiNewsSlide $id $w)) }
    # A Canvas does not clip the strip to the first slide; the viewport clips what is outside
    $cv = New-Object Windows.Controls.Canvas
    [void]$cv.Children.Add($strip)
    $view.Child = $cv
    [void]$grid.Children.Add($view)

    # Footer: dots and step, Back / Next
    $foot = New-Object Windows.Controls.DockPanel
    $foot.Margin = '28,10,20,0'
    [Windows.Controls.Grid]::SetRow($foot, 2)
    $next = New-WNGuiButton (T 'news.next') -Accent -Always -OnClick {
        $n = $script:WNGui.News
        if ($n.Index -ge $script:WNGui.News.List.Count - 1) { Hide-WNGuiNews } else { Show-WNGuiNewsSlide ($n.Index + 1) }
    }
    $back = New-WNGuiButton (T 'news.back') -Always -OnClick { Show-WNGuiNewsSlide ($script:WNGui.News.Index - 1) }
    $back.Margin = '0,0,8,0'
    $btns = New-WNGuiPanel -Children @($back, $next)
    [Windows.Controls.DockPanel]::SetDock($btns, 'Right')
    [void]$foot.Children.Add($btns)
    $dots = New-WNGuiPanel
    $dots.VerticalAlignment = 'Center'
    foreach ($id in $slides) {
        $d = New-Object Windows.Shapes.Rectangle
        $d.Height = 8; $d.Width = 8; $d.RadiusX = 4; $d.RadiusY = 4; $d.Margin = '0,0,6,0'
        [void]$dots.Children.Add($d)
    }
    $step = New-WNGuiText '' -Dim -Size 12 -Margin '8,0,0,0'
    [void]$foot.Children.Add((New-WNGuiPanel -Children @($dots, $step)))
    [void]$grid.Children.Add($foot)
    $card.Child = $grid
    [void]$layer.Children.Add($card)
    $layer.Add_KeyDown({
        param($s, $e)
        $n = $script:WNGui.News
        switch ($e.Key) {
            'Right' { Show-WNGuiNewsSlide ($n.Index + 1); $e.Handled = $true }
            'Left' { Show-WNGuiNewsSlide ($n.Index - 1); $e.Handled = $true }
            'Escape' { Hide-WNGuiNews; $e.Handled = $true }
        }
    })
    [void]$root.Children.Add($layer)
    $g.News = @{ Layer = $layer; Shift = $shift; Dots = $dots; Back = $back; NextText = $next.Content.Children[0]; Step = $step; Width = $w; Index = 0; List = $slides }
    Show-WNGuiNewsSlide 0
    $layer.Opacity = 0
    $layer.BeginAnimation([Windows.UIElement]::OpacityProperty, (New-Object Windows.Media.Animation.DoubleAnimation 0, 1, ([Windows.Duration][TimeSpan]::FromMilliseconds(260))))
    $sc = New-Object Windows.Media.ScaleTransform 0.96, 0.96
    $card.RenderTransformOrigin = '0.5,0.5'
    $card.RenderTransform = $sc
    $ga = New-Object Windows.Media.Animation.DoubleAnimation 0.96, 1, ([Windows.Duration][TimeSpan]::FromMilliseconds(320))
    $ga.EasingFunction = New-Object Windows.Media.Animation.CubicEase -Property @{ EasingMode = 'EaseOut' }
    $sc.BeginAnimation([Windows.Media.ScaleTransform]::ScaleXProperty, $ga)
    $sc.BeginAnimation([Windows.Media.ScaleTransform]::ScaleYProperty, $ga)
    [void]$next.Focus()
}
#endregion
