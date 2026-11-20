# Reclaim Launcher

Reclaim Launcher is a home screen for Fire TV Edition TVs (Fire OS 6) and Fire TV sticks (Fire OS 8). It is the launcher half of [firetv-reclaim](https://github.com/nirbhayagga/firetv-reclaim), which debloats Fire TVs without root and sends the Home button to a third-party launcher.

It is a thin fork of [LTvLauncher](https://github.com/leanbitlab-org/LtvLauncher) by LeanBitLab, which is itself a fork of [FLauncher](https://gitlab.com/flauncher/flauncher). Upstream does the heavy lifting; this fork adds the parts Fire OS needs and keeps its own code in separate files (`lib/reclaim/`, `android/.../ltvL/reclaim/`) so upstream changes merge cleanly.

![The home screen on a Fire TV Edition TV: app rows, favourites and the HDMI inputs row](docs/home.png)

![Browsing the rows and opening HDMI 1 with the remote](docs/demo.gif)

- Application ID: `dev.nirb.reclaim.launcher` (installs next to LTvLauncher)
- Flutter 3.24.5, min SDK 21
- License: GPL-3.0-or-later, same as upstream (see [LICENSE](LICENSE)). Upstream copyright notices are kept in every file.

### Install

1. Download `ReclaimLauncher-armeabi-v7a-release.apk` from the [latest release](https://github.com/nirbhayagga/reclaim-launcher/releases/latest). Fire TV Edition TVs and most Fire TV sticks run 32-bit Fire OS even on 64-bit chips; `arm64-v8a` is for 64-bit Android TV devices (`adb shell getprop ro.product.cpu.abi` tells which).
2. Install it over ADB (`adb install -r ReclaimLauncher-armeabi-v7a-release.apk`) or with the Downloader app.
3. On Fire OS, make it the home screen with [firetv-reclaim](https://github.com/nirbhayagga/firetv-reclaim), which sends the Home button here (Fire OS has no default-launcher setting). On Android TV, use Settings > Accessibility > Set as default launcher, as in LTvLauncher.
4. Optional: preconfigure it with a [provision.json](#provisionjson).

Updates install over the previous version and keep its settings, as long as both were signed with the project's release key (every GitHub release is).

### Fire OS additions

- **Built-in file browser.** Fire OS has no app for `ACTION_GET_CONTENT`, so upstream's wallpaper and banner pickers fail there. Both now open a D-pad file browser of `/sdcard` (and USB drives) that starts in `/sdcard/ReclaimLauncher/` when it exists. Back goes up a folder. It asks for storage access the first time; setup scripts can grant it ahead of time with `adb shell pm grant dev.nirb.reclaim.launcher android.permission.READ_EXTERNAL_STORAGE`. Custom banners are stored downscaled to 640x360.
- **Home button.** Pressing Home on the home screen closes any open panel, scrolls every row back to the start and focuses the first card. Pressing Home in another app returns to the launcher as you left it.
- **No launcher nags on Fire OS.** Fire OS can't change the default launcher and never binds third-party accessibility services, so the "set as default launcher" and Home Button Fix settings are hidden there, and Back on the home screen no longer exits (Fire OS reaches the launcher through firetv-reclaim's HomeRedirect).
- **Amazon system apps hidden.** On Fire OS the stock home screen and its profile picker, setup, tutorial, OTA, support, system status, recommendation ("What Should I Watch") and ad packages, Amazon's screensaver settings and the local Gallery are hidden the first time they show up. Unhiding one sticks. Settings, Appstore, Prime Video and other user-facing Amazon apps stay visible. Settings > Fire TV & Reclaim > Hide Amazon system apps hides them all again. Hidden apps also stay hidden when Fire OS reports a change to their package, which upstream put back on the home screen until the next restart.
- **Diagnostics.** Settings > Fire TV & Reclaim > Diagnostics shows the version, device, storage access, where provision.json was looked for and when it was imported, every input with its state, the switching method, the settings shortcuts the device offers, the image cache and the fork's settings. The same text goes to `adb logcat -s flutter`.
- **No tile for the launcher itself.** On every device the launcher hides its own app tile once, the same way (unhiding it sticks).
- **System settings row.** A home row of shortcuts into the system settings (network, display, sound, apps, Bluetooth, developer options, about, ...), on by default on Fire OS. Only shortcuts whose standard `android.settings.*` intent resolves on the device are offered, with the main settings screen as fallback. Settings > Fire TV & Reclaim chooses the shortcuts and the row position and lists every available shortcut. Long-press a card to get there.
- **HDMI inputs row.** On TVs, a home row with a card per HDMI port from `TvInputManager` (HDMI 1, 2, 3, ...), on by default on Fire OS and absent on sticks. An HDMI-CEC device behind a port shows under its name. Inputs can be renamed and hidden in Settings > Fire TV & Reclaim. Switching tries, in order:
  1. `amazon_player`: Fire OS's input player (`com.amazon.tv.inputpreference.service/com.amazon.tv.inputpreference.player.PassthroughPlayerActivity` with the passthrough channel URI).
  2. `tunenow`: `tvinput://tunenow?inputId=<id>&input_id=<id>`.
  3. `passthrough`: the standard `VIEW` of the passthrough channel URI (stock Android TV).
  4. `tvview`: the launcher's own player, a full-screen `TvView` tuned to the passthrough channel URI. Back returns to the home screen, the screen stays on, and other keys go to the input (and on to an HDMI-CEC device if the TV passes them). When the input reports no signal or isn't available, it says so instead of showing a black screen. It takes audio focus and sets the input's volume, because a hardware input plays no sound until the app does; another app talking briefly ducks it, and one taking over the sound mutes it.

  A port the TV reports as empty is drawn dimmed, and a CEC device in standby says so under its name; the TV reports changes (a device switched on, a cable plugged in) and the row updates. Pressing a card twice reuses the running player instead of stacking a second one, and the built-in player only keeps the screen awake while it has a picture, so the screensaver and sleep timer still work on an empty port. With "Back goes to the connected device" on, a short Back in the built-in player goes to the input (for a CEC device's own menus) and holding Back returns home.

  A strategy that throws `ActivityNotFoundException` or `SecurityException` falls through to the next. On Fire TV Edition TVs (Fire OS 6) the first two need `com.amazon.tv.permission.TUNE_INPUT`, which only Amazon apps hold, and nothing handles the third, so the built-in player is what shows the input there. `adb logcat -s ReclaimInputs` shows which strategy started and what the player's input reported; if the wrong one "works" on your TV, pick one under Switching method (`tunenow_inputId` and `tunenow_input_id` are single-parameter variants of `tunenow`). Upstream's inputs panel in the status bar uses the same chain.

### Screenshots

| | |
|---|---|
| ![The Inputs and System settings rows, with empty HDMI ports dimmed](docs/inputs.png) | ![The HDMI player with nothing plugged in](docs/hdmi-no-signal.png) |
| ![Settings > Fire TV & Reclaim](docs/settings.png) | ![The Diagnostics page](docs/diagnostics.png) |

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

The launcher imports the file when it starts and finds one it hasn't tried yet: a new file, or one that changed since (pushing it again with the same contents and date does nothing). A file whose import failed isn't retried until it changes; `adb logcat -s flutter` shows why. Settings > Fire TV & Reclaim > Import provision.json imports it again by hand, and so does this ADB command (it starts the launcher if needed):

```sh
adb shell am broadcast -a dev.nirb.reclaim.action.IMPORT_PROVISION -n dev.nirb.reclaim.launcher/com.leanbitlab.ltvL.reclaim.ReclaimCommandReceiver
```

The receiver is guarded by `android.permission.DUMP`, which the ADB shell holds and which an app only gets from a privileged signature or an explicit `pm grant` over ADB, so a store app can't trigger it. The worst a trigger can do is import the file again. Values under `settings` are checked against the type of the setting (`"1"` becomes `1` for a number, `"true"` becomes `true`), and a value that can't be converted is dropped with a warning instead of being stored.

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
| `reclaim_back_to_device` | bool | false | in the built-in player, a short Back goes to the input (an HDMI-CEC device's menus) and holding Back returns home |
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

Without them, CI signs with the runner's throwaway debug key. Those APKs install, but a later build can't be installed over them without uninstalling first, so a `v*` tag without the secrets fails instead of publishing. A release also checks that every APK is signed with the certificate whose SHA-256 is pinned in the workflow (`RELEASE_CERT_SHA256`; `apksigner verify --print-certs` shows an APK's), so a release can't go out with the wrong key. Builds aren't obfuscated: the source is public, and stack traces in bug reports stay readable.

Local build: `flutter build apk --release --split-per-abi --target-platform=android-arm,android-arm64`. A local `android/local.properties` with `storeFile`, `storePassword`, `keyAlias` and `keyPassword` signs it; otherwise it gets the debug key.

## Upstream: LTvLauncher

Everything not listed above is [LTvLauncher](https://github.com/leanbitlab-org/LtvLauncher) by [LeanBitLab](https://github.com/LeanBitLab): a fast, private, ad-free Android TV launcher built with Flutter, with D-pad navigation, Continue Watching rows, categories in rows or grids, custom banners and wallpapers, a weather and network status bar, notification overlays, TV input switching, OLED screensavers and backup and restore. Its README, screenshots and setup guide are in its repository; most of its setup guide (default launcher, Home Button Fix, Key Mapper, disabling the stock launcher) is for Android TV and Google TV and doesn't apply on Fire OS, where [firetv-reclaim](https://github.com/nirbhayagga/firetv-reclaim) does that part.

LTvLauncher is itself a fork of [FLauncher](https://gitlab.com/flauncher/flauncher) by Étienne Fesser (through [osrosal's fork](https://github.com/osrosal/flauncher)). Bugs in this fork belong in [this repository's issues](https://github.com/nirbhayagga/reclaim-launcher/issues), not upstream's; upstream's own community is at [@LeanBitLab on Telegram](https://t.me/LeanBitLab) and [r/LeanBitLab_](https://www.reddit.com/r/LeanBitLab_/). The full attribution chain and the dates of the fork's changes are in [NOTICE](NOTICE).

## License

GPL-3.0-or-later, see [LICENSE](LICENSE). Not affiliated with Amazon or LeanBitLab; use at your own risk.
