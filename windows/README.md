# WinNow 1.7.6B for Windows x64

## Build

Use Rust with the x86_64-pc-windows-msvc target, the Windows SDK resource compiler, and NSIS. Run tools/Build-WNRelease.ps1 against the updated 1.7.6B source tree to generate the signed input archive. Run Build-Windows.ps1 with the paths to that Winnow.zip, makensis.exe, and the output directory. Keep Winnow.zip.sig beside the source archive. The build verifies the ZIP signature and signs the finished setup EXE using the WinNow release key. Keep the generated EXE and its .sig file together when publishing a release. With both signed packages in the same output directory, run `tools/Build-WNManifest.ps1` with the source, asset directory and technical release tag. Upload `WinNow.build.json` and its `.sig` beside the packages to enable same-tag app update checks.

## Run

The installer puts WinNow in Program Files, creates Start menu and desktop shortcuts and registers the uninstaller in Windows Settings. Open WinNow from the Start menu after installing it. Use -GUI -DryRun to open in simulation mode or -Terminal to open the terminal interface. The bundled PowerShell and WPF code is the original release. The Windows binaries have no Authenticode signature.


## Updates

The installed edition checks published GitHub releases for a matching x64 setup executable and its detached signature. It verifies the installer, closes WinNow, and runs setup in the existing install directory. The PowerShell edition keeps using its signed ZIP releases.
