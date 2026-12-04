$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\modules\WSL.ps1')
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
$WN = @{ DryRun = $false; OSBuild = 26100 }
function T { param([string]$Key) $Key }
function Test-WNCanChange { $true }
function Get-WNWslExecutable { 'C:\Windows\System32\wsl.exe' }
function Get-WNWslStatus { [pscustomobject]@{ State = $script:testState } }
function Assert-WN($Test, $Message) { if (-not $Test) { throw $Message } }
function Start-Process {
    param([string]$FilePath, [string[]]$ArgumentList, [string]$WindowStyle, [switch]$PassThru)
    Assert-WN ($FilePath -eq (Get-WNWslExecutable)) 'Install did not target the native WSL executable.'
    Assert-WN ($ArgumentList.Count -eq 1 -and $ArgumentList[0] -ceq '--install') 'Install did not use exactly --install.'
    Assert-WN ($WindowStyle -eq 'Normal' -and $PassThru) 'Install did not launch a visible process.'
    $script:starts++
    $p = [pscustomobject]@{ ExitCode = $script:testCode; Handle = 1; Waited = $false; Disposed = $false }
    $p | Add-Member -MemberType ScriptMethod -Name WaitForExit -Value { $this.Waited = $true }
    $p | Add-Member -MemberType ScriptMethod -Name Dispose -Value { $this.Disposed = $true }
    $script:lastProcess = $p
    return $p
}
function Read-WNWslCommand { throw 'Install unexpectedly used the redirected WSL command reader.' }
function Confirm-WNGui { $true }
function Start-WNGuiJob {
    param($Label, $Arguments, $NoRp, $OnOutput, $OnDone, $Script)
    Assert-WN $NoRp 'Install must skip restore point creation.'
    $result = & ([scriptblock]::Create($Script)) @Arguments
    & $OnDone @($result)
}
$script:WNGui = @{
    WslProgressHosts = @{ Status = [Windows.Controls.ContentControl]::new() }
    WslProgress = [Windows.Controls.Border]::new()
    WslProgressBar = [Windows.Controls.ProgressBar]::new()
    WslProgressTitle = [Windows.Controls.TextBlock]::new()
    WslOutput = [Windows.Controls.TextBox]::new()
}
$script:testCode = 3010
Start-WNGuiWslOperation InstallWsl
Assert-WN ($script:starts -eq 1 -and $script:lastProcess.Waited -and $script:lastProcess.Disposed) 'GUI did not wait for the console process to exit.'
Assert-WN ($WNGui.WslProgressTitle.Text -match 'wsl.restart') 'GUI did not show the restart result.'
$script:testCode = 0
$script:testState = 'Missing'
Start-WNGuiWslOperation InstallWsl
Assert-WN ($WNGui.WslProgressTitle.Text -match 'wsl.installUnconfirmed') 'GUI reported WSL was ready without verification.'
$WN.DryRun = $true
Start-WNGuiWslOperation InstallWsl
Assert-WN ($script:starts -eq 2) 'Simulation launched the installer.'
$WN.DryRun = $false
$script:testState = 'Installed'
Invoke-WNWslAction -Action InstallWsl
Assert-WN ($script:starts -eq 3) 'Terminal did not use the same interactive WSL install path.'
'Interactive WSL install checks passed.'
