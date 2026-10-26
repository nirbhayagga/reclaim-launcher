# Reclaim Launcher

Reclaim Launcher is a home screen for Fire TV Edition TVs (Fire OS 6) and Fire TV sticks (Fire OS 8). It is the launcher half of [firetv-reclaim](https://github.com/nirbhayagga/firetv-reclaim), which debloats Fire TVs without root and sends the Home button to a third-party launcher.

It is a thin fork of [LTvLauncher](https://github.com/leanbitlab-org/LtvLauncher) by LeanBitLab, which is itself a fork of [FLauncher](https://gitlab.com/flauncher/flauncher). Upstream does the heavy lifting; this fork adds the parts Fire OS needs and keeps its own code in separate files (`lib/reclaim/`, `android/.../ltvL/reclaim/`) so upstream changes merge cleanly.

- Application ID: `dev.nirb.reclaim.launcher` (installs next to LTvLauncher)
- Flutter 3.24.5, min SDK 21
- License: GPL-3.0-or-later, same as upstream (see [LICENSE](LICENSE)). Upstream copyright notices are kept in every file.

### Fire OS additions

- **Built-in file browser.** Fire OS has no app for `ACTION_GET_CONTENT`, so upstream's wallpaper and banner pickers fail there. Both now open a D-pad file browser of `/sdcard` (and USB drives) that starts in `/sdcard/ReclaimLauncher/` when it exists. Back goes up a folder. It asks for storage access the first time; setup scripts can grant it ahead of time with `adb shell pm grant dev.nirb.reclaim.launcher android.permission.READ_EXTERNAL_STORAGE`. Custom banners are stored downscaled to 640x360.
- **Home button.** Pressing Home on the home screen closes any open panel, scrolls every row back to the start and focuses the first card. Pressing Home in another app returns to the launcher as you left it.
- **No launcher nags on Fire OS.** Fire OS can't change the default launcher and never binds third-party accessibility services, so the "set as default launcher" and Home Button Fix settings are hidden there, and Back on the home screen no longer exits (Fire OS reaches the launcher through firetv-reclaim's HomeRedirect).
- **Amazon system apps hidden.** On Fire OS the stock home screen and its profile picker, setup, tutorial, OTA, support, system status, recommendation ("What Should I Watch") and ad packages, Amazon's screensaver settings and the local Gallery are hidden the first time they show up. Unhiding one sticks. Settings, Appstore, Prime Video and other user-facing Amazon apps stay visible. Settings > Fire TV & Reclaim > Hide Amazon system apps hides them all again. Hidden apps also stay hidden when Fire OS reports a change to their package, which upstream put back on the home screen until the next restart.
- **No tile for the launcher itself.** On every device the launcher hides its own app tile once, the same way (unhiding it sticks).
- **System settings row.** A home row of shortcuts into the system settings (network, display, sound, apps, Bluetooth, developer options, about, ...), on by default on Fire OS. Only shortcuts whose standard `android.settings.*` intent resolves on the device are offered, with the main settings screen as fallback. Settings > Fire TV & Reclaim chooses the shortcuts and the row position and lists every available shortcut. Long-press a card to get there.
- **HDMI inputs row.** On TVs, a home row with a card per HDMI port from `TvInputManager` (HDMI 1, 2, 3, ...), on by default on Fire OS and absent on sticks. An HDMI-CEC device behind a port shows under its name. Inputs can be renamed and hidden in Settings > Fire TV & Reclaim. Switching tries, in order:
  1. `amazon_player`: Fire OS's input player (`com.amazon.tv.inputpreference.service/com.amazon.tv.inputpreference.player.PassthroughPlayerActivity` with the passthrough channel URI).
  2. `tunenow`: `tvinput://tunenow?inputId=<id>&input_id=<id>`.
  3. `passthrough`: the standard `VIEW` of the passthrough channel URI (stock Android TV).
  4. `tvview`: the launcher's own player, a full-screen `TvView` tuned to the passthrough channel URI. Back returns to the home screen, the screen stays on, and other keys go to the input (and on to an HDMI-CEC device if the TV passes them). When the input reports no signal or isn't available, it says so instead of showing a black screen.

  A strategy that throws `ActivityNotFoundException` or `SecurityException` falls through to the next. On Fire TV Edition TVs (Fire OS 6) the first two need `com.amazon.tv.permission.TUNE_INPUT`, which only Amazon apps hold, and nothing handles the third, so the built-in player is what shows the input there. `adb logcat -s ReclaimInputs` shows which strategy started and what the player's input reported; if the wrong one "works" on your TV, pick one under Switching method (`tunenow_inputId` and `tunenow_input_id` are single-parameter variants of `tunenow`). Upstream's inputs panel in the status bar uses the same chain.

### provision.json

Setup scripts can preconfigure a TV by putting a `provision.json` (with any images it names next to it) in one of two places:

- **`/sdcard/Android/data/dev.nirb.reclaim.launcher/files/provision.json`**, the launcher's own folder. It needs no permission and works on every Fire OS version, so prefer it.
- **`/sdcard/ReclaimLauncher/provision.json`**, which needs storage access. On Fire OS 8 (Android 11) scoped storage hides it from the launcher even with that permission, so use the first place there (untested on a stick so far).

```sh
adb push provision.json wallpaper.jpg /sdcard/Android/data/dev.nirb.reclaim.launcher/files/
# or, on Fire OS 6 and 7:
adb push provision.json wallpaper.jpg /sdcard/ReclaimLauncher/
adb shell pm grant dev.nirb.reclaim.launcher android.permission.READ_EXTERNAL_STORAGE
```

The launcher imports the file when it starts and finds one it hasn't tried yet: a new file, or one that changed since (pushing it again with the same contents and date does nothing). A file whose import failed isn't retried until it changes; `adb logcat -s flutter` shows why. Settings > Fire TV & Reclaim > Import provision.json imports it again by hand. Values under `settings` are checked against the type of the setting (`"1"` becomes `1` for a number, `"true"` becomes `true`), and a value that can't be converted is dropped with a warning instead of being stored.

The format is the backup v1 JSON that Settings > System > Backup & Restore exports, so an exported backup works as is. For hand-written files every section is optional, and:

- `settings`: preference keys and values, merged into the current ones. The fork's keys are listed below.
- `apps`: entries need only `packageName`; use `"hidden": true` to hide an app. Apps that aren't installed are skipped.
- `categories`: if present, the home screen layout is replaced. Each category needs only `name`; `type` (`"row"`/`"grid"`) and `sort` (`"manual"`/`"alphabetical"`/`"lastUsed"`) can be names, and `"apps": [...]` lists its apps in order. Installed apps the file doesn't place go to "TV Apps"/"Non-TV Apps" (or the first category) like new installs. Without `categories`, the current layout is kept.
- `appsCategories` may use `"category": "<name>"` instead of `categoryId`. `spacers` need only `height`.
- `wallpaper`, `wallpaperDay`, `wallpaperNight`: an image path, absolute or relative to the provision file.

```json
{
  "version": 1,
  "settings": { "show_category_titles": false },
  "apps": [ { "packageName": "com.amazon.venezia", "hidden": true } ],
  "categories": [
    { "name": "Favorites", "type": "row", "apps": ["org.jellyfin.androidtv", "com.disney.disneyplus"] },
    { "name": "TV Apps", "type": "grid" }
  ],
  "wallpaper": "wallpaper.jpg"
}
```

The fork's own settings, usable in `settings`:

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `reclaim_shortcuts_row` | bool | true on Fire OS | show the system settings row |
| `reclaim_shortcuts_row_order` | int | 999 (bottom) | home section index the row goes before |
| `reclaim_shortcuts_row_items` | string list | settings, network, display, sound, apps, bluetooth, developer, about | shortcuts in the row; also `screensaver`, `date`, `language`, `accessibility`, `storage` |
| `reclaim_inputs_row` | bool | true on Fire OS | show the HDMI inputs row (only when the TV has inputs) |
| `reclaim_inputs_row_order` | int | 999 (bottom) | home section index the row goes before |
| `reclaim_input_names` | string list | | `<input id>=<name>` entries |
| `reclaim_inputs_hidden` | string list | | input ids left out of the row |
| `reclaim_input_switch_method` | string | `auto` | `auto`, `amazon_player`, `tunenow`, `tunenow_inputId`, `tunenow_input_id`, `passthrough` or `tvview` |
| `reclaim_amazon_hidden_seen` | string list | | packages already hidden once, Amazon's and the launcher's own (not hidden again) |

### Memory

Fire TV Edition TVs have 1.5 GB of RAM shared with the TV itself, and Fire OS kills background apps early. The fork keeps the launcher small:

- The wallpaper is decoded at the screen's size, at most 1920 pixels wide, just large enough to cover the screen. A 4000x3000 photo takes 10.5 MiB instead of 46 MiB.
- After a minute in the background the wallpaper is dropped from memory and decoded again on return. Quick trips to an app keep it.
- The image cache is 20 MiB / 60 images instead of 35 MiB / 80: the wallpaper (7.9 MiB at 1080p) plus about 13 to 50 app banners. Images on screen are not affected.
- Install the per-ABI APK, not a universal one. Fire TV Edition TVs and most Fire TV sticks run 32-bit Android even on 64-bit chips, so they want **`ReclaimLauncher-armeabi-v7a-release.apk`**. Check with `adb shell getprop ro.product.cpu.abi`.

### Builds and signing

GitHub Actions (`.github/workflows/build.yml`) runs analyze and tests, then builds per-ABI release APKs (`armeabi-v7a` for Fire TV, `arm64-v8a` for other 64-bit TVs) on every push and pull request. The APKs are kept as the `reclaim-launcher-apks` artifact only for tags and manual runs (Actions > Build > Run workflow), to save storage. Pushing a `v*` tag matching `version` in `pubspec.yaml` publishes them as a GitHub release, with the tag's section of [CHANGELOG.md](CHANGELOG.md) as its notes. No universal APK is built: it would carry both ABIs' native code.

To sign with your own key, add these repository secrets:

| Secret | Value |
| --- | --- |
| `KEYSTORE_BASE64` | the keystore file, base64-encoded (`base64 -w0 release.jks`) |
| `KEYSTORE_PASSWORD` | keystore password |
| `KEY_ALIAS` | key alias |
| `KEY_PASSWORD` | key password |

Without them, CI signs with the runner's throwaway debug key. Those APKs install, but a later build can't be installed over them without uninstalling first.

Local build: `flutter build apk --release --split-per-abi --target-platform=android-arm,android-arm64`. A local `android/local.properties` with `storeFile`, `storePassword`, `keyAlias` and `keyPassword` signs it; otherwise it gets the debug key.

The rest of this README, from "LTvLauncher" on, is upstream's.

---

# LTvLauncher

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/banner_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset=".github/assets/banner_light.svg">
  <img alt="LTvLauncher Banner" src=".github/assets/banner_light.svg">
</picture>

<div align="center">

[![Latest Release](https://img.shields.io/github/v/release/leanbitlab-org/LtvLauncher?style=flat-square&color=4f46e5&label=Release)](https://github.com/leanbitlab-org/LtvLauncher/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/leanbitlab-org/LtvLauncher/total?style=flat-square&color=059669&label=Downloads)](https://github.com/leanbitlab-org/LtvLauncher/releases)
[![Stars](https://img.shields.io/github/stars/leanbitlab-org/LtvLauncher?style=flat-square&color=dc2626&label=Stars)](https://github.com/leanbitlab-org/LtvLauncher/stargazers)
[![License: GPL v3](https://img.shields.io/badge/License-GPL_v3-blue.svg?style=flat-square)](https://www.gnu.org/licenses/gpl-3.0)
[![Sponsor](https://img.shields.io/badge/Sponsor-LeanBitLab-db2777?style=flat-square&logo=githubsponsors&logoColor=white)](https://github.com/sponsors/LeanBitLab)
[![Donate on Open Collective](https://img.shields.io/badge/Donate-Open_Collective-1f6feb?style=flat-square&logo=opencollective&logoColor=white)](https://opencollective.com/leanbitlab-org)

**A fast, private, and customizable open-source launcher for Android TV.**  
*Forked from [FLauncher](https://github.com/osrosal/flauncher) (originally by [etienn01](https://gitlab.com/flauncher/flauncher)).*

[Screenshots](#-screenshots) • [Download APKs](#-download) • [Features](#-features) • [Setup Guide](#-setup-guide) • [Community](#-community--contributing) • [Other Projects](https://github.com/LeanBitLab#-android-projects)

</div>

---

## 🚀 Overview

**LTvLauncher** is an open-source, private, and ad-free launcher designed specifically for Android TV, Google TV, and Fire TV devices. Built with Flutter, it delivers a responsive, remote-friendly interface focused on simplicity, speed, and deep customization.

With native D-pad navigation, recency-sorted Continue Watching rows, customizable categories, dynamic weather & status bar widgets, TV input source switching, system-wide notification overlays, and OLED screensavers, LTvLauncher gives you total control over your TV home screen without intrusive ads or algorithmic noise.

---

## 📸 Screenshots

<table>
  <tr>
    <td align="center"><b>Home Screen</b></td>
    <td align="center"><b>Settings Overview</b></td>
    <td align="center"><b>Category & Layout</b></td>
    <td align="center"><b>Accessibility & Remap</b></td>
    <td align="center"><b>OLED Screensaver</b></td>
  </tr>
  <tr>
    <td><img src="docs/images/screenshot_1.png" width="180" alt="Home Screen"/></td>
    <td><img src="docs/images/screenshot_2.png" width="180" alt="Settings Overview"/></td>
    <td><img src="docs/images/screenshot_3.png" width="180" alt="Category & Layout"/></td>
    <td><img src="docs/images/screenshot_4.png" width="180" alt="Accessibility & Remap"/></td>
    <td><img src="docs/images/screensaver.gif" width="180" alt="OLED Screensaver"/></td>
  </tr>
</table>

---

## ✨ Features

### 🎬 Continue Watching & Channels
- **Smart Recency Sorting**: Automatically aggregates and sorts Watch Next program cards by their latest playback timestamp, ensuring your most recently watched shows and movies always appear first.
- **Theme-Adaptive Cards**: Media cards automatically adapt to the active visual style, including glowing focus indicators, border outlines, and corner radiuses.
- **Clean Settings Configuration**: Toggle the Continue Watching channel directly from Settings without cluttering the home screen with persistent permission warnings.

### 🌤️ Status Bar & Weather Integration
- **Breezy Weather Integration**: Seamless support for local weather forecasts via Breezy Weather and Open-Meteo.
- **Smart Unit Conversion**: Automatic Kelvin-to-Celsius/Fahrenheit auto-detection and conversion to prevent temperature anomalies.
- **Weather Indicators**: Configurable precipitation/rain warning icons and customizable refresh intervals.
- **Live Data Consumption Tracker**: Monitor daily network bandwidth (WiFi, Ethernet, or Mobile) directly from the status bar.
- **Quick WiFi Shortcut**: Network status icon doubles as a 1-click shortcut to system WiFi settings.
- **Stable Focus Traversal**: Precise remote focus alignment preventing focus jumps when navigating the status bar.

### 🔔 System Notifications & TV Keypad Control
- **Global Floating Overlays**: Receive real-time notification alerts overlaid across any running TV app.
- **Notification Drawer**: Dedicated remote-friendly panel to view, inspect, and manage system notifications.
- **Intuitive Blocked Apps Manager**: Clean TV remote D-pad controls (Up/Down navigation, Left/Right quick removal, and Clear All) to block unwanted notifications.

### 🎨 Themes, Customization & Banners
- **4 Distinct Visual Themes**: Choose between **Modern / Default**, **Premium**, **Classic**, and **Capsule** card styles.
- **Accent Color Engine**: Personalize the launcher with multiple vibrant color swatches and presets.
- **Dynamic Wallpapers**: Time-based automatic switching between day and night backgrounds, or a true pitch-black background for OLED displays.
- **Custom Banner Support**: Assign custom banner images to sideloaded and unthemed Android TV apps.
- **High-Visibility Focus Indicators**: Double-border focus indicator ensuring sharp cursor visibility on any background, complete with edge bump resistance.

### 📺 TV Inputs & Accessibility
- **Hardware Input Source Selector**: Quickly switch between HDMI 1, HDMI 2, AV, and component inputs directly from the launcher.
- **Built-in Home Button Fix**: Seamless accessibility remapper service for Google TV and Fire TV devices that override default launchers.
- **Burn-in Protection Screensaver**: Minimal OLED screensaver with 30-second clock position shifting.
- **Audio Feedback**: Remote key navigation sound feedback.

### 💾 Privacy & Data Management
- **100% Ad-Free & Private**: No analytics, no ads, no trackers, zero network telemetry.
- **Multiple Backups & Restore Dialog**: Export configuration backups with timestamps and restore them via a D-pad friendly picker.
- **Category Customization**: Reorder, rename, hide, and organize apps in grid or row layouts with remote arrow keys.

---

## 📥 Download

<table border="0">
  <tr>
    <td align="center" valign="middle">
      <a href="https://github.com/leanbitlab-org/LtvLauncher/releases/latest">
        <img alt="Get it on GitHub" src=".github/assets/get_it_on_github.png" height="75">
      </a>
    </td>
    <td align="center" valign="middle">
      <a href="https://apt.izzysoft.de/fdroid/index/apk/com.leanbitlab.ltvL">
        <img alt="Get it on IzzyOnDroid" src=".github/assets/IzzyOnDroid.png" height="75">
      </a>
    </td>
    <td align="center" valign="middle">
      <a href="https://go.aftvnews.com">
        <img alt="Downloader Code: 7259827" src=".github/assets/get_it_on_downloader.png" height="75">
      </a>
    </td>
    <td align="center" valign="middle">
      <a href="https://github.com/leanbitlab-org/LtvLauncher/releases">
        <img alt="Pre-release" src=".github/badges/prerelease.png" height="75">
      </a>
    </td>
  </tr>
</table>

### Architecture Matrix

| File | Target Devices | Architecture |
|:---|:---|:---|
| **`LTvLauncher-universal-release.apk`** | **Recommended** for any Android TV or Fire TV device | Universal |
| **`LTvLauncher-arm64-v8a-release.apk`** | Chromecast with Google TV (4K/HD), Nvidia Shield TV, newer smart TVs | 64-bit ARM (`arm64-v8a`) |
| **`LTvLauncher-armeabi-v7a-release.apk`** | Fire TV Stick (Lite, 4K, 4K Max), older smart TVs, budget boxes | 32-bit ARM (`armeabi-v7a`) |

> [!TIP]
> **Fast Installation via the Downloader App (Fire TV & Android TV)**:
> 1. Open the **Downloader** app by AFTVnews on your TV (available on Amazon Appstore & Google Play Store).
> 2. Enter quick code **`7259827`** in the URL / search box.
> 3. Downloader will automatically download and prompt you to install the latest LTvLauncher release.

---

## 🛠️ Setup Guide

### Method 1: Via Built-in Settings (Recommended for Android TV)
This is the easiest and native way:
1. Open **Settings -> Accessibility -> Set as default launcher**.
2. Select **LTvLauncher** from the system home app picker or default apps list.

> [!NOTE]
> On **Google TV**, the stock launcher (`com.google.android.apps.tv.launcherx`) registers its HOME intent with priority 2, which overrides third-party launcher selections. If your device returns to Google TV when pressing Home, use **Method 2**.

### Method 2: Home Button Fix (Google TV & Fire TV)
If your device blocks changing the default launcher, use LTvLauncher's built-in Home Button Fix:
1. Open **Settings -> Accessibility**.
2. Select **Home Button Fix (Google TV)**.
3. Turn on the accessibility service for **LTvLauncher** in your system settings.

Once enabled, LTvLauncher automatically intercepts Home button presses and brings you straight to your custom home screen.

### Method 3: Remap the Home button via Key Mapper
If you prefer key remapping:
1. Install [Key Mapper](https://github.com/keymapperorg/KeyMapper).
2. Create a trigger for your remote's **Home** button.
3. Bind the action to launch **LTvLauncher**.

### Method 4: Disable the default launcher via ADB

> [!WARNING]
> Disabling system packages carries risks. Proceed with caution and ensure you have ADB debugging enabled on your TV.

Connect your computer to your TV via ADB (`adb connect <tv-ip-address>`) and run:

```shell
# Disable the default Google TV launcher
$ adb shell pm disable-user --user 0 com.google.android.apps.tv.launcherx

# Disable setup fallback to prevent auto-reenabling
$ adb shell pm disable-user --user 0 com.google.android.tungsten.setupwraith
```

To re-enable the default launcher at any time:
```shell
$ adb shell pm enable com.google.android.apps.tv.launcherx
$ adb shell pm enable com.google.android.tungsten.setupwraith
```

---

## 📱 More Android Projects by LeanBitLab

Discover our complete suite of privacy-first, open-source Android applications and utilities:  
👉 **[Explore All LeanBitLab Android Projects](https://github.com/LeanBitLab#-android-projects)**

---

## 🤝 Community & Contributing

- **Bug Reports & Feature Requests**: [Open a GitHub Issue](https://github.com/leanbitlab-org/LtvLauncher/issues)
- **Discussions & Feedback**: [GitHub Discussions](https://github.com/leanbitlab-org/LtvLauncher/discussions)
- **Official Telegram Channel**: [@LeanBitLab](https://t.me/leanbitlab)

---

## 💖 Support the Project

Building and maintaining a lightweight, ad-free Android TV launcher requires hardware testing across various TV chipsets, display profiles, and continuous development.

If LTvLauncher improves your daily TV experience, please consider supporting our work!

<div align="left">
  <a href="https://github.com/sponsors/LeanBitLab">
    <img src="https://img.shields.io/static/v1?label=Sponsor%20on%20GitHub&message=%E2%9D%A4&logo=GitHub&color=%23db2777" height="38" alt="Sponsor LeanBitLab on GitHub"/>
  </a>
  &nbsp;&nbsp;
  <a href="https://opencollective.com/leanbitlab-org">
    <img src="https://img.shields.io/static/v1?label=Donate%20on&message=Open%20Collective&logo=opencollective&logoColor=white&color=%231f6feb" height="38" alt="Donate to LeanBitLab on Open Collective"/>
  </a>
</div>

---

## 📜 Credits & Acknowledgments

- **[FLauncher](https://gitlab.com/flauncher/flauncher)** by [etienn01](https://github.com/etienn01) — The original TV launcher project.
- **[FLauncher (Fork)](https://github.com/osrosal/flauncher)** by [osrosal](https://github.com/osrosal) — The foundation for this fork.
- All [contributors](https://github.com/leanbitlab-org/LtvLauncher/graphs/contributors) and open-source supporters!

---

## ⚖️ License

LTvLauncher is licensed under the **GNU General Public License v3.0 (GPL-3.0)**.  
See the [LICENSE](LICENSE) file for details.
