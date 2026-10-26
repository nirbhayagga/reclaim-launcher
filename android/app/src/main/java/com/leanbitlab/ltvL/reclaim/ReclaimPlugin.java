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
import android.media.tv.TvInputManager;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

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

    static final String TAG = "ReclaimPlugin";

    private MethodChannel channel;
    private Context appContext;
    private ActivityPluginBinding activityBinding;
    private MethodChannel.Result pendingStorageResult;

    /** PackageManager and TvInputManager queries run here, off the main thread (ANR-safe). */
    private final ExecutorService background = Executors.newSingleThreadExecutor();
    private final Handler main = new Handler(Looper.getMainLooper());
    private TvInputManager.TvInputCallback inputCallback;
    private final Runnable notifyInputsChanged = () -> {
        if (channel != null) channel.invokeMethod("inputsChanged", null);
    };

    /** True on Amazon devices (Fire TV Edition TVs and Fire TV sticks). */
    public static boolean isFireOs() {
        return "Amazon".equalsIgnoreCase(Build.MANUFACTURER);
    }

    @Override
    public void onAttachedToEngine(FlutterPluginBinding binding) {
        appContext = binding.getApplicationContext();
        channel = new MethodChannel(binding.getBinaryMessenger(), CHANNEL);
        channel.setMethodCallHandler(this);
        watchInputs();
    }

    @Override
    public void onDetachedFromEngine(FlutterPluginBinding binding) {
        unwatchInputs();
        if (channel != null) {
            channel.setMethodCallHandler(null);
            channel = null;
        }
        background.shutdown();
    }

    /** Runs {@code work} in the background and answers {@code result} on the main thread. */
    private <T> void inBackground(MethodChannel.Result result, Callable<T> work) {
        background.execute(() -> {
            try {
                T value = work.call();
                main.post(() -> result.success(value));
            } catch (Throwable e) { // an Error too, or the result is never answered and Dart waits forever
                main.post(() -> result.error("RECLAIM_ERROR", e.toString(), null));
            }
        });
    }

    // --- Inputs --------------------------------------------------------------------------------

    /**
     * Tells the Dart side when an input appears, goes away, changes or is plugged in or out
     * (HDMI-CEC devices switched on later, HDMI services that are late at boot). Several events in
     * a row are reported once.
     */
    private void watchInputs() {
        try {
            TvInputManager manager = (TvInputManager) appContext.getSystemService(Context.TV_INPUT_SERVICE);
            if (manager == null) return;
            inputCallback = new TvInputManager.TvInputCallback() {
                @Override
                public void onInputAdded(String inputId) { inputsChanged("added " + inputId); }

                @Override
                public void onInputRemoved(String inputId) { inputsChanged("removed " + inputId); }

                @Override
                public void onInputUpdated(String inputId) { inputsChanged("updated " + inputId); }

                @Override
                public void onInputStateChanged(String inputId, int state) {
                    inputsChanged(inputId + " state " + state);
                }
            };
            manager.registerCallback(inputCallback, main);
        } catch (RuntimeException e) {
            Log.w(TAG, "can't watch inputs: " + e);
            inputCallback = null;
        }
    }

    private void unwatchInputs() {
        if (inputCallback == null) return;
        try {
            TvInputManager manager = (TvInputManager) appContext.getSystemService(Context.TV_INPUT_SERVICE);
            if (manager != null) manager.unregisterCallback(inputCallback);
        } catch (RuntimeException ignored) {
        }
        inputCallback = null;
        main.removeCallbacks(notifyInputsChanged);
    }

    private void inputsChanged(String what) {
        Log.i(ReclaimInputs.TAG, "input " + what);
        main.removeCallbacks(notifyInputsChanged);
        main.postDelayed(notifyInputsChanged, 500);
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
                case "takeLaunchCommand" -> result.success(takeLaunchCommand());
                case "hasStoragePermission" -> result.success(hasStoragePermission());
                case "requestStoragePermission" -> requestStoragePermission(result);
                case "getSettingsShortcuts" -> inBackground(result, () -> ReclaimShortcuts.available(appContext));
                case "openSettingsShortcut" -> result.success(ReclaimShortcuts.open(context(), call.arguments()));
                case "getInputs" -> inBackground(result, () -> ReclaimInputs.list(appContext));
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
        String command = intent.getStringExtra(ReclaimCommandReceiver.EXTRA_COMMAND);
        if (command != null) {
            // From ReclaimCommandReceiver, not the Home button.
            intent.removeExtra(ReclaimCommandReceiver.EXTRA_COMMAND);
            Map<String, Object> args = new HashMap<>();
            args.put("command", command);
            channel.invokeMethod("command", args);
            return false;
        }
        Activity a = activity();
        boolean broughtToFront = (intent.getFlags() & Intent.FLAG_ACTIVITY_BROUGHT_TO_FRONT) != 0;
        Map<String, Object> args = new HashMap<>();
        args.put("alreadyHome", a != null && a.hasWindowFocus() && !broughtToFront);
        channel.invokeMethod("homePressed", args);
        return false;
    }

    /**
     * The command the launcher was started with (a cold start from ReclaimCommandReceiver, where
     * onNewIntent doesn't run), once; "" when there is none. The system keeps the home task's start
     * intent and replays it when it restarts the launcher after killing it, so a command older than
     * {@link #COMMAND_MAX_AGE_MS} (or from before this boot) is ignored instead of importing again.
     */
    private String takeLaunchCommand() {
        Activity a = activity();
        Intent intent = a != null ? a.getIntent() : null;
        String command = intent != null ? intent.getStringExtra(ReclaimCommandReceiver.EXTRA_COMMAND) : null;
        if (command == null) return "";
        long at = intent.getLongExtra(ReclaimCommandReceiver.EXTRA_COMMAND_AT, -1);
        long age = android.os.SystemClock.elapsedRealtime() - at;
        intent.removeExtra(ReclaimCommandReceiver.EXTRA_COMMAND);
        intent.removeExtra(ReclaimCommandReceiver.EXTRA_COMMAND_AT);
        if (at < 0 || age < 0 || age > COMMAND_MAX_AGE_MS) {
            Log.i(TAG, "ignoring stale launch command " + command);
            return "";
        }
        return command;
    }

    private static final long COMMAND_MAX_AGE_MS = 30_000;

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
