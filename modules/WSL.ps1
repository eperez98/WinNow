function Get-WNWslExecutable {
    $system = if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) { 'Sysnative' } else { 'System32' }
    $exe = Join-Path $env:SystemRoot "$system\wsl.exe"
    if (Test-Path -LiteralPath $exe -PathType Leaf) { $exe }
}

function Get-WNWslInstalled {
    $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss'
    $default = (Get-ItemProperty -LiteralPath $key -Name DefaultDistribution -ErrorAction SilentlyContinue).DefaultDistribution
    Get-ChildItem -LiteralPath $key -ErrorAction SilentlyContinue | ForEach-Object {
        $entry = Get-ItemProperty -LiteralPath $_.PSPath -ErrorAction SilentlyContinue
        if ($entry.DistributionName) {
            [pscustomobject]@{ Name = [string]$entry.DistributionName; Default = $_.PSChildName -eq $default; Version = $entry.Version }
        }
    } | Sort-Object Name
}

function ConvertTo-WNWslArguments {
    param([string[]]$Values)
    ($Values | ForEach-Object {
        if ($_ -match '^[^\s"]+$') { return $_ }
        $escaped = [regex]::Replace($_, '(\\*)"', '$1$1\"')
        $escaped = [regex]::Replace($escaped, '(\\+)$', '$1$1')
        '"' + $escaped + '"'
    }) -join ' '
}

function Invoke-WNWslNative {
    param([string]$Path, [string[]]$Parameters)
    & $Path @Parameters 2>&1 | ForEach-Object { Write-Host ("$_" -replace [char]0, '') }
    return $LASTEXITCODE
}

function Invoke-WNWslInstall {
    $exe = Get-WNWslExecutable
    if (-not $exe) { return [pscustomobject]@{ Code = -1; Text = (T 'wsl.unavailable') } }

    # The inbox WSL installer needs a console and may prompt during first-run setup.
    $process = $null
    try {
        $process = Start-Process -FilePath $exe -ArgumentList '--install' -WindowStyle Normal -PassThru -ErrorAction Stop
        $step = T 'wsl.installConsole'
        Write-Host $step
        [void]$process.Handle
        $process.WaitForExit()
        $code = $process.ExitCode
        $unconfirmed = $false
        if ($code -in 1641,3010) { $summary = T 'wsl.restart' }
        elseif ($code -eq 0) {
            $status = Get-WNWslStatus
            $unconfirmed = $status.State -ne 'Installed'
            $summary = if ($unconfirmed) { T 'wsl.installUnconfirmed' } else { T 'wsl.stateInstalled' }
        } else { $summary = T 'wsl.failed' (T 'wsl.actionInstallWsl') $code }
        return [pscustomobject]@{ Code = $code; Text = ($step, $summary -join [Environment]::NewLine); Unconfirmed = $unconfirmed }
    } catch {
        return [pscustomobject]@{ Code = -1; Text = $_.Exception.Message }
    } finally {
        if ($process) { $process.Dispose() }
    }
}

function Invoke-WNWslAction {
    param(
        [Parameter(Mandatory)][ValidateSet('Status','Online','InstallWsl','UninstallWsl','InstallDistro','RemoveDistro','Open','QuickUpdate','UpdateWsl','Default','Start','Stop','Shutdown')][string]$Action,
        [string]$Distribution
    )
    $exe = Get-WNWslExecutable
    if (-not $exe -or ($WN.OSBuild -and $WN.OSBuild -lt 19041)) { Write-WNStatus (T 'wsl.unavailable') Warn 'WSL'; return }
    if ($Action -eq 'InstallDistro' -and $Distribution -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') {
        Write-WNStatus (T 'wsl.chooseCatalog') Warn 'WSL'; return
    }
    if ($Action -in 'Open','QuickUpdate','Default','Start','Stop','RemoveDistro' -and $Distribution -notin @(Get-WNWslInstalled | ForEach-Object Name)) {
        Write-WNStatus (T 'wsl.chooseInstalled') Warn 'WSL'; return
    }
    if ($Action -notin 'Status','Online','Open') {
        if (-not (Test-WNCanChange)) { return }
        if ($WN.DryRun) { Write-WNStatus (T 'wsl.sim' (T "wsl.action$Action") $Distribution) Dry 'WSL'; return }
    }
    if ($Action -in 'UninstallWsl','RemoveDistro') {
        $report = Invoke-WNWslRemoval $Action $Distribution
        if ($report.Text) { Write-Host $report.Text }
        if ($report.Code -in 1641,3010) { Write-WNStatus (T 'wsl.restart') Info 'WSL' }
        elseif ($report.Code -eq 0) { Write-WNStatus (T 'wsl.done' (T "wsl.action$Action")) Ok 'WSL' }
        else { Write-WNStatus (T 'wsl.failed' (T "wsl.action$Action") $report.Code) Error 'WSL' }
        return
    }
    if ($Action -eq 'InstallWsl') {
        $report = Invoke-WNWslInstall
        if ($report.Text) { Write-Host $report.Text }
        if ($report.Code -notin 0,1641,3010) { Write-WNStatus (T 'wsl.failed' (T 'wsl.actionInstallWsl') $report.Code) Error 'WSL' }
        return
    }
    $update = @'
as_admin() {
    if [ "$(id -u)" -eq 0 ]; then "$@";
    elif command -v sudo >/dev/null 2>&1; then sudo "$@";
    else printf '%s\n' 'A Linux account with sudo is required.'; return 1; fi
}
if command -v apt-get >/dev/null 2>&1; then
    as_admin apt-get update && as_admin apt-get upgrade
elif command -v dnf >/dev/null 2>&1; then
    as_admin dnf upgrade --refresh
elif command -v zypper >/dev/null 2>&1; then
    as_admin zypper refresh && as_admin zypper update
elif command -v pacman >/dev/null 2>&1; then
    as_admin pacman -Syu
elif command -v apk >/dev/null 2>&1; then
    as_admin apk update && as_admin apk upgrade
else
    printf '%s\n' 'No supported package manager found. Consult your distribution documentation.'
    false
fi
result=$?
printf '\nPackage update exit code: %s\n\n' "$result"
exec "${SHELL:-/bin/sh}" -l
'@
    $update = $update.Replace([string][char]13, '')
    $parameters = switch ($Action) {
        Status { '--status' }
        Online { '--list', '--online' }
        InstallDistro { '--install', '--distribution', $Distribution, '--no-launch' }
        Open { '--distribution', $Distribution, '--cd', '~' }
        QuickUpdate { '--distribution', $Distribution, '--cd', '~', '--exec', 'sh', '-c', $update }
        UpdateWsl { '--update' }
        Default { '--set-default', $Distribution }
        Start { '--distribution', $Distribution, '--exec', 'sleep', '2147483647' }
        Stop { '--terminate', $Distribution }
        Shutdown { '--shutdown' }
    }
    if ($Action -eq 'Start') {
        $running = @(Get-WNWslDistroState | Where-Object { $_.Name -eq $Distribution -and $_.State -eq 'Running' })
        if (-not $running.Count) {
            $process = Start-Process -FilePath $exe -ArgumentList (ConvertTo-WNWslArguments $parameters) -WindowStyle Hidden -PassThru -ErrorAction Stop
            try {
                if ($process.WaitForExit(1200) -and $process.ExitCode -ne 0) {
                    Write-WNStatus (T 'wsl.failed' (T 'wsl.actionStart') $process.ExitCode) Error 'WSL'
                }
            } finally { $process.Dispose() }
        }
        return
    }
    if ($Action -in 'Open','QuickUpdate') {
        Start-Process -FilePath $exe -ArgumentList (ConvertTo-WNWslArguments $parameters) -ErrorAction Stop
        return
    }
    $code = Invoke-WNWslNative -Path $exe -Parameters $parameters
    if ($code -eq 0) {
        Write-WNStatus (T 'wsl.done' (T "wsl.action$Action")) Ok 'WSL'
        if ($Action -eq 'InstallDistro') { Start-Process -FilePath $exe -ArgumentList (ConvertTo-WNWslArguments @('--distribution',$Distribution)) -ErrorAction Stop }
    } else {
        Write-WNStatus (T 'wsl.failed' (T "wsl.action$Action") $code) Error 'WSL'
    }
}

function Show-WNWslMenu {
    while ($true) {
        $items = foreach ($action in 'Status','InstallWsl','UninstallWsl','InstallDistro','Open','QuickUpdate','UpdateWsl','Default','Stop','RemoveDistro','Shutdown','Online') {
            @{ Label = (T "wsl.action$action"); Value = $action }
        }
        $choice = Show-WNMenu -Title (T 'wsl.title') -Subtitle (T 'wsl.advice') -Items @($items) -BackLabel (T 'menu.back')
        if (-not $choice) { return }
        $distro = ''
        if ($choice -eq 'InstallDistro') {
            $online = Read-WNWslCommand -Parameters @('--list','--online') -TimeoutSeconds 45
            if ($online.Code -ne 0) { Write-WNStatus (T 'wsl.catalogFailed') Warn 'WSL'; Write-Host $online.Text; Wait-WNKey; continue }
            $catalog = foreach ($entry in (ConvertFrom-WNWslCatalog $online.Text)) { @{ Label = $entry.Name; Value = $entry.Id; Hint = $entry.Id } }
            $distro = Show-WNMenu -Title (T 'wsl.catalog') -Items @($catalog) -BackLabel (T 'menu.back')
            if (-not $distro) { continue }
        } elseif ($choice -in 'Open','QuickUpdate','Default','Start','Stop','RemoveDistro') {
            $installed = @(Get-WNWslInstalled)
            if (-not $installed.Count) { Write-WNStatus (T 'wsl.chooseInstalled') Warn 'WSL'; Wait-WNKey; continue }
            $options = foreach ($d in $installed) { @{ Label = $d.Name; Value = $d.Name; Hint = $(if ($d.Default) { T 'wsl.default' }) } }
            $distro = Show-WNMenu -Title (T 'wsl.installed') -Items @($options) -BackLabel (T 'menu.back')
            if (-not $distro) { continue }
        }
        $question = Get-WNWslActionQuestion $choice $distro
        $requireInput = $choice -in 'UninstallWsl','RemoveDistro'
        if ($choice -notin 'Status','Online','Open' -and -not (Read-WNConfirm $question -RequireInput:$requireInput)) { continue }
        Invoke-WNWslAction -Action $choice -Distribution $distro
        if ($choice -notin 'Open','QuickUpdate' -or $WN.DryRun) { Wait-WNKey }
    }
}


function Read-WNWslCommand {
    param([string[]]$Parameters, [int]$TimeoutSeconds = 20, [switch]$Stream)
    $exe = Get-WNWslExecutable
    if (-not $exe) { return [pscustomobject]@{ Code = -1; Text = (T 'wsl.unavailable') } }
    $info = New-Object Diagnostics.ProcessStartInfo
    $info.FileName = $exe
    $info.Arguments = ConvertTo-WNWslArguments $Parameters
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    $info.RedirectStandardInput = $true
    $process = New-Object Diagnostics.Process
    $process.StartInfo = $info
    $text = New-Object Text.StringBuilder
    $started = $false
    try {
        $started = $process.Start()
        $process.StandardInput.Close()
        $pipes = foreach ($pipe in $process.StandardOutput.BaseStream, $process.StandardError.BaseStream) {
            $bytes = New-Object byte[] 4096
            @{ Pipe = $pipe; Bytes = $bytes; Pending = $pipe.ReadAsync($bytes, 0, $bytes.Length); Decoder = $null }
        }
        $deadline = [DateTime]::UtcNow.AddSeconds($TimeoutSeconds)
        while (@($pipes | Where-Object Pending).Count) {
            if ([DateTime]::UtcNow -ge $deadline) { throw (T 'wsl.timeout') }
            foreach ($pipe in $pipes) {
                if (-not $pipe.Pending -or -not $pipe.Pending.IsCompleted) { continue }
                $count = $pipe.Pending.GetAwaiter().GetResult()
                if ($count -eq 0) { $pipe.Pending = $null; continue }
                if (-not $pipe.Decoder) {
                    $utf16 = $count -gt 1 -and ($pipe.Bytes[1] -eq 0 -or ($pipe.Bytes[0] -eq 255 -and $pipe.Bytes[1] -eq 254))
                    $encoding = if ($utf16) { [Text.Encoding]::Unicode } else { [Text.Encoding]::UTF8 }
                    $pipe.Decoder = $encoding.GetDecoder()
                }
                $chars = New-Object char[] ($count + 2)
                $length = $pipe.Decoder.GetChars($pipe.Bytes, 0, $count, $chars, 0)
                if ($length) {
                    $chunk = (-join $chars[0..($length - 1)]).TrimStart([char]0xFEFF)
                    [void]$text.Append($chunk)
                    if ($Stream) { Write-Host -NoNewline $chunk }
                }
                $pipe.Pending = $pipe.Pipe.ReadAsync($pipe.Bytes, 0, $pipe.Bytes.Length)
            }
            Start-Sleep -Milliseconds 25
        }
        if (-not $process.WaitForExit(2000)) { throw (T 'wsl.timeout') }
        return [pscustomobject]@{ Code = $process.ExitCode; Text = $text.ToString().Trim() }
    } catch {
        return [pscustomobject]@{ Code = -1; Text = ("$text" + [Environment]::NewLine + $_.Exception.Message).Trim() }
    } finally {
        if ($started -and -not $process.HasExited) { try { $process.Kill() } catch { } }
        $process.Dispose()
    }
}

function Get-WNWslActionQuestion {
    param([string]$Action, [string]$Distribution)
    switch ($Action) {
        RemoveDistro { T 'wsl.confirmRemoveDistro' $Distribution }
        UninstallWsl { T 'wsl.confirmUninstallWsl' }
        default { T 'wsl.confirm' (T "wsl.action$Action") $Distribution }
    }
}

function Test-WNWslPackageInstalled {
    $installed = Test-Path -LiteralPath (Join-Path $env:ProgramFiles 'WSL\wsl.exe') -PathType Leaf
    return ($installed -or [bool](Get-AppxPackage -AllUsers -Name 'MicrosoftCorporationII.WindowsSubsystemForLinux' -ErrorAction Stop))
}

function Write-WNWslRemovalStep {
    param([Collections.Generic.List[string]]$Output, [string]$Message, [switch]$Stream)
    $Output.Add($Message)
    if ($Stream) { Write-Host $Message }
}

function Invoke-WNWslRemoval {
    param([ValidateSet('UninstallWsl','RemoveDistro')][string]$Action, [string]$Distribution, [switch]$Stream)
    if ($WN.DryRun) {
        return [pscustomobject]@{ Code = 0; Text = (T 'wsl.sim' (T "wsl.action$Action") $Distribution); Simulated = $true }
    }
    if (-not (Test-WNCanChange)) { return [pscustomobject]@{ Code = -1; Text = (T 'wsl.admin') } }
    if ($Action -eq 'RemoveDistro') {
        if (-not $Distribution -or $Distribution -notin @(Get-WNWslInstalled | ForEach-Object Name)) {
            return [pscustomobject]@{ Code = -1; Text = (T 'wsl.chooseInstalled') }
        }
        $report = Read-WNWslCommand -Parameters @('--unregister', $Distribution) -TimeoutSeconds 600 -Stream:$Stream
        if ($report.Code -eq 0) {
            $summary = if ($Distribution -in @(Get-WNWslInstalled | ForEach-Object Name)) {
                $report.Code = -1
                T 'wsl.distroStillRegistered' $Distribution
            } else { T 'wsl.distroRemoved' $Distribution }
            $report.Text = ($report.Text, $summary -join [Environment]::NewLine).Trim()
        }
        return $report
    }

    $output = [Collections.Generic.List[string]]::new()
    $restart = $false
    try {
        Write-WNWslRemovalStep $output (T 'wsl.checkingPackage') -Stream:$Stream
        if (Test-WNWslPackageInstalled) {
            Write-WNWslRemovalStep $output (T 'wsl.removingPackage') -Stream:$Stream
            $report = Read-WNWslCommand -Parameters @('--uninstall') -TimeoutSeconds 600 -Stream:$Stream
            if ($report.Text) { $output.Add($report.Text) }
            if ($report.Code -notin 0,1,1641,3010) {
                $report.Text = $output -join [Environment]::NewLine
                return $report
            }
            $restart = $report.Code -in 1641,3010
            if (-not $restart) {
                for ($attempt = 0; $attempt -lt 10 -and (Test-WNWslPackageInstalled); $attempt++) {
                    Start-Sleep -Milliseconds 500
                }
                if (Test-WNWslPackageInstalled) {
                    $output.Add((T 'wsl.uninstallStillInstalled'))
                    return [pscustomobject]@{ Code = -1; Text = ($output -join [Environment]::NewLine) }
                }
                Write-WNWslRemovalStep $output (T 'wsl.packageRemoved') -Stream:$Stream
            }
        } else {
            Write-WNWslRemovalStep $output (T 'wsl.packageAbsent') -Stream:$Stream
        }
        $feature = 'Microsoft-Windows-Subsystem-Linux'
        $state = (Get-WindowsOptionalFeature -Online -FeatureName $feature -ErrorAction Stop).State
        if ($state -in 'Enabled','EnablePending') {
            Write-WNWslRemovalStep $output (T 'wsl.disablingFeature') -Stream:$Stream
            $result = Disable-WindowsOptionalFeature -Online -FeatureName $feature -NoRestart -ErrorAction Stop
            if ($result.RestartNeeded) { $restart = $true }
        } elseif ($state -eq 'DisablePending') { $restart = $true }
        if ($restart) {
            $output.Add((T 'wsl.restart'))
            return [pscustomobject]@{ Code = 3010; Text = ($output -join [Environment]::NewLine) }
        }

        Write-WNWslRemovalStep $output (T 'wsl.verifyingRemoval') -Stream:$Stream
        $status = Get-WNWslStatus
        if ($status.State -ne 'Missing') {
            $output.Add((T 'wsl.removalUnverified'))
            if ($status.Details) { $output.Add($status.Details) }
            return [pscustomobject]@{ Code = -1; Text = ($output -join [Environment]::NewLine) }
        }
        $output.Add((T 'wsl.platformAbsent'))
        return [pscustomobject]@{ Code = 0; Text = ($output -join [Environment]::NewLine) }
    } catch {
        $output.Add($_.Exception.Message)
        return [pscustomobject]@{ Code = -1; Text = ($output -join [Environment]::NewLine) }
    }
}

function ConvertFrom-WNWslCatalog {
    param([string]$Text)
    $found = @{}
    foreach ($line in ($Text -split '\r?\n')) {
        if ($line -notmatch '^\s*(?<id>[A-Za-z0-9][A-Za-z0-9._-]*)[ \t]{2,}(?<title>\S.*)\s*$') { continue }
        $id = $matches.id
        if ($id -in 'NAME','NOMBRE','NOME','NOM','NAAM','BEZEICHNUNG','NAMEID' -or $found.ContainsKey($id)) { continue }
        $found[$id] = $true
        [pscustomobject]@{ Id = $id; Name = $matches.title.Trim(); Label = "$($matches.title.Trim())  ($id)" }
    }
}

function Get-WNWslStatus {
    $exe = Get-WNWslExecutable
    if (-not $exe) { return [pscustomobject]@{ State = 'Missing'; Version = ''; Details = (T 'wsl.unavailable') } }
    $version = Read-WNWslCommand -Parameters @('--version')
    $status = Read-WNWslCommand -Parameters @('--status')
    $number = ''
    if ($version.Code -eq 0 -and $version.Text -match '(?im)^[^\r\n]*\bWSL\b[^\r\n]*?[:：]\s*(\d+(?:\.\d+)+)') { $number = $matches[1] }
    # The Windows launcher returns 50 from --status and 1 from --version when WSL is absent.
    $state = if ($number -or $status.Code -eq 0) { 'Installed' }
        elseif (($status.Code -eq 50 -and $version.Code -eq 1) -or
            $status.Text -match 'WSL_E_WSL_NOT_INSTALLED|WSL_E_WSL_OPTIONAL_COMPONENT_REQUIRED|0x8007019e') { 'Missing' }
        else { 'Unknown' }
    [pscustomobject]@{ State = $state; Version = $number; Details = $status.Text }
}

function Get-WNWslDistroState {
    $installed = @(Get-WNWslInstalled)
    if (-not $installed.Count) { return }
    $running = Read-WNWslCommand -Parameters @('--list', '--running', '--quiet')
    $names = @($running.Text -split '\r?\n' | ForEach-Object { $_.Trim() })
    foreach ($item in $installed) {
        $state = if ($item.Name -in $names) { 'Running' } elseif ($running.Code -eq 0 -or $running.Text -match 'WSL_E_DISTRO_NOT_FOUND|WSL_E_DISTRO_NOT_RUNNING') { 'Stopped' } else { 'Unknown' }
        [pscustomobject]@{ Name = $item.Name; Default = $item.Default; Version = $item.Version; State = $state }
    }
}

function Add-WNGuiWslOutput {
    param([string]$Line)
    $box = $script:WNGui.WslOutput
    $clean = $Line -replace ([string][char]27 + '\[[0-?]*[ -/]*[@-~]'), ''
    $box.AppendText(($clean -replace '\r(?!\n)', [Environment]::NewLine))
    $box.ScrollToEnd()
}

function Invoke-WNGuiWslRefresh {
    param([ValidateSet('Status','Distros','Catalog')][string]$Tab)
    $g = $script:WNGui
    if ($g.WslRefreshing[$Tab]) { return }
    $g.WslRefreshing[$Tab] = $true
    $g.WslMessages[$Tab].Text = T 'wsl.checking'
    switch ($Tab) {
        Status {
            $g.WslVersion.Text = ''
            $g.WslStatusDetails.Text = ''
            Start-WNGuiJob -Label (T 'wsl.tabStatus') -OnOutput {} -Script { Get-WNWslStatus }.ToString() -OnDone {
                param($result)
                $g = $script:WNGui
                $g.WslRefreshing.Status = $false
                $s = $result | Select-Object -First 1
                if (-not $s) { $g.WslMessages.Status.Text = T 'wsl.stateUnknown'; return }
                $g.WslMessages.Status.Text = T "wsl.state$($s.State)"
                $g.WslVersion.Text = if ($s.Version) { T 'wsl.versionValue' $s.Version } elseif ($s.State -ne 'Missing') { T 'wsl.versionUnknown' } else { '' }
                $g.WslStatusDetails.Text = $s.Details
                $g.WslInstallButton.Visibility = if ($s.State -eq 'Installed') { 'Collapsed' } else { 'Visible' }
                $g.WslUpdateButton.Visibility = if ($s.State -eq 'Missing') { 'Collapsed' } else { 'Visible' }
                $g.WslShutdownButton.Visibility = if ($s.State -eq 'Installed') { 'Visible' } else { 'Collapsed' }
                $g.WslUninstallButton.Visibility = $g.WslShutdownButton.Visibility
            }
        }
        Distros {
            Start-WNGuiJob -Label (T 'wsl.tabDistros') -OnOutput {} -Script { Get-WNWslDistroState }.ToString() -OnDone {
                param($distros)
                $g = $script:WNGui
                $g.WslRefreshing.Distros = $false
                $g.WslMessages.Distros.Text = if ($distros.Count) { T 'wsl.installedCount' $distros.Count } else { T 'wsl.chooseInstalled' }
                $g.WslCards.Children.Clear()
                foreach ($d in $distros) { [void]$g.WslCards.Children.Add((New-WNGuiWslDistroCard $d)) }
            }
        }
        Catalog {
            Start-WNGuiJob -Label (T 'wsl.tabCatalog') -OnOutput {} -Script { Read-WNWslCommand -Parameters @('--list','--online') -TimeoutSeconds 45 }.ToString() -OnDone {
                param($result)
                $g = $script:WNGui
                $g.WslRefreshing.Catalog = $false
                $r = $result | Select-Object -First 1
                $g.WslOnline = @(if ($r -and $r.Code -eq 0) {
                    ConvertFrom-WNWslCatalog $r.Text | ForEach-Object { ConvertTo-WNGuiWslCatalogRow $_ }
                })
                if (-not $g.WslOnline.Count) {
                    $g.WslMessages.Catalog.Text = T 'wsl.catalogFailed'
                    $g.WslCatalogDetails.Text = $r.Text
                    $g.WslCatalogDetails.Visibility = if ($r.Text) { 'Visible' } else { 'Collapsed' }
                } else {
                    $g.WslCatalogDetails.Visibility = 'Collapsed'
                }
                Update-WNGuiWslCatalogFilter
            }
        }
    }
}

function Get-WNWslDistroBrand {
    param([string]$Id)
    switch -Regex ($Id) {
        '^ubuntu'                              { return @{ Family = 'Ubuntu'; Icon = 'ubuntu' } }
        '^linux[ ._-]?mint'                    { return @{ Family = 'Ubuntu'; Icon = 'linuxmint' } }
        '^debian'                              { return @{ Family = 'Debian'; Icon = 'debian' } }
        '^kali'                                { return @{ Family = 'Debian'; Icon = 'kalilinux'; Rolling = $true } }
        '^elxr'                                { return @{ Family = 'Debian'; Icon = 'elxr' } }
        '^almalinux'                           { return @{ Family = 'RHEL'; Icon = 'almalinux' } }
        '^oracle[ ._-]?linux'                  { return @{ Family = 'RHEL'; Icon = 'oraclelinux' } }
        '^(rlcplus|rocky|ciq)'                 { return @{ Family = 'RHEL'; Icon = 'rockylinux' } }
        '^(rhel|red[ ._-]?hat)'                { return @{ Family = 'RHEL'; Icon = 'redhat' } }
        '^opensuse[ ._-]*tumbleweed'           { return @{ Family = 'SUSE'; Icon = 'opensuse'; Rolling = $true } }
        '^opensuse'                            { return @{ Family = 'SUSE'; Icon = 'opensuse' } }
        '^suse'                                { return @{ Family = 'SUSE'; Icon = 'suse' } }
        '^fedora'                              { return @{ Family = 'Fedora'; Icon = 'fedora' } }
        '^arch'                                { return @{ Family = 'Arch Linux'; Icon = 'archlinux'; Rolling = $true } }
        '^cachyos'                             { return @{ Family = 'Arch Linux'; Icon = 'cachyos'; Rolling = $true } }
        '^azure[ ._-]?linux'                   { return @{ Family = 'Azure Linux'; Icon = 'azurelinux' } }
        '^alpine'                              { return @{ Family = 'Alpine'; Icon = 'alpinelinux' } }
        '^gentoo'                              { return @{ Family = 'Gentoo'; Icon = 'gentoo'; Rolling = $true } }
        '^nixos'                               { return @{ Family = 'NixOS'; Icon = 'nixos' } }
        '^void'                                { return @{ Family = 'Void Linux'; Icon = 'voidlinux'; Rolling = $true } }
        default                                { return @{ Family = (T 'wsl.catalogOther'); Icon = 'tux' } }
    }
}

function Get-WNGuiWslLogo {
    param([string]$Icon)
    $g = $script:WNGui
    if (-not $g.WslLogos) { $g.WslLogos = @{} }
    if (-not $g.WslLogos.ContainsKey($Icon)) {
        $bitmap = Get-WNGuiBitmap "WSL\$Icon.png"
        if (-not $bitmap -and $Icon -ne 'tux') { $bitmap = Get-WNGuiWslLogo 'tux' }
        $g.WslLogos[$Icon] = $bitmap
    }
    $g.WslLogos[$Icon]
}

function ConvertTo-WNGuiWslCatalogRow {
    param($Entry)
    $brand = Get-WNWslDistroBrand $Entry.Id
    $pattern = '(?i)(?:^|[\s_-])(?<version>\d{1,4}(?:[._]\d{1,4}){0,3}(?:[\s_-]+SP\d+)?)(?![\w.])'
    $release = if ($brand.Rolling) { T 'wsl.catalogRolling' }
        elseif ($Entry.Name -match $pattern -or $Entry.Id -match $pattern) {
            T 'wsl.catalogVersion' ($Matches.version -replace '(?<=\d)_(?=\d)', '.' -replace '[-_]SP', ' SP')
        } else { T 'wsl.catalogVersionUnknown' }
    [pscustomobject]@{
        Id = $Entry.Id
        Name = $Entry.Name
        Family = $brand.Family
        Icon = (Get-WNGuiWslLogo $brand.Icon).PSObject.BaseObject
        Metadata = "$release  |  $($Entry.Id)"
        Description = T "wsl.brand.$($brand.Icon)"
    }
}

function Update-WNGuiWslCatalogFilter {
    $g = $script:WNGui
    $q = $g.WslSearch.Text.Trim()
    [object[]]$list = @($g.WslOnline | Where-Object {
        -not $q -or "$($_.Name) $($_.Family) $($_.Metadata) $($_.Description)".IndexOf($q, [StringComparison]::CurrentCultureIgnoreCase) -ge 0
    } | Sort-Object Family)
    $selected = $g.WslCatalogList.SelectedItem.Id
    $view = [Windows.Data.ListCollectionView]::new($list)
    $view.GroupDescriptions.Add([Windows.Data.PropertyGroupDescription]::new('Family'))
    $g.WslCatalogList.ItemsSource = $view
    if ($g.WslOnline.Count) { $g.WslMessages.Catalog.Text = T 'wsl.catalogCount' $list.Count }
    $g.WslCatalogList.SelectedItem = $list | Where-Object Id -eq $selected | Select-Object -First 1
    if ($g.WslCatalogList.SelectedIndex -lt 0 -and $list.Count) { $g.WslCatalogList.SelectedIndex = 0 }
}

function Start-WNGuiWslOperation {
    param([string]$Action, [string]$Distro)
    $g = $script:WNGui
    if ($g.Job) { return }
    $label = T "wsl.action$Action"
    $destructive = $Action -in 'RemoveDistro','UninstallWsl'
    if ($Action -notin 'Open','Start' -and -not (Confirm-WNGui (Get-WNWslActionQuestion $Action $Distro) -Danger:$destructive -Plain)) { return }
    if ($Action -eq 'InstallDistro' -and $Distro -notin @($g.WslOnline | ForEach-Object Id)) { return }

    if ($Action -in 'Open','QuickUpdate','Start','Default','Stop') {
        Start-WNGuiJob -Label $label -Arguments @($Action, $Distro, $WN.DryRun) -NoRp $true -OnOutput { param($line) $script:WNGui.WslMessages.Distros.Text = $line.Trim() } -Script {
            param($action,$name,$dry)
            $WN.DryRun = $dry
            Invoke-WNWslAction -Action $action -Distribution $name
        }.ToString() -OnDone {
            if ($script:WNGui.Current -eq 'wsl' -and $script:WNGui.WslTab -eq 'Distros') { Invoke-WNGuiWslRefresh Distros }
        }
        return
    }

    $tab = switch ($Action) {
        InstallDistro { 'Catalog' }
        RemoveDistro { 'Distros' }
        default { 'Status' }
    }
    if ($g.WslProgressTab) { $g.WslProgressHosts[$g.WslProgressTab].Content = $null }
    $g.WslProgressTab = $tab
    $g.WslProgressHosts[$tab].Content = $g.WslProgress
    $g.WslProgress.Visibility = 'Visible'
    $g.WslProgressBar.Visibility = 'Visible'
    $g.WslProgressTitle.Text = $label
    $g.WslOutput.Clear()
    $step = if ($Action -eq 'InstallWsl' -and -not $WN.DryRun) { T 'wsl.executingInstall' } else { T 'wsl.operationStarted' $label }
    Add-WNGuiWslOutput ($step + [Environment]::NewLine)
    $g.WslProgress.BringIntoView()
    Start-WNGuiJob -Label $label -Arguments @($Action,$Distro,$WN.DryRun) -NoRp $true -OnOutput { param($line) Add-WNGuiWslOutput $line } -Script {
        param($action,$name,$dry)
        $WN.DryRun = $dry
        if ($action -in 'UninstallWsl','RemoveDistro') { return (Invoke-WNWslRemoval $action $name -Stream) }
        if ($dry) { return [pscustomobject]@{ Code = 0; Text = (T 'wsl.sim' (T "wsl.action$action") $name); Simulated = $true } }
        if (-not (Test-WNCanChange)) { return [pscustomobject]@{ Code = -1; Text = (T 'wsl.admin') } }
        if ($action -eq 'InstallWsl') { return (Invoke-WNWslInstall) }
        $parameters = switch ($action) {
                UpdateWsl { '--update' }
            Shutdown { '--shutdown' }
            InstallDistro { '--install','--distribution',$name,'--no-launch' }
        }
        $report = Read-WNWslCommand -Parameters $parameters -TimeoutSeconds 1800 -Stream
        if ($report.Code -eq 0 -and $action -eq 'InstallDistro') {
            try {
                Start-Process -FilePath (Get-WNWslExecutable) -ArgumentList (ConvertTo-WNWslArguments @('--distribution',$name)) -ErrorAction Stop
            } catch {
                $report.Text += [Environment]::NewLine + (T 'wsl.openFailed' $_.Exception.Message)
            }
        }
        $report
    }.ToString() -OnDone {
        param($result)
        $g = $script:WNGui
        $r = $result | Select-Object -First 1
        $g.WslProgressBar.Visibility = 'Collapsed'
        $operation = $g.WslProgressTitle.Text
        $summary = if ($r -and $r.Simulated) { T 'title.sim' }
            elseif ($r -and $r.Code -in 1641,3010) { T 'wsl.restart' }
            elseif ($r -and $r.Unconfirmed) { T 'wsl.installUnconfirmed' }
            elseif ($r -and $r.Code -eq 0) { T 'wsl.completed' }
            elseif ($r) { T 'wsl.failed' $operation $r.Code }
            else { T 'wsl.noResult' }
        $g.WslProgressTitle.Text = "$operation — $summary"
        if ($r.Text) { $g.WslOutput.Clear(); Add-WNGuiWslOutput $r.Text }
        else { Add-WNGuiWslOutput ([Environment]::NewLine + $summary) }
        if ($g.Current -eq 'wsl' -and $g.WslTab -in 'Status','Distros' -and $r -and -not $r.Simulated) {
            Invoke-WNGuiWslRefresh $g.WslTab
        }
    }
}

function New-WNGuiWslDistroCard {
    param($Distro)
    $detail = if ($Distro.Version) { "WSL $($Distro.Version)" } else { T 'wsl.versionUnknown' }
    $detail += "  |  $(T "wsl.distro$($Distro.State)")"
    if ($Distro.Default) { $detail += "  |  $(T 'wsl.default')" }
    $power = if ($Distro.State -eq 'Running') { 'Stop' } else { 'Start' }
    $terminal = New-WNGuiButton (T 'wsl.shortOpen') -Icon 'E756' -Accent -Tag $Distro.Name -OnClick { Start-WNGuiWslOperation Open $this.Tag }
    $toggle = New-WNGuiButton (T "wsl.short$power") -Icon 'E7E8' -Tag @{ Action = $power; Name = $Distro.Name } -OnClick {
        Start-WNGuiWslOperation $this.Tag.Action $this.Tag.Name
    }
    $more = New-WNGuiButton '' -Icon 'E700' -Always -OnClick {
        $this.ContextMenu.PlacementTarget = $this
        $this.ContextMenu.IsOpen = $true
    }
    $more.ToolTip = T 'wsl.more'
    [Windows.Automation.AutomationProperties]::SetName($more, $more.ToolTip)
    $more.ContextMenu = New-Object Windows.Controls.ContextMenu
    foreach ($action in 'QuickUpdate','Default','RemoveDistro') {
        $item = New-Object Windows.Controls.MenuItem -Property @{
            Header = (T "wsl.action$action"); Tag = @{ Action = $action; Name = $Distro.Name }
        }
        $item.Add_Click({ Start-WNGuiWslOperation $this.Tag.Action $this.Tag.Name })
        [void]$more.ContextMenu.Items.Add($item)
    }
    $brand = Get-WNWslDistroBrand $Distro.Name
    $logo = [Windows.Controls.Image]::new()
    $logo.Source = Get-WNGuiWslLogo $brand.Icon
    $logo.Width = 46
    $logo.Height = 34
    $logo.Margin = '0,0,12,0'
    [Windows.Media.RenderOptions]::SetBitmapScalingMode($logo, 'HighQuality')
    $heading = [Windows.Controls.DockPanel]::new()
    [Windows.Controls.DockPanel]::SetDock($logo, 'Left')
    [void]$heading.Children.Add($logo)
    [void]$heading.Children.Add((New-WNGuiPanel -Orientation Vertical -Children @(
        (New-WNGuiText $Distro.Name -Bold -Wrap -Size 16),
        (New-WNGuiText $detail -Dim -Wrap)
    )))
    New-WNGuiGlass (New-WNGuiPanel -Orientation Vertical -Children @(
        $heading, (New-WNGuiPanel -Wrap -Children @($terminal, $toggle, $more))
    ))
}

function Show-WNGuiWslTab {
    param([string]$Tab)
    $g = $script:WNGui
    $button = $g.WslTabs.Children | Where-Object Tag -eq $Tab | Select-Object -First 1
    if ($button -and -not $button.IsChecked) { $button.IsChecked = $true; return }
    $previous = $g.WslContent.Content
    $previousTab = $g.WslTab
    $g.WslTab = $Tab
    $g.WslContent.Content = $g.WslViews[$Tab]
    if ($previous -and $previousTab -ne $Tab) {
        $order = @('Status', 'Distros', 'Catalog')
        $offset = if ([array]::IndexOf($order, $Tab) -gt [array]::IndexOf($order, $previousTab)) { 22 } else { -22 }
        Start-WNGuiContentMotion $g.WslContent $offset
    }
    if ($Tab -ne 'Catalog' -or -not $g.WslOnline.Count) { Invoke-WNGuiWslRefresh $Tab }
}

function Build-WNGuiWsl {
    param($p)
    $g = $script:WNGui
    $g.WslViews = @{}
    $g.WslProgressHosts = @{}
    $g.WslRefreshing = @{}
    $g.WslMessages = @{}
    foreach ($tab in 'Status','Distros','Catalog') {
        $g.WslMessages[$tab] = New-WNGuiText '' -Bold -Wrap -Margin '0,0,0,8'
        $g.WslProgressHosts[$tab] = [Windows.Controls.ContentControl]::new()
    }
    $g.WslOnline = @()
    $g.WslContent = [Windows.Controls.ContentControl]::new()
    $g.WslContent.RenderTransform = [Windows.Media.TranslateTransform]::new()
    $viewport = [Windows.Controls.Border]::new()
    $viewport.ClipToBounds = $true
    $viewport.Child = $g.WslContent
    $g.WslTabs = New-WNGuiSegments 'wslTabs' @(
        @{ Text = (T 'wsl.tabStatus'); Value = 'Status' },
        @{ Text = (T 'wsl.tabDistros'); Value = 'Distros' },
        @{ Text = (T 'wsl.tabCatalog'); Value = 'Catalog' }
    ) { Show-WNGuiWslTab $this.Tag } -NoBodyMotion
    $g.WslTabs.Margin = '0,0,0,10'
    $g.WslVersion = New-WNGuiText '' -Wrap -Margin '0,0,0,8'
    $g.WslStatusDetails = New-WNGuiText '' -Dim -Wrap -Margin '0,0,0,10'
    $g.WslInstallButton = New-WNGuiButton (T 'wsl.actionInstallWsl') -OnClick { Start-WNGuiWslOperation InstallWsl }
    $g.WslUpdateButton = New-WNGuiButton (T 'wsl.actionUpdateWsl') -Accent -OnClick { Start-WNGuiWslOperation UpdateWsl }
    $g.WslInstallButton.Visibility = 'Collapsed'
    $g.WslUpdateButton.Visibility = 'Collapsed'
    $g.WslShutdownButton = New-WNGuiButton (T 'wsl.actionShutdown') -OnClick { Start-WNGuiWslOperation Shutdown }
    $g.WslShutdownButton.Visibility = 'Collapsed'
    $g.WslUninstallButton = New-WNGuiButton (T 'wsl.actionUninstallWsl') -Icon 'E74D' -OnClick { Start-WNGuiWslOperation UninstallWsl }
    $g.WslUninstallButton.Visibility = 'Collapsed'
    $statusActions = New-WNGuiPanel -Wrap -Children @(
        $g.WslInstallButton, $g.WslUpdateButton, $g.WslShutdownButton, $g.WslUninstallButton,
        (New-WNGuiButton (T 'wsl.refresh') -Icon 'E72C' -OnClick { Invoke-WNGuiWslRefresh Status })
    )
    $g.WslViews.Status = New-WNGuiPanel -Orientation Vertical -Children @(
        (New-WNGuiCard -Title (T 'wsl.platform') -Extra (New-WNGuiPanel -Orientation Vertical -Children @(
            $g.WslMessages.Status, $g.WslVersion, $g.WslStatusDetails, $statusActions, $g.WslProgressHosts.Status)))
        (New-WNGuiCard -Title (T 'wsl.recommendations') -Text (T 'wsl.advice'))
    )
    $g.WslCards = New-WNGuiPanel -Orientation Vertical
    $g.WslViews.Distros = New-WNGuiPanel -Orientation Vertical -Children @(
        (New-WNGuiCard -Title (T 'wsl.installed') -Extra (New-WNGuiPanel -Orientation Vertical -Children @(
            $g.WslMessages.Distros, (New-WNGuiButton (T 'wsl.refresh') -Icon 'E72C' -OnClick { Invoke-WNGuiWslRefresh Distros }))))
        $g.WslProgressHosts.Distros, $g.WslCards
    )
    $g.WslSearch = New-Object Windows.Controls.TextBox
    $g.WslSearch.Style = $g.Window.Resources['Search']
    $g.WslSearch.Tag = T 'wsl.catalogSearch'
    [Windows.Automation.AutomationProperties]::SetName($g.WslSearch, (T 'wsl.catalogSearch'))
    $g.WslSearch.Margin = '0,0,0,8'
    $g.WslSearch.Add_TextChanged({ Update-WNGuiWslCatalogFilter })
    $g.WslCatalogList = New-Object Windows.Controls.ListBox -Property @{ MaxHeight = 380; Margin = '0,0,0,8'; BorderThickness = '0'; Padding = '4' }
    $g.WslCatalogList.ItemTemplate = $g.Window.Resources['WslCatalogRow']
    $g.WslCatalogList.ItemContainerStyle = $g.Window.Resources['WslCatalogItem']
    $groups = [Windows.Controls.GroupStyle]::new()
    $groups.HeaderTemplate = $g.Window.Resources['WslCatalogGroup']
    $g.WslCatalogList.GroupStyle.Add($groups)
    [Windows.Controls.ScrollViewer]::SetHorizontalScrollBarVisibility($g.WslCatalogList, 'Disabled')
    $g.WslCatalogList.SetResourceReference([Windows.Controls.Control]::BackgroundProperty, 'Layer')
    $g.WslCatalogList.SetResourceReference([Windows.Controls.Control]::ForegroundProperty, 'Fg')
    [Windows.Automation.AutomationProperties]::SetName($g.WslCatalogList, (T 'wsl.tabCatalog'))
    $g.WslCatalogDetails = New-WNGuiText '' -Dim -Wrap -Margin '0,0,0,8'
    $g.WslCatalogDetails.Visibility = 'Collapsed'
    $install = New-WNGuiButton (T 'wsl.actionInstallDistro') -Accent -OnClick {
        $id = $script:WNGui.WslCatalogList.SelectedItem.Id
        if ($id) { Start-WNGuiWslOperation InstallDistro $id }
    }
    $g.WslCatalogInstall = $install
    $install.Visibility = 'Collapsed'
    $g.WslCatalogList.Add_SelectionChanged({
        $script:WNGui.WslCatalogInstall.Visibility = if ($this.SelectedItem) { 'Visible' } else { 'Collapsed' }
    })
    $catalogActions = New-WNGuiPanel -Wrap -Children @(
        $install, (New-WNGuiButton (T 'wsl.refresh') -Icon 'E72C' -OnClick { Invoke-WNGuiWslRefresh Catalog })
    )
    $g.WslViews.Catalog = New-WNGuiGlass (New-WNGuiPanel -Orientation Vertical -Children @(
        $g.WslSearch, $g.WslMessages.Catalog, $g.WslCatalogDetails, $g.WslCatalogList, $catalogActions, $g.WslProgressHosts.Catalog
    ))
    $g.WslProgressTitle = New-WNGuiText '' -Bold -Wrap -Margin '0,0,0,6'
    $g.WslProgressBar = New-Object Windows.Controls.ProgressBar -Property @{ IsIndeterminate = $true; Height = 5; Margin = '0,0,0,8' }
    $g.WslOutput = New-Object Windows.Controls.TextBox -Property @{
        IsReadOnly = $true; Height = 156; TextWrapping = 'Wrap'; VerticalScrollBarVisibility = 'Auto'; Padding = '8'
    }
    $g.WslOutput.SetResourceReference([Windows.Controls.Control]::BackgroundProperty, 'Code')
    $g.WslOutput.SetResourceReference([Windows.Controls.Control]::ForegroundProperty, 'Fg')
    $g.WslProgress = New-WNGuiGlass (New-WNGuiPanel -Orientation Vertical -Children @($g.WslProgressTitle,$g.WslProgressBar,$g.WslOutput))
    $g.WslProgress.Margin = '0,8,0,0'
    $g.WslProgress.Visibility = 'Collapsed'
    $p.Body = New-WNGuiScroll (New-WNGuiPanel -Orientation Vertical -Children @($g.WslTabs, $viewport))
    $p.OnShow = { Show-WNGuiWslTab $(if ($script:WNGui.WslTab) { $script:WNGui.WslTab } else { 'Status' }) }
}
