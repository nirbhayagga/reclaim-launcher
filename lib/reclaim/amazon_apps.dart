/*
 * Reclaim Launcher
 * Copyright (C) 2026  Nirbhay Aggarwal
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'package:flauncher/models/app.dart';
import 'package:flauncher/providers/apps_service.dart';

import 'reclaim_settings.dart';

/// Amazon packages that show up in the app list on Fire OS but are not things to launch: the
/// stock home screen and its profile picker, setup and tutorial flows, OTA and support tools,
/// ad, recommendation and notification services, and apps the launcher replaces (screensaver
/// settings, the local gallery). User-facing apps (Settings, Appstore, Prime Video, Music, Photos,
/// Silk, Live TV, the input picker) are not on the list.
const Set<String> amazonSystemPackages = {
  'com.amazon.tv.launcher',
  'com.amazon.ftv.profilepicker',
  'com.amazon.ftv.screensaver',
  'com.amazon.tv.localgallery',
  'com.amazon.ssm',
  'com.amazon.tv.ftvambient',
  'com.amazon.tv.oobe',
  'com.amazon.tv.releasenotes',
  'com.amazon.tmm.tutorial',
  'com.amazon.storm.lightning.tutorial',
  'com.amazon.tv.csapp',
  'com.amazon.tv.support',
  'com.amazon.tv.easyupgrade',
  'com.amazon.device.software.ota',
  'com.amazon.tv.forcedotaupdater.v2',
  'com.amazon.tv.notificationcenter',
  'com.amazon.vizzini',
  'com.amazon.vizzini.ftvcds',
  'com.amazon.tv.alexaalerts',
  'com.amazon.tv.alexanotifications',
  'com.amazon.aria',
  'com.amazon.ceviche',
  'com.amazon.hedwig',
  'com.amazon.katoch',
  'com.amazon.cardinal',
  'com.amazon.connectivitydiag',
  'com.amazon.wifilocker',
  'com.amazon.tv.website_launcher',
  'com.amazon.ftvads.deeplinking',
  'com.amazon.sneakpeek',
  'com.amazon.tv.democontent.provider',
  'com.amazon.systemnotices',
  'com.amazon.device.sale.service',
  'com.amazon.tv.acr',
};

/// Placeholder packages Fire OS ships for preinstalled-app promotions.
const List<String> amazonSystemPrefixes = ['com.amazon.dummy.'];

bool isAmazonSystemApp(String packageName) =>
    amazonSystemPackages.contains(packageName) ||
    amazonSystemPrefixes.any((prefix) => packageName.startsWith(prefix));

/// Whether the launcher hides [packageName] by itself: its own tile everywhere (it would only open
/// the home screen you're on), and the Amazon system apps on Fire OS.
bool isAutoHiddenApp(String packageName, {required String ownPackage, bool fireOs = true}) =>
    packageName == ownPackage || (fireOs && isAmazonSystemApp(packageName));

/// The apps to hide now: auto-hidden apps that are visible and were never hidden by the launcher
/// before. [seen] holds the packages hidden on earlier runs, so an app the user unhid stays
/// visible.
List<App> appsToAutoHide(Iterable<App> apps, Set<String> seen, {required String ownPackage, bool fireOs = true}) => [
      for (final app in apps)
        if (!app.hidden &&
            !seen.contains(app.packageName) &&
            isAutoHiddenApp(app.packageName, ownPackage: ownPackage, fireOs: fireOs))
          app
    ];

/// Hides the auto-hidden apps not hidden before and returns how many were hidden. Every
/// auto-hidden app hidden afterwards is remembered as seen, so unhiding one later sticks.
/// [ignoreSeen] hides them all again (the settings action).
Future<int> autoHideApps(AppsService appsService, ReclaimSettings settings,
    {required String ownPackage, bool fireOs = true, bool ignoreSeen = false}) async {
  final toHide = appsToAutoHide(appsService.applications, ignoreSeen ? const {} : settings.amazonHiddenSeen,
      ownPackage: ownPackage, fireOs: fireOs);
  for (final app in toHide) {
    await appsService.hideApplication(app);
  }
  await settings.addAmazonHiddenSeen([
    ...toHide.map((app) => app.packageName),
    for (final app in appsService.applications)
      if (app.hidden && isAutoHiddenApp(app.packageName, ownPackage: ownPackage, fireOs: fireOs)) app.packageName,
  ]);
  return toHide.length;
}
