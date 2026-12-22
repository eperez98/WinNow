# Changelog

All notable changes to WinNow are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Planned
- **1.8D GUI Terminal Update** (on the way): A task window with the live output and a progress bar for updates,
  upgrades and removals; it closes by itself when done.
- **2.0 Store Edition** (idea): An MSIX package published in the Microsoft Store: a native launcher, updates through
  the Store, and the same tools.
- More changes may be added and others removed.

## [1.8C] - Starting Point

The terminal and the graphical interface are both **1.8C Starting Point**. The window is marked **GUI Rethinked**.

### Added

- Add the New Year Glassware theme with violet surfaces and gold accents. Show the Christmas and New Year greeting at startup and in About in English and Spanish.
- Carry forward the 1.8B Glassware changes, 1.8A Update Apps, Glassware Linux, signed build detection and Rust/NSIS installer channel.

- Install and uninstall the WSL platform from its status card with inline progress and restart feedback. Delete individual distributions from their action menu after confirming permanent data loss.
- **More from the author** on the About page (window and terminal): [Monto](https://github.com/eperez98/monto), personal and family finances for Panama, with an Open Monto button.
- **Starting point tour**: the first time each version starts, a short tour shows what WinNow offers (Optimize,
  Apps, Office Helper, backups and session history, profiles, simulation mode) and ends with what is new in the
  running version, read from this CHANGELOG. In the window it is a card over each page; in the terminal, one
  screen per step. It changes nothing. Open it again from About > Starting point tour, or `T` in the terminal.
- **Office Helper** (Apps > Office Helper, `O` in the terminal): shows which Outlook and Office are on this PC and
  removes the new Outlook app, classic Outlook (on its own when it was installed alone; when it came inside
  Microsoft 365 or Office it leaves together with Office), or every Microsoft 365 / Office suite and the
  Microsoft 365 app. Removal uses the same uninstallers as Settings > Apps, after the usual restore point and
  backup; documents and .pst files are kept.
- **Free alternatives** in Office Helper, installed with winget: Mozilla Thunderbird in place of Outlook, and
  LibreOffice or Apache OpenOffice in place of Office. Before installing, WinNow says who makes each program, its
  license, and that WinNow is not affiliated with them.

### Changed
- Starting or stopping WSL or a distribution and updating Linux packages skip Windows restore points.
- Add Tux to the WSL sidebar, distribution logos, a family-grouped catalog with release information, and horizontal tab transitions.
- Give WSL its own workspace with inline platform status, distribution controls and a searchable official catalog. Installations show their progress in the page and open Linux for first-run setup on success.
- Add WSL installation, distribution catalog, terminal, interactive package updates and platform controls.
- The Glassware sidebar groups tools by task. Section tabs, a preset menu and a shared review area keep Adjustments focused.
- The Glassware selection indicator glides between sidebar entries and tabs. Content slides horizontally, and switches compress and settle as they change state. Windows reduced-motion settings apply to all three effects.
- Adopt the Glassware workspace, three themes, adaptive selection and adjustment review from the 1.7.x builds.
- Include the verified release builder and the shared online and local launch path.
- **App search reaches all of winget**: on the App Manager page, typing searches every winget package by itself
  after a short pause (Enter and the button still work), keeps the catalog apps that match and adds every winget
  result, even those that match by tag; the text stays in the box. In the terminal, "Search all of winget" is the
  first option of the App Manager. Apps outside the catalog, such as Steam, now show up.
  The search runs on its own instead of queuing behind the window's tasks, says "Searching all of winget..." at
  once, reports a winget that does not answer within 60 seconds, and asks for a name when the box is empty.
- **Office Helper clears caches**: removing the new Outlook, classic Outlook or Office also deletes the caches they
  leave in your profile (new Outlook data, address books, attachment cache, Office and Teams caches). Mail files
  (.pst, .ost) and documents are never deleted, and Office's upload cache stays because it can hold documents not
  sent yet. Removing Office now covers Office 2019, 2021, 2024 and Microsoft 365 with Outlook, OneNote, Visio and
  Project, plus the Microsoft 365 tools: Teams (classic and new), the Teams meeting add-in, the Microsoft 365 app
  and OneNote for Windows 10.
- **Terminal Rethinked**: the terminal edition has a new logo (the WinNow tile drawn with box characters next to the
  name in block letters), a cleaner header, section headings drawn as rules, an accent bar on the selected option,
  and a progress bar with the percentage for every step of a batch. The main menu is reorganized like the window:
  Windows Update first in Maintain, Profiles & schedules moved there, and Support development (PayPal) under
  WinNow.
- **Theme picker**: the theme button unfolds a panel inside the window that grows out of the button, and the
  themes slide in one after the other, each with a swatch of its colours. A click outside it, Esc or a choice folds
  it back.
- **Minimal icons**: tool icons are line glyphs on a quiet tile, white or black, in the theme's colour (gold for
  Navidad, terminal green for Linux World).
- The search box selects its text on a click, so typing replaces it. The name in the top bar is smaller and opens
  About.
- **Support development**: About and the rail open WinNow's PayPal donation page.
- The window and the launcher say **GUI RETHINKED** instead of GUI PREVIEW.
### Fixed

- Start `wsl --install` in an interactive Windows console so the Windows bootstrap can run and accept input. The status panel tracks the result and restart requirements.
- Show uninstall progress and verification even when the uninstall command is silent.
- What’s New shows the current build’s highlights on the first opening, including builds that previously marked the release as seen.
- The one-line launcher verifies Winnow.zip with the release key before extracting or starting it.
- Both Terminal buttons use the same guarded handoff and keep the window open if Terminal cannot start.
- Use a unique staging directory for each update and copy verified files using literal paths.


## [1.8B] - No release date yet - Polish

The terminal and the graphical interface are both **1.8B Polish**. The window is marked **GUI Rethinked**.

### Changed
- **Closing dialog**: when the window asks about the desktop shortcut on exit, it now opens its own dialog in the
  window's look (light or dark) instead of a plain Yes/No message box: the WinNow logo, "Before you go" with where
  the files are, one card per choice with what it does, and "Decide later" at the bottom. The result (shortcut
  created, files removed when WinNow closes) shows in the same dialog, which then closes by itself. Esc or
  "Decide later" changes nothing. If the dialog cannot open, the old question still asks.

## [1.8A] - No release date yet - Trusted Updates

The terminal and the graphical interface are both **1.8A Trusted Updates**. The window carries the final GUI Rethinked
design, marked **GUI Rethinked** on the road to 2.0: it may still change before 2.0.

### Added
- **Signed releases**: every release from 1.8A on ships `Winnow.zip.sig`, a signature of `Winnow.zip` made with the
  WinNow release key. The updater (window, terminal and launcher) downloads both and checks the signature with the
  public key built into WinNow before anything is unpacked; a release without a valid signature is not installed
  and this copy keeps working as it was. The signature covers every script in the package. Maintainers sign with
  `tools/Sign-WNRelease.ps1 -Zip Winnow.zip`.
- **Session history**: each WinNow run is a session, and every backup it makes is tagged with it. Backups &
  restore > **Session history** (`H` in the terminal backups menu, a third tab in the window) lists every session
  with what it changed, and **Undo session** restores all of its backups, newest first, so every item goes back
  to how it was before that session. Backups made before 1.8A have no session and stay in the backup list.

### Changed
- **Calmer, more transparent design**: the sidebar sits directly on the translucent Windows backdrop, cards are
  fainter and use one small corner radius instead of pill shapes, and the selected item is a neutral highlight with
  the accent bar. The accent colour is kept for the main button of each page. Home drops the big blue banner and the
  grid of identical tool tiles: it shows the name with "Proudly made in Panama PTY507", the recommended next step,
  every tool in a list grouped like the sidebar with what each one does, and this PC.
- **Smaller icons**: sidebar items, home tiles, buttons, cards and the launcher cards use smaller icons, and the
  home tiles are more compact, so more tools fit on one screen.
- **Reorganized menu**: Optimize lists Tweaks, Startup apps, Services and Preferences; Apps lists Install and
  Uninstall; Maintain lists Windows Update, Repair, Backups and Profiles & schedules (moved there from WinNow);
  then Network and System. **About** is pinned at the foot of the sidebar.
- **Smoother animations**: each page fades in and rises a little; the sidebar highlight fades in and out; home
  tiles grow smoothly on hover; the launcher logo grows in with a soft ease instead of a bounce, the dots pulse
  gently, and the boot screen fades into the chooser.
- **GUI Rethinked** tag next to the name in the sidebar, in the window title and on the launcher (it said PREVIEW).

## [1.7.8A] - Release Candidate

### Changed
- Release packages use an explicit app-file list and verify the ZIP with the pinned public key before distribution.
- The local and online launch paths share one Windows PowerShell entry point.

## [1.7.6A] - Adjustment Review

### Added
- Review and simulation share the batch planning rules. Applied adjustments and conflicts are labeled before confirmation.
- The task log reports each adjustment. A restore action is available when the batch saved a registry or service backup.

## [1.7.4] - Glassware Polish

### Changed
- Collapse navigation and move the selection panel below the table on narrow windows.
- Show selected adjustments hidden by filters and allow removing each item from the selection.
- Start the local and download launchers through the same PowerShell entry point so read-only options can run without elevation.

## [1.7.3]

### Changed
- Open the docked Glassware Adjustments page with a searchable risk table, live selection panel, simulation, and a review dialog.
- Updated the WinNow monogram for Glassware in the launcher, GUI, and shortcut.
- The Glassware startup screen reveals the WinNow logo in a layered tile and follows the Windows animation setting.
- Glassware brings a translucent navigation panel and refreshed Light, Dark and Christmas palettes to the GUI.

### Removed
- Removed the Mes patrio, Linux World, and Skeuomorphism themes. Older theme preferences fall back to the current Glassware default.

### Fixed
- Use a unique staging directory for each update and copy verified files using literal paths.
- The download launcher and in-app updater require a valid signature before extracting a release.
- Both Terminal buttons use the same mode switch and wait for active tasks to finish.
- Restored the screenshots and documentation images linked from the English and Spanish READMEs.

## [1.7.2] - 2026-11-21 - Upgrade HotFix

The terminal and the graphical interface are both **1.7.2 Upgrade HotFix**.

### Fixed
- **Upgrade all apps did nothing** when one app could not upgrade unattended: `winget upgrade --all` stops the whole
  batch, for example for an app that asks for an install folder. WinNow now upgrades one app at a time with
  `[i/N]` progress, goes on past a failure and ends with a summary, in the terminal, the window and the scheduled
  maintenance. Apps whose installed version winget cannot tell are left out, as `winget upgrade` lists them.
- The status bar and the log say when the installed apps have been read, instead of staying on "Reading".

## [1.7.1] - 2026-11-19 - Winget HotFix

The terminal and the graphical interface are both **1.7.1 Winget HotFix**.

### Fixed
- **Reading the installed apps took minutes** on some PCs (App Manager, installs, backups): `winget export` now
  reads only the winget source, where the catalog's apps live, instead of also looking every package up in the
  Microsoft Store, and stops after 90 s. The list is saved in `installed-apps.json`, so the App Manager shows the
  installed tags at once and a failed read keeps the last list.
- The compact menu cut the selected item at its edge; each item is now its icon column, with rounded ends.

## [1.7] - 2026-11-19 - Profiles & Schedules

The terminal and the graphical interface are both **1.7 Profiles & Schedules**.

### Added
- **Starts in the window**: after the launcher's animation WinNow opens the graphical interface directly. The
  terminal is one click away (**Terminal mode** in the menu), and the start mode can be changed on the last What's
  new slide; `-Terminal` still starts in the console.
- **Welcome on the first start**: a new user picks the language, Graphical interface or Terminal, and Light or
  Dark, once. Later starts skip the question.
- **What's new slides**: people coming from an older version see a card with slides that move sideways (Next /
  Back, arrow keys), each with a picture of the change. The design slide lets you pick a theme on the spot, and the
  last one sets how WinNow starts and whether the start sound plays. It shows once per version; **What's new** in
  the menu opens it again.
- **Navigation pane**: compact icons by default; the menu button expands it over the page (labels), the arrow next
  to a group lists its tools (progressive disclosure), and it folds back after a choice, a click outside or Esc.
  The page keeps its full width (immersive). A tool's page also marks its group, so the compact pane shows where
  you are.
- **Glassmorphism** is the base of every theme: frosted, translucent cards with a bright edge over soft colour
  blobs, on the Windows 11 acrylic backdrop.
- **Skeuomorphism** theme: paper, depth and glossy buttons, opaque and light.
- **New logo**: a white W on a frosted glass pane over soft colour, with a gold grain for "Now" (a star in
  Navidad and Mes patrio). Window, taskbar, desktop shortcut, launcher and README.
- **New start animation and sound**: a ring draws itself around the logo, the logo comes into focus, the name
  rises and a thin line fills, over a slow glow; a short, soft chime plays (it can be turned off).
- **Profiles**: save this PC as a profile (the tweaks and preferences that are applied, and the catalog apps that
  are installed), export it to a `.json` file and import it on another PC, then apply it in one step: tweaks that
  are not applied yet are applied (with the usual backup and restore point) and missing apps are installed. An
  imported profile keeps only items from WinNow's catalog. `P` in the terminal main menu, WinNow > Profiles &
  schedules in the window.
- **Scheduled maintenance**: a Windows scheduled task, every week or every 4 weeks (Sunday 10:00, or as soon as you
  sign in after that), cleans temporary files and upgrades every app with winget, with a JSON backup of the app
  list first. Turn it on or off from the same page. It runs from a permanent copy (the desktop shortcut's folder
  or one you extracted), not from the download in `%TEMP%`.
- `-Maintain Temp,Upgrade`: the same maintenance without questions, for scripts and the scheduled task.

## [1.6] - 2026-11-16 - GUI Rethinked

The terminal and the graphical interface are both **1.6 GUI Rethinked**.

### Added
- **Launcher window** on every start (`Launch.bat`, the one-line command, the desktop shortcut): a short boot
  animation (the logo grows in, three dots pulse), then **Graphical interface** or **Terminal** as two flat cards,
  with the **EN | ES** switch on top and a **PREVIEW** tag (the launcher is new and may still change). Click, `1` / `2`, the arrow keys and Enter, or `Esc` to exit; any key or
  click skips the animation. The last mode used is focused. It replaces the console language and mode screens,
  which stay as the fallback where the window cannot open (and with `-Terminal`).
- **Update check in the launcher**: while the boot animation runs, the launcher asks GitHub for a newer release in
  the background ("Checking for updates..."). When there is one, a bar shows the new version with **Update now**
  (WinNow downloads it, replaces this copy and opens the launcher again) or **Later** (keep using this version;
  asked again on the next start). The window and the terminal then skip their own check; `-NoUpdateCheck` turns
  it off, and a skipped version is not offered.

### Changed
- **Flat, minimal icons**: the tool tiles on the home page show a line icon in the colour of its group on a light
  tint of it, instead of gradient app-icon squares, and the banner is one flat colour.

## [1.5] - 2026-11-13 - QL Update Mid November

The terminal and the graphical interface are both **1.5 QL Update Mid November**.

### Changed
- **The name is now WinNow** (was Winnow) in the terminal, the window, the docs and the desktop shortcut. File names,
  folders and links keep their old spelling, so existing copies, backups and updates keep working.
- **New logo for light and dark mode**: the mark and the banner are redrawn in a dark and a light version. The README
  shows the one that matches GitHub's theme, and the window switches its logo with the light / dark button.
- **Startup Manager** lists the active entries first, then the disabled ones (alphabetical inside each group), in
  the terminal and the window.
- **About WinNow** lists every release and the road to 2.0 (1.6 to 1.8D, then 2.0 Store Edition).
- README screenshots retaken for 1.5, terminal and window, plus new ones for the mode choice, About WinNow and the
  exit question.

## [1.2.2] - 2026-11-07 - Secure Update · Security Compliance Hotfix

The terminal edition and the graphical interface are both **1.2.2 Secure Update · Security Compliance Hotfix**.
It also ships everything from 1.2 Exit & Launcher Update, which was not published on its own.

### Added
- **Update panel in the window**: the update button opens a panel over the window with an animation for each
  step: checking, **Update available** with what changed (Update / Not now / Skip this version), downloading, and
  **Restart required** with **Restart now** (Winnow closes, updates its files and restarts) or **Later** (the
  download is discarded and you keep using the current version). It replaces the plain message box. The download
  and the file swap are separate steps, so nothing is replaced until you choose Restart now.

### Security
- **Winnow's data folder (`C:\ProgramData\Winnow`) is now admin-only**: owner Administrators, full control for
  SYSTEM and Administrators, read-only for Users. Before, any standard account on the PC could add a backup file
  there, and restoring it as administrator would write its registry values. A folder another user created first
  is taken back, links planted in place of its subfolders are removed, and backups (also the ones imported from
  the old WinTooler folder) are only used when an administrator, SYSTEM or you wrote them.
- **Downloaded updates are checked before they are installed**: the SHA256 of every unpacked file is recorded when
  the update is downloaded and compared again at "Restart now"; if anything changed, the update stops.

### Fixed
- A failed update could leave a mix of two versions (for example the new `Winnow.ps1` with the old modules), and
  Winnow would no longer start. Every file and folder the update brings is now set aside first and put back if
  anything fails.

## [1.2] - 2026-11-02 - Exit & Launcher Update

The terminal edition and the graphical interface are both **1.2 Exit & Launcher Update**.

### Added
- **Desktop shortcut question on exit**, in the terminal and the window, whenever there is no shortcut yet
  (always for a copy started with the one-line command). **Yes** creates the shortcut and keeps the files (a
  downloaded copy is first copied to `%LOCALAPPDATA%\Programs\Winnow`). **No** deletes Winnow's own files from
  this PC like an uninstall: the download in `%TEMP%`, that copy and the desktop shortcut, once every Winnow window
  started from them has closed. A folder you extracted yourself is never deleted, and "No" is remembered for it;
  logs and backups are kept.

### Changed
- Opening Winnow again (mode choice, update restart, terminal button) builds its arguments in one place, so the
  language, simulation and update-check settings always carry over.

### Removed
- `Launch-GUI.bat`. `Launch.bat` is the only launcher and asks for the mode (terminal or graphical interface).

## [1.1.5] - 2026-11-07 - Restore Point Choice

The terminal edition and the graphical interface are both **1.1.5 Restore Point Choice**.

### Added
- **Skip the restore point**: before the first change of a session the terminal asks whether to create a System
  Restore point, and the window's confirmation offers Yes (with restore point), No (without it) or Cancel. The
  JSON backup is taken either way.

## [1.1] - 2026-11-04 - Full GUI Release

The graphical interface leaves preview: the terminal and the window have the same tools. The Full GUI Release was
first planned as 1.2 for November 8, 2026.

### Added
- Graphical interface: **step-by-step progress bar** in the status bar for batches (tweaks, app installs and
  uninstalls, uninstall programs, Store apps), with "Step 2 of 5: name".
- Graphical interface: **List available upgrades** in the App Manager (what `winget upgrade` would update), also in
  simulation mode.

### Changed
- "Preview" / "Release Candidate" labels removed from the window, menus and docs.
- **Theme menu with mes patrio**: the theme button opens **Light**, **Dark** (the default logo and banner) and
  **Mes patrio**. November is Panama's patriotic month: mes patrio uses the Panama icon (window, taskbar, desktop
  shortcut), the flag on the Home banner and an aero background in Panama navy and red, and it is the starting theme
  in November. The README banner wears the flag of Panama, and "Proudly made in Panama PTY507" sits next to the
  logo on Home, About, the terminal banner and the README.
- README screenshots retaken for 1.1, including the mes patrio theme.

## [1.0.9] - 2026-11-03 - Selection Fix

The terminal edition and the graphical interface are both **1.0.9 Selection Fix**.

### Fixed
- Graphical interface: with two or more rows selected, **Uninstall programs**, **Install / Uninstall selected** in the
  App Manager and **Enable / Disable** in the Startup Manager sent one empty item named "Item" instead of the
  selected entries ("Uninstall of Item ended with code Cannot bind argument to parameter 'Line'").

### Changed
- Uninstalls (apps, programs, Store apps) print `[i/N]` before each item, like installs and tweaks.

## [1.0.8] - 2026-10-31 - Update Fixer

The terminal edition and the graphical interface are both **1.0.8 Update Fixer**.

### Added
- **Terminal or GUI on every start.** After the language, the first screen asks how to use Winnow: **Terminal**
  (keyboard menus) or **Graphical interface (GUI) (Preview)**. The last choice is highlighted first. `-Terminal`
  and `-GUI` skip the question; `Launch-GUI.bat`, the terminal button in the window and restarts after an update
  skip it too.
- **Shorter one-line command:** `irm eperez98.github.io/WinNow | iex`. It runs the launcher of the latest release, like the old
  `irm https://github.com/eperez98/Winnow/releases/latest/download/run.ps1 | iex`, which keeps working.
- **About Winnow**: `A` in the terminal main menu and Winnow > About Winnow in the window. What Winnow is, how
  its core works, every published release in one line, and what is on the way: **1.5 Full GUI Release** with
  all its upcoming changes. More changes may be added and others removed.

### Fixed
- **Updating from the graphical interface works again.** From 1.0.7.1 to 1.0.7.3 the window kept the logo files
  open, so the update stopped with "The process cannot access the file ... Winnow_icon_128.png" and only the
  terminal could update. The window now reads its images into memory, and the logos are renamed
  (`LOGO/Winnow_128.png`, `LOGO/Winnow_512.png`) so the 1.0.7.x windows can install this release too.

## [1.0.7.3] - 2026-10-29 - HotFix Update Fixer

The terminal edition and the graphical interface are both **1.0.7.3 HotFix Update Fixer**.

### Changed
- **Update all apps** (winget) no longer creates a System Restore point first, in the terminal and in the
  graphical interface. Creating one could take minutes, and winget upgrades are not something a restore point
  undoes. It also no longer asks for confirmation: the button (or `G` in the terminal) runs `winget upgrade --all`
  right away. The JSON backup with the list of installed apps is still saved. Tweaks, services, DNS and every other
  change still create the restore point as before.

## [1.0.7.2] - 2026-10-28 - GUI Release Candidate

Only the graphical interface changes. The terminal edition stays at **1.0.7.1 Stable Release**; the graphical
interface is **1.0.7.2 Release Candidate**.

### Added
- **Light and dark mode** with a sun / moon switch in the top bar. It starts in the Windows apps setting and
  remembers the choice; every colour, badge and the title bar follow it at once.
- **EN | ES** language switch in the top bar (the active language is highlighted) instead of the globe button.
- **Update status button**: "Check for this tool updates". After checking it reads "No updates available", or
  "Update available: x.y.z", which opens the changelog with update now / keep this version / skip this version.
  The startup check now runs in the background after the window opens instead of before it.

### Changed
- **New look**: translucent and flat, in the Windows 11 / iOS style. Acrylic backdrop on Windows 11 22H2 or later
  (solid colour on older builds), frosted cards, rounded corners, blue accent, and app-icon style tiles on the
  home page.
- Version labels: the terminal shows `1.0.7.1 Stable Release`, the window `1.0.7.2 Release Candidate`. The update
  check compares a release with the newer of the two.

### Fixed
- The graphical interface opened minimized when it was started from a minimized console (`Launch-GUI.bat`, after an
  update or a language switch).

## [1.0.7.1] - 2026-10-27 - HotFix & Preview Update

### Added
- **Graphical interface with every module** (still a preview): Tweaks, Preferences, Services, Startup apps,
  App Manager, Uninstall programs, Repair & maintenance, Windows Update, Backups & restore, DNS, Hosts file,
  System information and Logs, grouped in the sidebar like the terminal main menu (Optimize, Apps, Maintain,
  Network, System).
- **New GUI design**: dark window with an orange accent, sidebar, a search bar on top that filters the list of the
  current page (Enter on the App Manager searches all of winget), round buttons for language, terminal edition and
  log, and a home page with a large banner, a **Start here** card that opens the recommended tweaks, and a poster
  card for every tool.
- **Tweak levels**: every tweak is now **Recommended** (18 gentle changes, safe for any PC: nothing is removed,
  services and network are untouched, all can be undone) or **Advanced** (33 changes that need care: removing apps,
  services, network, power plans, interface). The terminal Tweaks menu lists both levels first (`R`, `A`), then the
  categories; the GUI Tweaks page has Recommended / Advanced / All tabs with an explanation card, and asks again when
  advanced tweaks are selected. New `Level` field in `config/tweaks.json`.
- **Update check at every start**: Winnow asks GitHub for the latest release and, when it is newer, shows the
  version and the changelog sections since the installed one. Choices: update now (download, replace this copy,
  restart), keep using the current version, or skip that version. Silent when offline; a failed update rolls back.
  Also `U` in the main menu, the update button in the GUI, and `-NoUpdateCheck` to turn it off.
- **Desktop shortcut** with the Winnow logo (`LOGO/Winnow.ico`), offered once on the first start and available as
  `K` in the main menu and in the GUI. It opens the local copy directly; a copy started from the one-line command is
  first copied to `%LOCALAPPDATA%\Programs\Winnow`.
- GUI extras: select applied tweaks for undo, installed tags and upgrade all in the App Manager, desktop / Store
  switch when uninstalling, pause days for Windows Update, double confirmation before deleting every restore
  point, live output of SFC, DISM and winget in the log.
- Self-checks for the installed-app set and the changelog reader used by the update check.

### Changed
- **Presets follow the levels**: Standard is exactly the recommended set (it no longer trims services, edits the
  hosts file or removes Widgets); Minimal is privacy only; Heavy is Standard plus a selection of advanced tweaks.
- **Terminal main menu reorganized** into the same groups as the GUI: Optimize (1-4), Apps (5-6),
  Maintain (7-9: repair, Windows Update, backups), Network (`D` DNS, `H` hosts), System (`Y` information,
  `L` logs) and Winnow (`G` graphical interface, `U` updates, `K` shortcut, `I` language, `M` simulation).
- Repair tasks, Windows Update status, current DNS, system information, restore point deletion and backup
  deletion are now shared functions used by both editions.

### Fixed
- Installing or uninstalling apps ended with "Collection was of a fixed size": the installed-app list is now kept
  as a set, and it is read again from winget after every install or uninstall so the INSTALLED tags are current.

## [1.0.5] - 2026-10-25 - Release Build

### Added
- **Graphical interface (preview)**: a WPF window in the Windows 11 style that follows the system light or dark
  theme, with sidebar navigation and the Winnow logo. Pages: **Home** (Windows, CPU, memory, system drive, uptime
  and quick actions), **Tweaks** (grouped by category, live state badges, filter, presets, apply and undo),
  **Apps** (filter the catalog or search all of winget, install) and **Coming next**. Changes run in a background
  worker on the same engine, so the window stays responsive and every change still gets a restore point, a
  backup and simulation mode. A live log, the simulation switch and the English / Spanish switch are included.
  Open it with `-GUI`, `Launch-GUI.bat`, or `G` in the terminal main menu.
- **Search winget by name** in the App Manager (`W`): type a name and install any winget package, not only the
  376 catalog apps.
- Self-checks in `tests/` for the uninstall command-line parser and the winget table parser.

### Fixed
- Uninstall programs: uninstallers that open a wizard returned exit code 1 and were not removed. Uninstall
  commands with unquoted paths containing spaces are now split correctly, the uninstaller window is shown so the
  wizard can be completed, and the result is checked against the registry: Winnow reports when a program is
  still installed (for example, when its wizard was cancelled).

## [1.0.1] - 2026-10-24 - Release Build

### Added
- **Language selector at startup**: English or Español is chosen before any option is shown. The last choice is
  highlighted next time, `-Lang en|es` skips the screen, and the main menu can switch language at any time.
- Full Spanish translation: menus, prompts, status messages, and every tweak, service and preset name and description.
- **Uninstall programs**: lists every installed desktop program (the same entries as Settings > Apps) and
  Microsoft Store app. MSI programs and programs with a quiet uninstaller are removed silently; others open their
  own uninstaller. A restore point and backup are taken first, as for every change.

### Changed
- Version label is now `1.0.1 Release Build` in the header, window title and release.

### Fixed
- Check lists with a single item returned no selection on Windows PowerShell 5.1.

## [1.0.0] - 2026-10-24

First release.

### Added
- Keyboard-driven terminal UI with the Winnow logo banner: arrow-key menus, Space to select, `/` to search,
  `U` to undo, Esc to go back.
- Declarative tweak catalog (`config/tweaks.json`): 51 tweaks in 6 categories (Essential, Privacy, Performance,
  Interface, Bloatware, Advanced) with live status detection and real undo, plus 18 ON/OFF preference switches.
- Presets: Minimal, Standard and Heavy, opened pre-selected for review.
- "Undo applied tweaks" scan.
- Backup before every change: a JSON snapshot of the exact registry values, service startup types, DNS servers
  and installed-app list, restorable from **Backups & restore**.
- Backups & restore menu: create, list and roll back to System Restore points; delete the oldest or all restore
  points (system drive only); delete Winnow backups.
- Automatic System Restore point before the first change of each session.
- Simulation mode (`-DryRun` or the `M` key): prints every registry, service, app and command step without running it.
- App Manager: 376 apps via winget with Chocolatey fallback, installed detection, upgrade all.
- Services manager: current vs recommended vs Windows default for 18 common services.
- Startup Manager using Task Manager's own enable/disable flags.
- Repair & maintenance: SFC, DISM, chkdsk scan, temp and disk cleanup, DNS flush, network reset,
  Windows Update reset, Store reset, winget source reset.
- Windows Update: recommended (deferred) policy, Windows defaults, pause 1-35 days, resume.
- DNS changer (Cloudflare, Google, Quad9, OpenDNS, AdGuard or DHCP) and hosts file blocks that can be removed exactly.
- System information and log viewer (`%ProgramData%\Winnow\logs`).
- Scripted use: `-Preset`, `-Apply`, `-Undo`, `-Install`, `-List`, `-Status`, `-Yes`, `-NoRestorePoint`.
- One-line launcher: `irm https://github.com/eperez98/Winnow/releases/latest/download/run.ps1 | iex`.

[Unreleased]: https://github.com/eperez98/Winnow/compare/v1.7...HEAD
[1.7.2]: https://github.com/eperez98/Winnow/releases/tag/v1.7.2
[1.7.1]: https://github.com/eperez98/Winnow/releases/tag/v1.7.1
[1.7]: https://github.com/eperez98/Winnow/releases/tag/v1.7
[1.6]: https://github.com/eperez98/Winnow/releases/tag/v1.6
[1.5]: https://github.com/eperez98/Winnow/releases/tag/v1.5
[1.2.2]: https://github.com/eperez98/Winnow/releases/tag/v1.2.2
[1.2]: https://github.com/eperez98/Winnow/releases/tag/v1.2.2
[1.1.5]: https://github.com/eperez98/Winnow/releases/tag/v1.1.5
[1.1]: https://github.com/eperez98/Winnow/releases/tag/v1.1
[1.0.9]: https://github.com/eperez98/Winnow/releases/tag/v1.0.9
[1.0.8]: https://github.com/eperez98/Winnow/releases/tag/v1.0.8
[1.0.7.3]: https://github.com/eperez98/Winnow/releases/tag/v1.0.7.3
[1.0.7.2]: https://github.com/eperez98/Winnow/releases/tag/v1.0.7.2
[1.0.7.1]: https://github.com/eperez98/Winnow/releases/tag/v1.0.7.1
[1.0.5]: https://github.com/eperez98/Winnow/releases/tag/v1.0.5
[1.0.1]: https://github.com/eperez98/Winnow/releases/tag/v1.0.1
[1.0.0]: https://github.com/eperez98/Winnow/releases/tag/v1.0.0
