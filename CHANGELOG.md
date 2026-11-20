# Changelog

## 0.1.0 (unreleased)

First release of Reclaim Launcher, a fork of LTvLauncher for Fire TV Edition TVs and Fire TV sticks.

- A D-pad file browser for wallpapers and banners, since Fire OS has no file picker.
- Home on the home screen returns to the first card. No default-launcher or Home Button Fix nags on Fire OS.
- Amazon's system apps and the launcher's own tile are hidden, and hidden apps stay hidden when their package changes.
- Rows of system settings shortcuts and HDMI inputs. Inputs open through Fire OS's player where allowed, else the launcher's own full-screen TvView player.
- `provision.json` preconfigures a TV from setup scripts, from the launcher's own folder (`/sdcard/Android/data/dev.nirb.reclaim.launcher/files/`, no permission needed) or `/sdcard/ReclaimLauncher/`. It is imported when new or changed, and again on `adb shell am broadcast -a dev.nirb.reclaim.action.IMPORT_PROVISION`. Setting values are converted to the setting's type or dropped, and nothing is written when the layout fails.
- Inputs reload when the TV reports a change, show a port's state (empty ports dimmed, standby noted), open one player per press, and the built-in player keeps the screen on only while it shows a picture. It also turns the input's sound on and follows audio focus, since a hardware input stays silent until the app sets its volume. Optional: Back goes to the connected device, hold Back to return home.
- Diagnostics page, Open-source licenses page, and the fork's strings in the translation files.
- Less memory: the wallpaper is decoded at screen size and dropped in the background, and the image cache is smaller.
- Per-ABI release APKs, signed with the project's key, from GitHub Actions.
- Reclaim icon and banner; application ID `dev.nirb.reclaim.launcher`, so it installs next to LTvLauncher.

# Upstream changelog

LTvLauncher's and FLauncher's changes, from before the fork:

## Changes from the original

### Features
* Allow users to customize the date widget format, making it possible to display the [date, time](https://pub.dev/documentation/intl/latest/intl/DateFormat-class.html), and any arbitrary text, or to hide it completely.
* Choose what the back button does while being in the launcher: Nothing, Show a fullscreen clock, Show screensaver (a.k.a Ambient Mode).
* Show the active network status next to the date widget.
* Allow users to hide the application category titles.
* Clicking or tapping on an application card now opens it.
* Ability to disable the navigation keys sound.
* The app bar can now hide automatically while not focused.
* Map "Escape" key to the "Back" action.
* Translate to Spanish.

### Removals
* Firebase analytics and crashlytics services.
* Unsplash integration.

### Misc
* Upgrade Flutter version from 3.7.5 to 3.24.5.
* Replace Kotlin code with Java.
* Set new language versions: Java (17), Dart (greater than or equal to 3.4.3).
* Change versioning scheme to \<year>.\<month>.\<monthly release number>
