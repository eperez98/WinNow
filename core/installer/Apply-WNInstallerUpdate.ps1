[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$StagePath,
    [Parameter(Mandatory)][int]$OwnerId,
    [int]$LauncherId,
    [ValidateSet('GUI', 'Terminal')][string]$Mode = 'GUI',
    [ValidateSet('en', 'es')][string]$Language = 'en'
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\Update.ps1')
$dataDir = Join-Path ([Environment]::GetFolderPath('CommonApplicationData')) 'Winnow'
if (-not (Test-WNInstallerStagePath $StagePath $dataDir)) { exit 1 }

$mutex = [Threading.Mutex]::new($false, 'Global\WinNow-Installer-Update')
$ownsMutex = $false
try {
    try { $ownsMutex = $mutex.WaitOne(0) }
    catch [Threading.AbandonedMutexException] { $ownsMutex = $true }
    if (-not $ownsMutex) { return }
    $installRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\..'))
    $launcher = Join-Path $installRoot 'WinNow.exe'
    $ownership = Get-Process -Id $OwnerId -ErrorAction SilentlyContinue
    if ($ownership -and -not $ownership.WaitForExit(45000)) { throw 'WinNow is still running.' }
    if ($LauncherId -gt 0) {
        $native = Get-Process -Id $LauncherId -ErrorAction SilentlyContinue
        if ($native -and $native.Path -eq $launcher -and -not $native.WaitForExit(15000)) {
            throw 'The WinNow launcher is still running.'
        }
    }

    $setup = Join-Path $StagePath 'setup.exe'
    $file = [IO.File]::Open($setup, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read)
    try {
        if (-not (Test-WNReleaseSignature $setup "$setup.sig" $script:WNReleaseKey)) { throw 'Invalid WinNow installer signature.' }
        # NSIS requires /D to be last and unquoted, including when the destination contains spaces.
        $result = Start-Process -FilePath $setup -ArgumentList ("/S /D=$installRoot") -WindowStyle Hidden -Wait -PassThru
        if ($result.ExitCode -ne 0) { throw "The WinNow installer returned $($result.ExitCode)." }
    } finally { $file.Dispose() }
    Start-Process -FilePath $launcher -ArgumentList @("-$Mode", '-Lang', $Language, '-NoUpdateCheck')
} catch {
    $message = if ($Language -eq 'es') { 'No se pudo instalar la actualización de WinNow.' } else { 'The WinNow update could not be installed.' }
    Add-Type -AssemblyName System.Windows.Forms
    [void][Windows.Forms.MessageBox]::Show("$message$([Environment]::NewLine)$($_.Exception.Message)", 'WinNow')
    exit 1
} finally {
    Remove-WNInstallerStage $StagePath $dataDir
    if ($ownsMutex) { $mutex.ReleaseMutex() }
    $mutex.Dispose()
}
