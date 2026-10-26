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

package com.leanbitlab.ltvL.reclaim;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ActivityInfo;
import android.content.pm.PackageManager;
import android.content.pm.ResolveInfo;
import android.os.Build;
import android.util.Log;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Shortcuts into the system settings. Each one tries standard android.settings.* actions in order;
 * only shortcuts with an action that resolves on this device are offered. Fire OS's settings app
 * handles a subset of the standard actions, and ACTION_SETTINGS always works as the last resort.
 */
final class ReclaimShortcuts {
    static final String TAG = "ReclaimSettings";

    /** key, then candidate actions in order of preference. */
    private static final String[][] SHORTCUTS = {
            {"settings", "android.settings.SETTINGS"},
            {"network", "android.settings.WIFI_SETTINGS", "android.settings.WIRELESS_SETTINGS"},
            {"display", "android.settings.DISPLAY_SETTINGS"},
            {"sound", "android.settings.SOUND_SETTINGS"},
            {"apps", "android.settings.MANAGE_APPLICATIONS_SETTINGS", "android.settings.APPLICATION_SETTINGS"},
            {"bluetooth", "android.settings.BLUETOOTH_SETTINGS"},
            {"screensaver", "android.settings.DREAM_SETTINGS"},
            {"date", "android.settings.DATE_SETTINGS"},
            {"language", "android.settings.LOCALE_SETTINGS"},
            {"accessibility", "android.settings.ACCESSIBILITY_SETTINGS"},
            {"storage", "android.settings.INTERNAL_STORAGE_SETTINGS"},
            {"developer", "android.settings.APPLICATION_DEVELOPMENT_SETTINGS"},
            {"about", "android.settings.DEVICE_INFO_SETTINGS"},
    };

    private ReclaimShortcuts() {}

    /** Shortcuts that resolve here, in display order: [{key, action, component}]. */
    static List<Map<String, Object>> available(Context context) {
        List<Map<String, Object>> result = new ArrayList<>();
        PackageManager pm = context.getPackageManager();
        for (String[] shortcut : SHORTCUTS) {
            for (int i = 1; i < shortcut.length; i++) {
                ResolveInfo info = pm.resolveActivity(new Intent(shortcut[i]), PackageManager.MATCH_DEFAULT_ONLY);
                // Android 11+ hides other packages from resolveActivity without <queries>, so there
                // an unresolved action is offered anyway and open() falls back if it fails.
                if (info == null && Build.VERSION.SDK_INT < 30) continue;
                Map<String, Object> map = new HashMap<>();
                map.put("key", shortcut[0]);
                map.put("action", shortcut[i]);
                map.put("component", info != null ? componentOf(info.activityInfo) : "");
                result.add(map);
                break;
            }
        }
        return result;
    }

    /** Opens the shortcut, trying each candidate action, then the main settings screen. */
    static boolean open(Context context, String key) {
        String[] candidates = null;
        for (String[] shortcut : SHORTCUTS) {
            if (shortcut[0].equals(key)) candidates = shortcut;
        }
        if (candidates == null) {
            Log.w(TAG, "unknown shortcut " + key);
            return false;
        }
        for (int i = 1; i < candidates.length; i++) {
            if (start(context, key, candidates[i])) return true;
        }
        return start(context, key, "android.settings.SETTINGS");
    }

    private static boolean start(Context context, String key, String action) {
        Intent intent = new Intent(action);
        if (!(context instanceof Activity)) intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        try {
            context.startActivity(intent);
            ResolveInfo info = context.getPackageManager().resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY);
            Log.i(TAG, "shortcut " + key + ": " + action + " -> "
                    + (info != null ? componentOf(info.activityInfo) : "?"));
            return true;
        } catch (ActivityNotFoundException | SecurityException e) {
            Log.w(TAG, "shortcut " + key + ": " + action + " failed: " + e);
            return false;
        }
    }

    private static String componentOf(ActivityInfo info) {
        return new ComponentName(info.packageName, info.name).flattenToShortString();
    }
}
