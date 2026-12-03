$ErrorActionPreference='Stop'
$src=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
. "$src/core/Update.ps1"
function T { param($Key) return $Key }
function Write-WNLog {}
function Assert-WN($test,$msg) { if(-not $test) { throw $msg } }
$WN=@{Root=$src;Version='1.7.6B';GuiVersion='1.7.6B';BuildVersion='1.7.6.3';Installer=$false}
$local=Get-WNBuildFingerprint $src
Assert-WN ($local -match '^[A-F0-9]{64}$') 'Local fingerprint missing'
$rsa=[Security.Cryptography.RSACryptoServiceProvider]::new(2048)
$rsa.PersistKeyInCsp=$false
$script:WNReleaseKey=$rsa.ToXmlString($false)
$tag='v1.7.6.3'
$prefix="https://github.com/eperez98/WinNow/releases/download/$tag"
$files='WinNow.build.json','WinNow.build.json.sig','WinNow-1.7.6.3-x64-setup.exe','WinNow-1.7.6.3-x64-setup.exe.sig','Winnow.zip','Winnow.zip.sig'
$r=[pscustomobject]@{tag_name=$tag;body='notes';assets=@($files|ForEach-Object {[pscustomobject]@{name=$_;browser_download_url="$prefix/$_";state='uploaded';size=512}})}
$script:served=$r
function Invoke-RestMethod {
    param($Uri,$Headers,$TimeoutSec,[switch]$UseBasicParsing)
    if ($Uri -match 'raw.githubusercontent.com'){return '## [1.7.6B]'}
    return $script:served
}
function Invoke-WebRequest {
    param($Uri,$Headers,$TimeoutSec,[switch]$UseBasicParsing)
    if ($Uri.EndsWith('.sig')){return @{Content=[Text.Encoding]::ASCII.GetBytes($script:sig)}}
    return @{Content=[Text.Encoding]::UTF8.GetBytes($script:json)}
}
function Set-MockBuild($fingerprint){
    $script:json=([ordered]@{Tag=$tag;ContentHash=$fingerprint;ZipHash='A'*64;SetupHash='B'*64} | ConvertTo-Json -Compress)
    $script:sig=[Convert]::ToBase64String($rsa.SignData([Text.Encoding]::UTF8.GetBytes($script:json),'SHA256'))
}
try {
 foreach($channel in $false,$true) {
    $WN.Installer=$channel
    Set-MockBuild $local
    $u=Get-WNUpdateInfo
    Assert-WN ($u -and -not $u.Newer) "Unchanged build offered ($channel)."
    Set-MockBuild ('C'*64)
    $u=Get-WNUpdateInfo
    Assert-WN ($u.Newer -and $u.Version -eq '1.7.6B' -and $u.Identity.EndsWith('C'*64)) "Same-tag build was not offered ($channel)."
    Assert-WN ($u.Sha256 -eq $(if($channel){'B'*64}else{'A'*64})) 'Wrong channel digest'
    $previous=$u.Identity
    Set-MockBuild ('D'*64)
    Assert-WN ((Get-WNUpdateInfo).Identity -ne $previous) 'Build skip would hide the next revision.'
    $script:json=$script:json.Replace(('D'*64),('E'*64))
    Assert-WN ($null -eq (Get-WNUpdateInfo)) 'Tampered manifest was accepted.'
 }
 Set-MockBuild $local
 $WN.BuildVersion='1.7.6.2'
 Assert-WN ((Get-WNUpdateInfo).Newer) 'Existing release cannot upgrade to technical revision.'
 $WN.BuildVersion='1.7.6.4'
 Assert-WN (-not (Get-WNUpdateInfo).Newer) 'Older technical version was offered.'
 'Updater checks passed for both channels.'
} finally { $rsa.Dispose() }
