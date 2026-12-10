<p align="center"><b>English</b> · <a href="README.es.md">Español</a></p>

<p align="center">
  <img src="docs/readme-hero-18a-en.png" width="1280" alt="WinNow 1.8A Trusted Updates in Glassware Linux"/>
</p>

<p align="center"><b>Debloat, harden and maintain Windows 10/11 from the terminal or from the graphical interface.</b></p>
<p align="center"><sub>Proudly made in Panama PTY507</sub></p>

<p align="center">
  <img src="https://img.shields.io/badge/version-1.8A%20Trusted%20Updates-10B981?style=flat-square"/>
  <img src="https://img.shields.io/badge/platform-Windows%2010%2F11-0078D4?style=flat-square"/>
  <img src="https://img.shields.io/badge/PowerShell-5.1%20%7C%207-22D3EE?style=flat-square"/>
  <img src="https://img.shields.io/badge/language-English%20%7C%20Espa%C3%B1ol-6EE7B7?style=flat-square"/>
  <img src="https://img.shields.io/badge/license-GPL--3.0-FBBF24?style=flat-square"/>
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> &nbsp;&middot;&nbsp;
  <a href="#graphical-interface">Graphical interface</a> &nbsp;&middot;&nbsp;
  <a href="#screenshots">Screenshots</a> &nbsp;&middot;&nbsp;
  <a href="#features">Features</a> &nbsp;&middot;&nbsp;
  <a href="CHANGELOG.md">Changelog</a>
</p>

<p align="center"><code>irm eperez98.github.io/WinNow | iex</code></p>

---

**WinNow** separates the grain from the chaff: it strips telemetry, ads and bloat from Windows and keeps
what you use. It is a keyboard-driven terminal app built around a declarative tweak catalog. Every tweak
declares the value it applies **and** the value it restores, so WinNow can tell what is already applied,
apply it, and undo it. A backup is saved before every change. The whole interface is available in
**English and Spanish**. Tweaks come in two levels: **Recommended** (gentle changes that are safe for any PC)
and **Advanced** (changes that need care). The **graphical interface** has every module of the terminal, grouped the
same way. See the [CHANGELOG](CHANGELOG.md).

| Edition | Version | Status |
|---|---|---|
| Terminal | **1.8A** | Trusted Updates (Terminal Rethinked) |
| Graphical interface | **1.8A** | Trusted Updates (Glassware) |

> [!NOTE]
> Both editions now have the same modules: tweaks, preferences, services, startup apps, apps, uninstall
> programs, repair, Windows Update, backups and restore, DNS, hosts, system information and logs.
> Both run on the same engine and both are at **1.8A**. The window uses **Glassware**. Either Terminal button switches from the GUI after the current task finishes, and `G` in the terminal opens the window.

## What’s new in 1.8A

- **Session history.** Open **Backups & history → Session history** to review backups for a run and undo that session’s recorded adjustments.
- **Trusted updates.** WinNow verifies the signature and application fingerprint. A changed build can appear as an update even when its displayed version stays the same.
- **Update Apps.** Find it in **Applications**, beside **Uninstall programs**. Compare installed and available versions, then install the selection or use **Update all**.
- **Glassware Linux.** The green theme adds Linux-inspired navigation and Tux. The PowerShell edition’s shortcut prompt follows the active theme.
- **What's New.** The illustrated tour covers WSL, session history, signed updates, app updates, and the shortcut dialog.

![Update Apps in WinNow 1.8A](screenshots/en/winnow-18a-updates.png)

| Official WSL catalog | PowerShell shortcut dialog |
| --- | --- |
| ![Grouped WSL catalog in Glassware Linux](screenshots/en/winnow-18a-catalog.png) | ![Glassware Light shortcut dialog](screenshots/en/winnow-18a-exit.png) |

The screenshots use example data.

**Glassware navigation.** Home shows system status and recent results. Related tools appear in section tabs. Adjustments uses one preset menu and opens review from the selection summary.

## Windows Subsystem for Linux

![WSL status in WinNow](screenshots/en/winnow-18a-wsl.png)

[Distribution cards](screenshots/wsl-distros.png) | [Official catalog search](screenshots/en/winnow-18a-catalog.png)

Open **WSL** from the sidebar. **WSL status** checks the installed platform and reports its version and details in the page. Update WSL or shut down all running distributions from this tab.

The selected pill slides between WSL tabs, and each panel enters horizontally. The same selection motion carries through the Glassware sidebar and section tabs. Switches compress briefly as they change state. WinNow follows Windows motion settings.

**Distros** shows each registered distribution with its logo, WSL mode and running state. Open a Linux terminal or start or stop the instance from its card. The **More options** menu sets the default distribution or opens a terminal to update Linux packages. Starting or stopping a distribution, shutting down WSL and updating Linux packages skip Windows restore points.

**Remove WSL or a distro.** Use **WSL status** to install the platform with `wsl --install`, including the default distribution, or to uninstall it. Installation opens a Windows console for prompts. The same card shows progress, confirmation and whether Windows needs a restart. In **Distros**, open **More options → Delete distribution** to permanently delete that distro’s files, settings, and software. Uninstalling the platform leaves distro removal as a separate action.

**Distribution catalog** reads Microsoft’s live list through WSL. The list is grouped by family. Each row shows the distribution logo, a short description and the release when Microsoft includes one. Search by distribution, family or version, then select a result. Installation progress stays in the WSL page. After a successful installation WinNow opens the selected distribution for first-run setup. [Microsoft WSL commands](https://learn.microsoft.com/windows/wsl/basic-commands)

## Quick start

**Windows installer (x64).** Download [WinNow-1.8.0.1-x64-setup.exe](https://github.com/eperez98/WinNow/releases/download/v1.8.0.1/WinNow-1.8.0.1-x64-setup.exe). Setup creates desktop and Start menu shortcuts. The installed edition checks for signed installer updates.

**PowerShell edition.**

Open **PowerShell** (or Windows Terminal) and run this one line:

```powershell
irm eperez98.github.io/WinNow | iex
```

The launcher downloads and verifies the latest release ZIP and signature, then extracts the package to
a unique folder under %TEMP% and starts WinNow. It requests administrator rights when needed.

For this specific build, run the local commands below from its extracted folder. On first run, the
launcher offers the language, appearance and interface. Returning users normally open their saved
interface directly unless the launcher offers an update.

To explore without changing anything, turn on **simulation mode** (`M` in the terminal, or the checkbox in the
window). When you close WinNow it asks: **Yes**, create a desktop shortcut to open it again later (WinNow is
copied to `%LOCALAPPDATA%\Programs\Winnow` and the files are kept), or **No**, delete WinNow's files from this PC
like an uninstall (the download, that copy and the shortcut). Logs and backups are always kept.

**Offline / manual:** download `Winnow.zip` from [Releases](https://github.com/eperez98/Winnow/releases/latest),
extract it and right-click `Launch.bat` -> *Run as administrator*. It is the only launcher: it starts WinNow.
Or from a terminal in that folder:

```powershell
.\Winnow.ps1            # opens the launcher and starts WinNow
.\Winnow.ps1 -DryRun    # simulation: nothing is changed
.\Winnow.ps1 -Lang es   # skip the language screen and start in Spanish
.\Winnow.ps1 -GUI      # graphical interface, without asking for the mode
.\Winnow.ps1 -Terminal # terminal menus, without the launcher window
```

### Desktop shortcut and updates

- **Desktop shortcut:** when you close WinNow and there is no shortcut yet (always, for a copy started with the
  one-line command), it asks: **Yes** creates a desktop shortcut with its logo that opens WinNow directly with no
  download (a downloaded copy is first copied to `%LOCALAPPDATA%\Programs\Winnow`) and keeps the files; **No**
  deletes WinNow's own files from this PC like an uninstall: the download in `%TEMP%`, the copy in
  `%LOCALAPPDATA%\Programs\Winnow` and the shortcut, once every WinNow window has closed. A folder you extracted
  yourself is never deleted. Logs and backups are kept. Create the shortcut any time with `K` in the main menu or
  the link button in the window.
- **Restore point:** before the first change of a session WinNow asks whether to create a System Restore point
  (it can take a few minutes). In the window the confirmation reads **Yes** (with restore point), **No** (without
  it) or **Cancel**. The JSON backup is taken either way; `-NoRestorePoint` never creates one.
- **Updates:** the launcher and in-app updater verify the release signature before extraction. WinNow asks GitHub for the latest release (a few seconds at most, silent when offline). When
  there is a newer one, WinNow shows which version it is and its changelog, and lets you choose: **update now**
  (download, replace this copy, restart), **keep using the current version** (asks again next time), or **skip
  this version**. A failed update leaves the current copy as it was. Check by hand with `U` in the main menu or the
  **Check for this tool updates** button in the window, which opens an update panel: a spinner while it checks,
  **Update available** with what changed (Update / Not now / Skip this version), a download animation, and then
  **Restart required** with **Restart now** (WinNow closes, updates its files and opens again) or **Later** (you keep
  using the current version). `-NoUpdateCheck` turns the startup check off.

## Graphical interface

Glassware opens in Home. Adjustments has a docked sidebar, searchable risk table and a selection panel. Narrow windows put a collapsible selection summary below the table. The review previews skipped and pending work, and the log reports results per adjustment. Available themes are Light, Dark and Christmas.

A window in the WinUI 3 style of Windows 11: on Windows 11 22H2 or later the background is the blurred acrylic
backdrop of Windows (a solid colour on older builds), and each page sits on a layer with a rounded corner. A
navigation rail like the Microsoft Store's (icon over label) has Home, one item per group of tools (Optimize, Apps,
Maintain, Network, System) and, at the foot, What's new and About; each group opens a page of its tools as cards with
colour icons. The home page follows WinUI 3 Gallery: a hero with the version and the name, start cards (recommended
tweaks, what's new, updates, GitHub) and every tool as a card. The theme button opens **Light**, **Dark** and
**Navidad** (Christmas: its own icon, ornaments on the home hero and an aero background in pine green and red; it is
the starting theme in December, otherwise the Windows setting is), and **EN | ES** switches the language. A search
bar sits on top. Choose it at start, or open it with `G` in the terminal main menu or `-GUI`.

The search bar works on every page: it filters the current list (tweaks, services, apps, programs, backups...).
On the App Manager, pressing Enter in it searches all of winget.

Every terminal module is in the window, grouped like the terminal main menu:

| Group | Pages |
|---|---|
| **Optimize** | Tweaks (Recommended / Advanced / All tabs, presets, select applied, apply / undo), Preferences (ON / OFF switches), Services, Startup apps |
| **Apps** | App Manager (catalog filter, search all of winget, install, uninstall, upgrade all, installed tags), Uninstall programs (desktop and Store) |
| **Maintain** | Repair & maintenance, Windows Update (status, recommended, defaults, pause, resume), Backups & restore |
| **Network** | DNS (current servers and every provider), Hosts file (telemetry / Adobe blocks, active entries) |
| **System** | System information, Logs |

It uses the same engine as the terminal, so every change still gets a restore point, a backup, real undo and
simulation mode. Long tasks run in the background and stream their output into the log at the bottom.

## Screenshots

![Glassware workspace](screenshots/adjustments-lettered.png)

![Trusted screen](gui/news/en/trusted.png)


## Tweak levels

| Level | What it means | Examples |
|---|---|---|
| **Recommended** (18) | Gentle changes, safe for any PC. Nothing is removed, services and network are untouched, everything can be undone | Telemetry off, activity history, Start menu ads, Store search results, End Task on the taskbar, Edge and Brave debloat, temp files and disk cleanup |
| **Advanced** (33) | Changes that need care: they remove apps, change services, network, power plans or the interface. Read each description first | Trim services, remove bloatware / Xbox / OneDrive / Edge, Copilot and Windows AI off, hosts blocks, IPv6 / Teredo, power plans, classic context menu |

In the terminal, **Tweaks** opens with **Recommended** (`R`) and **Advanced - CAUTION** (`A`) first, then the six
categories and the tools (presets, all tweaks, undo applied). In the GUI they are the first tabs of the Tweaks page.
The **Standard** preset is exactly the recommended set; **Heavy** adds a selection of advanced tweaks.

The main menu is grouped like the GUI sidebar: **Optimize** (1-4), **Apps** (5-6), **Maintain** (7-9),
**Network** (`D` DNS, `H` hosts), **System** (`Y` information, `L` logs) and **WinNow** (`G` graphical interface,
`U` check for updates, `K` desktop shortcut, `I` language, `M` simulation mode).

The full logo banner appears on the main menu when the terminal is at least 40 rows tall; smaller windows
show the compact `\/\/. winnow` mark in the header.

### Keys

| Key | Action |
|---|---|
| `Up` / `Down`, `PgUp` / `PgDn` | Move |
| `Enter` | Select / apply |
| `Space` | Tick an item in a list |
| `A` | Tick all / none (visible items) |
| `/` | Search inside a list |
| `U` | Undo the ticked tweaks |
| `1`-`9`, letters | Menu shortcuts |
| `Esc` | Back |

## Features

| Menu | What it does |
|---|---|
| **Tweaks** | 51 tweaks in two levels (18 **Recommended**, 33 **Advanced**) and 6 categories, live status (`APPLIED`, `PARTIAL`, `-`), apply + real undo, presets **Minimal / Standard / Heavy**, "Undo applied tweaks" scan |
| **Preferences** | 18 ON/OFF switches: dark mode, file extensions, hidden files, taskbar, Bing search, mouse acceleration, GPU scheduling, NumLock... |
| **App Manager** | 376-app catalog, install / uninstall via winget (Chocolatey fallback), installed detection, upgrade all, and **search all of winget by name** (`W`) |
| **Uninstall programs** | Every installed desktop program (same list as Settings > Apps) and Microsoft Store app. MSI and programs with a quiet uninstaller are removed silently; the rest open their own uninstaller |
| **Services** | 18 common services: current vs recommended vs Windows default |
| **Startup Manager** | Enable / disable startup apps using Task Manager's own flags (nothing is deleted) |
| **Repair** | SFC, DISM, chkdsk, temp + disk cleanup, DNS flush, network reset, Windows Update reset, Store reset |
| **Windows Update** | Recommended (defer features 120 days / security 7 days, no drivers), defaults, pause 1-35 days, resume |
| **DNS** | Cloudflare (standard, security, family), Google, Quad9, OpenDNS, AdGuard (standard, family) or back to DHCP |
| **Hosts** | Tagged telemetry / Adobe blocks that can be removed exactly, automatic backups |
| **Backups & restore** | Restore the backups taken before each change, delete old backups; create, list, roll back to or delete restore points (oldest or all) |
| **System info / Logs** | Hardware summary, disk usage, log viewer with errors-only filter |
| **Language** | English / Español, chosen at startup (the last choice is highlighted) and switchable from the main menu |
| **Profiles & schedules** | Save this PC as a profile (applied tweaks and installed catalog apps), export it, import it on another PC and apply it; scheduled maintenance (temp cleanup and app upgrades) every week or every 4 weeks |
| **Updates** | Checks GitHub at every start; shows the new version and its changelog; update now, keep the current version, or skip that version |
| **Desktop shortcut** | Asked on exit: Yes creates the shortcut and keeps the files, No removes WinNow's own files like an uninstall |
| **Graphical interface** | Translucent light / dark window with every module above, EN / ES switch, page search bar, update status, step-by-step progress bar, list of available winget upgrades (chosen at start, `G` in the main menu, or `-GUI`) |

### Safety

- **Simulation mode** (`-DryRun`, or `M` in the main menu) prints every registry, service, app and command step without running it.
- A **System Restore Point** is created automatically before the first change of each session.
- A **WinNow backup** (JSON with the exact current registry values, service startup types, DNS servers and installed-app list) is saved **before every change**: tweaks, apps, services, startup, DNS, updates, repairs. Restore any of them from **Backups & restore**.
- Undo only touches tweaks that are currently applied, and services are only restored if they are still where WinNow put them.
- High-risk items are flagged in lists and in the confirmation screen.
- Logs: `%ProgramData%\Winnow\logs`, backups: `%ProgramData%\Winnow\backup`.

## Scripted use

```powershell
.\Winnow.ps1 -List                                   # tweak keys and presets
.\Winnow.ps1 -Status                                 # detected state of every tweak
.\Winnow.ps1 -Preset Standard -Yes                   # unattended preset
.\Winnow.ps1 -Apply Telemetry,ClassicContextMenu -DryRun
.\Winnow.ps1 -Undo ClassicContextMenu
.\Winnow.ps1 -Install firefox,7zip,vscode -Yes
.\Winnow.ps1 -Status -Lang es                         # tweak names in Spanish
.\Winnow.ps1 -NoUpdateCheck                           # start without asking GitHub for updates
```

Exit code is `1` if any step failed.

## Project structure

```
Winnow.ps1               Entry point: parameters, elevation, main menu
Launch.bat               Double-click launcher (self-elevates, asks: terminal or graphical interface)
run.ps1                  One-line launcher used by irm | iex (downloads the latest release)
CHANGELOG.md             Version history
docs/                    Release notes
LOGO/                    Images: logo and mark in dark and *_light variants (LOGO/Winnow.ico is the shortcut icon)
core/
  Common.ps1             Context, logging, helpers
  Engine.ps1             Registry / service / appx engine, tweak state, apply/undo batches, backups
  Tui.ps1                Logo banner, arrow-key menus, check lists with search, confirmations
  I18n.ps1               English / Spanish strings, language selector
  Update.ps1             Update check (GitHub releases + changelog), updater, desktop shortcut
modules/
  Tweaks.ps1             Tweaks, presets, preference switches
  TweakActions.ps1       Script parts of tweaks (Invoke / Undo / Check functions)
  Uninstall.ps1          Uninstall programs (desktop + Store apps)
  Apps.ps1 Services.ps1 Startup.ps1 Repair.ps1 Updates.ps1 Network.ps1 System.ps1
gui/
  Gui.ps1                Graphical interface (WPF): every page, background worker, search, light / dark theme
  MainWindow.xaml        Window shell (sidebar, search bar, page hosts) and styles
tests/                   Self-checks for the parsers (run with powershell -File)
config/
  tweaks.json            Declarative tweak catalog
  presets.json apps.json services.json dns.json
  i18n.json              Interface text in English and Spanish
  catalog.es.json        Spanish names and descriptions for tweaks, services and presets
```

### Adding a tweak

Add an entry to `config/tweaks.json`. Registry and service tweaks need no code:

```json
{
  "Key": "MyTweak", "Name": "My tweak", "Category": "Privacy", "Type": "Tweak", "Risk": "Low", "Level": "Recommended",
  "Description": "What it does.",
  "Registry": [ { "Path": "HKCU:\\Software\\...", "Name": "Value", "Type": "DWord", "Value": "0", "Original": "<unset>" } ],
  "Services": [ { "Name": "SomeSvc", "Startup": "Disabled", "Original": "Manual" } ]
}
```

`"<unset>"` means the value does not exist (undo deletes it). `Level` is `Recommended` (gentle, safe for any PC) or
`Advanced` (needs care); toggles have no level. `Type` is `Tweak` (undoable), `Toggle` (shown as
ON/OFF) or `Action` (one-shot). Optional: `Appx`, `Invoke`, `Undo`, `Check` (function names in
`TweakActions.ps1`), `Restart` (`Explorer` / `Reboot`), `Group` (mutually exclusive tweaks), `MinBuild`, and
`IfMissing` on a registry entry (state to assume when the value does not exist).


## Requirements

- Windows 10 (19041+) or Windows 11
- Windows PowerShell 5.1 (built in) or PowerShell 7
- Administrator rights for real changes (not for `-DryRun`, `-List`, `-Status`)
- The graphical interface uses WPF, included in Windows (.NET Framework 4.x)
- winget for the App Manager (Chocolatey is offered as fallback)
- Internet access to github.com for the update check (optional: WinNow works offline)

## More from the author

**[Monto](https://github.com/eperez98/monto)** — personal and family finances for Panama: income, semi-monthly paydays, expenses, budgets,
savings and debts, in balboas and dollars, for you or your whole household. A Windows desktop app (Tauri + React)
that works offline, in English and Spanish. No cloud, no account: your data stays on your computer.

## License

GPL-3.0 © ErickP (Eperez98) — [github.com/eperez98](https://github.com/eperez98)

---

<p align="center"><sub>WinNow by ErickP (Eperez98) &middot; Proudly made in Panama PTY507</sub></p>
