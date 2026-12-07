# Daslight 5 on Linux (Wine)

One script installs the Windows version of **Daslight 5** (DMX lighting control) on Linux
with Wine. It needs no clicks, and it adds a start command and an app launcher entry.

> Unofficial, not a vendor project. Daslight itself is not included. Download the
> installer yourself from the official Daslight website.

## Status

| Feature | State |
|---|---|
| Installation, program start, UI (setup, fixture library, patch) | ✅ works |
| Opening shows (`.dvc`) from the launcher or file manager | ⚙️ built in, untested |
| **USB DMX interfaces** | ❓ untested. The Windows driver can't run under Wine. |
| Art-Net / sACN (network DMX) | ❓ untested, should work in principle |
| EasyView 2 (3D), Hardware Manager, licence activation | ❓ installed, untested |

Tested with: Arch Linux, Wine 11.23, Wayland (XWayland), installer
`Daslight5.exe` version 25.905.165.111
(sha256 `ea56aba9260206d73ea21618c3e00f24daa4558b93bdb54fa4d3a3910458315c`).

## Requirements

- **Wine** with 64-bit support, preferably a recent version
  (Arch: `sudo pacman -S wine`, Debian/Ubuntu: `sudo apt install wine`, Fedora: `sudo dnf install wine`)
- optional: **ImageMagick** (`magick` or `convert`) for the launcher icon
- about **3 GB** of free disk space
- an internet connection (the installer fetches package metadata from the vendor)
- `Daslight5.exe` (the Windows installer from the Daslight website)

You don't need winetricks or any extra Windows runtimes. The installer ships everything required.

## Installation

```bash
cd daslight5-wine
./install.sh ~/Downloads/Daslight5.exe
```

This takes about 4 minutes and needs **no clicks**. When it's done, start Daslight from:

- **App launcher:** the entry "Daslight 5" (you may need to log out and back in before it shows up)
- **Terminal:** `~/.local/bin/daslight5`, or open a show directly with `daslight5 my-show.dvc`

You can delete the `daslight5-wine` folder after installing. Nothing in it is needed any more.

### Options

| Variable / option | Default | Purpose |
|---|---|---|
| `DASLIGHT_PREFIX` | `~/.local/share/wineprefixes/daslight5` | location of the Wine prefix |
| `BIN_DIR` | `~/.local/bin` | location of the `daslight5` start command |
| `--no-launcher` | – | don't create a launcher entry |

Example: `DASLIGHT_PREFIX=~/Wine/daslight ./install.sh Daslight5.exe --no-launcher`

## What goes where

| Path | Contents |
|---|---|
| `~/.local/share/wineprefixes/daslight5/` | Wine prefix with Daslight |
| `…/drive_c/users/<name>/Documents/Daslight 5/` | **your shows and data** (back this up!) |
| `~/.local/share/wineprefixes/daslight5-logs/` | installation logs |
| `~/.local/bin/daslight5` | start command |
| `~/.local/share/applications/daslight5.desktop` | launcher entry |
| `~/.local/share/icons/hicolor/256x256/apps/daslight5.png` | icon |

## Uninstalling

```bash
./uninstall.sh        # asks first; -y skips the question
```
⚠️ This also deletes the prefix, including `Documents/Daslight 5`. Back up your shows first.

## What the script does, and why

This section lets you follow every step and repeat it by hand if needed.

**1. Separate 64-bit prefix** (`wineboot -i`). Daslight stays isolated from other Wine programs.
The script disables `winemenubuilder.exe` for this step, because otherwise Wine adds its own
hidden entries to `~/.local/share/applications`.

**2. Headless installation.** `Daslight5.exe` is built with *Qt Installer Framework 4.8*, which
can install from the command line:
```bash
wine Daslight5.exe install daslight5.win hardwareManager.win sslAll easyView2.win \
  --root 'C:\Program Files\Daslight 5' --accept-licenses --accept-obligations \
  --confirm-command --auto-answer installationErrorWithCancel=Ignore --default-answer
```
(`wine Daslight5.exe search '.*'` lists the available packages.)
Two installer steps don't work under Wine, so the script **skips** them by answering the error
dialog with "Ignore" automatically:

- **USB driver setup `SiudiDriver.exe`:** This Inno Setup window would have to be clicked through
  by hand ("Next", "OK"). The Windows kernel driver it installs can't be loaded under Wine.
  The script blocks it from starting with `WINEDLLOVERRIDES="siudidriver.exe=d"`.
- **`robocopy`** (copies presets to *Documents*): Under Wine this is only a stub that always
  returns error 16. Without "Ignore", the installer aborts and rolls everything back. The script
  does the copy itself with `cp`. The version 25.905 installer contains no presets anyway.

**3. Start problem: DLLs not found.** Without a fix, starting Daslight fails with
```
err:module:import_dll Library Qt5Core.dll (which is needed by "...\Daslight 5.exe") not found
```
`Daslight 5.exe.config` points to the folder `common\Resourcesx64` via
`<probing privatePath="..\common"/>`. That folder holds Qt, ffmpeg, OpenCV and the MSVC runtime.
**Wine doesn't evaluate `privatePath`.** The start command therefore adds the folder to the
Windows PATH:
```bash
export WINEPATH='C:\Program Files\Daslight 5\common\Resourcesx64'
cd "$WINEPREFIX/drive_c/Program Files/Daslight 5/Daslight 5" && wine "Daslight 5.exe"
```
This leaves the installed files unchanged.

**4. Start command and launcher.** `~/.local/bin/daslight5` sets the variables from step 3 and
converts Linux file paths to Windows paths with `winepath -w`, so you can open `.dvc` shows
directly. The icon is generated from `oem.ico`.

## Troubleshooting

- **Verbose output on start:** `WINEDEBUG=err+all daslight5`
- **Installation fails:** Look in `~/.local/share/wineprefixes/daslight5-logs/02-install.log`
  and search for `failed` or `Error`.
- **"Prefix already exists":** Run `./uninstall.sh` first.
- **These messages on start are harmless:** `MESA-EGL: warning …`,
  `RtMidiIn::cancelCallback …`, missing `msacm.*` codecs, OpenSSL symbol lookups in
  `libssl-1_1-x64.dll`.
- **A different installer version:** The script prints a note and continues. If new errors show
  up, the install log usually shows the cause.
