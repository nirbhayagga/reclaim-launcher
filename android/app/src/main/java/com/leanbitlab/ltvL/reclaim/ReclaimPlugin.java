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
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Build;

import java.util.HashMap;
import java.util.Map;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityAware;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.PluginRegistry;

/**
 * Fork-only platform code, kept out of upstream's MainActivity so merges stay easy.
 * Registered with one line in MainActivity.configureFlutterEngine.
 */
public final class ReclaimPlugin implements FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler,
        PluginRegistry.RequestPermissionsResultListener, PluginRegistry.NewIntentListener {

    static final String CHANNEL = "dev.nirb.reclaim/method";
    private static final int REQUEST_STORAGE = 0x5EC1;

    private MethodChannel channel;
    private Context appContext;
    private ActivityPluginBinding activityBinding;
    private MethodChannel.Result pendingStorageResult;

    /** True on Amazon devices (Fire TV Edition TVs and Fire TV sticks). */
    public static boolean isFireOs() {
        return "Amazon".equalsIgnoreCase(Build.MANUFACTURER);
    }

    @Override
    public void onAttachedToEngine(FlutterPluginBinding binding) {
        appContext = binding.getApplicationContext();
        channel = new MethodChannel(binding.getBinaryMessenger(), CHANNEL);
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onDetachedFromEngine(FlutterPluginBinding binding) {
        if (channel != null) {
            channel.setMethodCallHandler(null);
            channel = null;
        }
    }

    @Override
    public void onAttachedToActivity(ActivityPluginBinding binding) {
        activityBinding = binding;
        binding.addRequestPermissionsResultListener(this);
        binding.addOnNewIntentListener(this);
    }

    @Override
    public void onDetachedFromActivityForConfigChanges() {
        onDetachedFromActivity();
    }

    @Override
    public void onReattachedToActivityForConfigChanges(ActivityPluginBinding binding) {
        onAttachedToActivity(binding);
    }

    @Override
    public void onDetachedFromActivity() {
        if (activityBinding != null) {
            activityBinding.removeRequestPermissionsResultListener(this);
            activityBinding.removeOnNewIntentListener(this);
            activityBinding = null;
        }
        if (pendingStorageResult != null) {
            pendingStorageResult.success(hasStoragePermission());
            pendingStorageResult = null;
        }
    }

    private Activity activity() {
        return activityBinding != null ? activityBinding.getActivity() : null;
    }

    /** The activity when attached, else the application context (callers add FLAG_ACTIVITY_NEW_TASK). */
    private Context context() {
        Activity a = activity();
        return a != null ? a : appContext;
    }

    @Override
    public void onMethodCall(MethodCall call, MethodChannel.Result result) {
        try {
            switch (call.method) {
                case "getDeviceInfo" -> result.success(deviceInfo());
                case "hasStoragePermission" -> result.success(hasStoragePermission());
                case "requestStoragePermission" -> requestStoragePermission(result);
                case "getSettingsShortcuts" -> result.success(ReclaimShortcuts.available(context()));
                case "openSettingsShortcut" -> result.success(ReclaimShortcuts.open(context(), call.arguments()));
                case "getInputs" -> result.success(ReclaimInputs.list(context()));
                case "switchInput" -> result.success(
                        ReclaimInputs.switchTo(context(), call.argument("id"), call.argument("method"),
                                call.argument("name")));
                default -> result.notImplemented();
            }
        } catch (Exception e) {
            result.error("RECLAIM_ERROR", e.toString(), null);
        }
    }

    private Map<String, Object> deviceInfo() {
        Map<String, Object> info = new HashMap<>();
        info.put("isFireOs", isFireOs());
        info.put("manufacturer", Build.MANUFACTURER);
        info.put("model", Build.MODEL);
        info.put("sdkInt", Build.VERSION.SDK_INT);
        info.put("packageName", appContext.getPackageName());
        return info;
    }

    // --- Home button ------------------------------------------------------------------------------

    /**
     * The launcher is singleTask, so Home (or HomeRedirect's explicit ACTION_MAIN start on Fire OS)
     * arrives here. With window focus and not brought to front, the launcher was already in front:
     * a Home re-press (the same test AOSP Launcher3 uses).
     */
    @Override
    public boolean onNewIntent(Intent intent) {
        if (channel == null || intent == null || !Intent.ACTION_MAIN.equals(intent.getAction())) return false;
        Activity a = activity();
        boolean broughtToFront = (intent.getFlags() & Intent.FLAG_ACTIVITY_BROUGHT_TO_FRONT) != 0;
        Map<String, Object> args = new HashMap<>();
        args.put("alreadyHome", a != null && a.hasWindowFocus() && !broughtToFront);
        channel.invokeMethod("homePressed", args);
        return false;
    }

    // --- Storage (file browser, provision.json) -------------------------------------------------

    private static String storagePermission() {
        // Android 13 split READ_EXTERNAL_STORAGE into per-media permissions; images are all we browse
        // there. Fire OS 6 (API 25) and 7 (API 28) use READ_EXTERNAL_STORAGE. On Fire OS 8 (API 30)
        // it only opens media files: provision.json has to be in the launcher's own files folder.
        return Build.VERSION.SDK_INT >= 33
                ? "android.permission.READ_MEDIA_IMAGES"
                : "android.permission.READ_EXTERNAL_STORAGE";
    }

    private boolean hasStoragePermission() {
        if (Build.VERSION.SDK_INT < 23) return true;
        return appContext.checkSelfPermission(storagePermission()) == PackageManager.PERMISSION_GRANTED;
    }

    private void requestStoragePermission(MethodChannel.Result result) {
        Activity a = activity();
        if (hasStoragePermission() || a == null || Build.VERSION.SDK_INT < 23) {
            result.success(hasStoragePermission());
            return;
        }
        if (pendingStorageResult != null) {
            result.error("ALREADY_REQUESTING", "A storage permission request is already in progress", null);
            return;
        }
        pendingStorageResult = result;
        a.requestPermissions(new String[]{storagePermission()}, REQUEST_STORAGE);
    }

    @Override
    public boolean onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        if (requestCode != REQUEST_STORAGE) return false;
        if (pendingStorageResult != null) {
            boolean granted = grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED;
            pendingStorageResult.success(granted);
            pendingStorageResult = null;
        }
        return true;
    }
}
