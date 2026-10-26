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
import android.content.pm.PackageManager;
import android.content.pm.ResolveInfo;
import android.media.tv.TvContract;
import android.media.tv.TvInputInfo;
import android.media.tv.TvInputManager;
import android.net.Uri;
import android.os.Build;
import android.util.Log;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * HDMI and other passthrough inputs: listing them from TvInputManager and switching to one.
 *
 * Fire TV Edition TVs don't switch inputs reliably with the standard passthrough VIEW intent, so
 * switching tries a chain of strategies and logs (tag ReclaimInputs) which one started:
 * <ol>
 * <li>{@code amazon_player}: Fire OS's input player, explicit component, passthrough URI as data</li>
 * <li>{@code tunenow}: VIEW {@code tvinput://tunenow?inputId=<id>&input_id=<id>}</li>
 * <li>{@code passthrough}: the standard VIEW of the passthrough channel URI</li>
 * <li>{@code tvview}: the launcher's own full-screen TvView ({@link ReclaimInputActivity})</li>
 * </ol>
 * A strategy fails over to the next on ActivityNotFoundException or SecurityException. A started
 * activity counts as success: whether it really tuned can only be seen on the TV. On Fire TV Edition
 * TVs the first two need com.amazon.tv.permission.TUNE_INPUT (Amazon apps only) and the third has
 * no handler, so it's the TvView that shows the input there.
 *
 * The strategy names and the auto order are mirrored in lib/reclaim/reclaim_settings.dart.
 */
public final class ReclaimInputs {
    static final String TAG = "ReclaimInputs";

    static final ComponentName AMAZON_PLAYER = new ComponentName(
            "com.amazon.tv.inputpreference.service",
            "com.amazon.tv.inputpreference.player.PassthroughPlayerActivity");

    static final String AUTO = "auto";
    static final String[] AUTO_CHAIN = {"amazon_player", "tunenow", "passthrough", "tvview"};
    /** Every strategy that can be forced in settings. */
    static final String[] STRATEGIES = {
            "amazon_player", "tunenow", "tunenow_inputId", "tunenow_input_id", "passthrough", "tvview"};

    /** The Dart side's preference, read when the caller doesn't pass a method (upstream's panel). */
    private static final String PREFS = "FlutterSharedPreferences";
    private static final String METHOD_PREF = "flutter.reclaim_input_switch_method";

    private ReclaimInputs() {}

    /** TvInputManager.INPUT_STATE_* as the Dart side names them (index = state). */
    static final String[] STATES = {"connected", "standby", "disconnected"};

    /** Passthrough inputs: [{id, type, label, customLabel, parentId, hidden, state}]. */
    static List<Map<String, Object>> list(Context context) {
        List<Map<String, Object>> result = new ArrayList<>();
        try {
            TvInputManager manager = (TvInputManager) context.getSystemService(Context.TV_INPUT_SERVICE);
            if (manager == null) return result;
            for (TvInputInfo input : manager.getTvInputList()) {
                if (!input.isPassthroughInput()) continue;
                Map<String, Object> map = new HashMap<>();
                map.put("id", input.getId());
                map.put("type", input.getType());
                CharSequence label = input.loadLabel(context);
                map.put("label", label != null ? label.toString() : input.getId());
                String customLabel = "";
                boolean hidden = false;
                if (Build.VERSION.SDK_INT >= 24) {
                    CharSequence custom = input.loadCustomLabel(context);
                    customLabel = custom != null ? custom.toString() : "";
                    hidden = input.isHidden(context);
                }
                map.put("customLabel", customLabel);
                map.put("hidden", hidden);
                map.put("parentId", input.getParentId() != null ? input.getParentId() : "");
                map.put("state", stateOf(manager, input.getId()));
                result.add(map);
            }
        } catch (RuntimeException e) {
            // No TV input framework (sticks, emulators) or a broken input service.
            Log.w(TAG, "listing inputs failed: " + e);
        }
        return result;
    }

    /** "connected", "standby" or "disconnected"; "" when the TV won't say. */
    static String stateOf(TvInputManager manager, String inputId) {
        try {
            int state = manager.getInputState(inputId);
            return state >= 0 && state < STATES.length ? STATES[state] : "";
        } catch (RuntimeException e) {
            return "";
        }
    }

    /** Switches with the method saved in settings; used by upstream's inputs panel too. */
    public static boolean launch(Context context, String inputId) {
        return Boolean.TRUE.equals(switchTo(context, inputId, null, null).get("ok"));
    }

    /**
     * Switches to {@code inputId} with {@code method} ("auto" or one of {@link #STRATEGIES}; null
     * reads the saved setting). {@code name} is what the launcher calls the input, for the TvView's
     * messages (null uses the system label). Returns {ok, strategy}.
     */
    static Map<String, Object> switchTo(Context context, String inputId, String method, String name) {
        if (method == null || method.isEmpty()) {
            method = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(METHOD_PREF, AUTO);
        }
        if (!isKnown(method)) {
            // A stale or mistyped preference (provision.json) must not leave the inputs dead.
            Log.w(TAG, "unknown switching method " + method + ", using auto");
            method = AUTO;
        }
        String[] chain = chainFor(method);
        Map<String, Object> result = new HashMap<>();
        result.put("ok", false);
        result.put("strategy", "");
        if (inputId == null || inputId.isEmpty()) return result;

        for (String strategy : chain) {
            Intent intent = intentFor(context, strategy, inputId, name);
            if (intent == null) {
                Log.w(TAG, "unknown strategy " + strategy);
                continue;
            }
            if (!(context instanceof Activity)) intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            try {
                context.startActivity(intent);
                Log.i(TAG, "switched to " + inputId + " with " + strategy + ": " + intent.toUri(0)
                        + " -> " + resolved(context, intent));
                result.put("ok", true);
                result.put("strategy", strategy);
                return result;
            } catch (ActivityNotFoundException | SecurityException e) {
                Log.w(TAG, strategy + " failed for " + inputId + ": " + e);
            }
        }
        Log.w(TAG, "no strategy could switch to " + inputId + " (method " + method + ")");
        return result;
    }

    /** The strategies {@code method} tries, in order. */
    static String[] chainFor(String method) {
        return AUTO.equals(method) ? AUTO_CHAIN : new String[] {method};
    }

    static boolean isKnown(String method) {
        if (AUTO.equals(method)) return true;
        for (String s : STRATEGIES) {
            if (s.equals(method)) return true;
        }
        return false;
    }

    static Intent intentFor(Context context, String strategy, String inputId, String name) {
        Uri passthrough = TvContract.buildChannelUriForPassthroughInput(inputId);
        String id = Uri.encode(inputId);
        switch (strategy) {
            case "amazon_player":
                return new Intent(Intent.ACTION_VIEW, passthrough).setComponent(AMAZON_PLAYER);
            case "tunenow":
                return new Intent(Intent.ACTION_VIEW, Uri.parse("tvinput://tunenow?inputId=" + id + "&input_id=" + id));
            case "tunenow_inputId":
                return new Intent(Intent.ACTION_VIEW, Uri.parse("tvinput://tunenow?inputId=" + id));
            case "tunenow_input_id":
                return new Intent(Intent.ACTION_VIEW, Uri.parse("tvinput://tunenow?input_id=" + id));
            case "passthrough":
                return new Intent(Intent.ACTION_VIEW, passthrough);
            case "tvview":
                // singleTop (with the manifest): a second press reuses the player instead of
                // stacking another one on top.
                return new Intent(context, ReclaimInputActivity.class)
                        .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP)
                        .putExtra(ReclaimInputActivity.EXTRA_INPUT_ID, inputId)
                        .putExtra(ReclaimInputActivity.EXTRA_NAME, name);
            default:
                return null;
        }
    }

    private static String resolved(Context context, Intent intent) {
        if (intent.getComponent() != null) return intent.getComponent().flattenToShortString();
        ResolveInfo info = context.getPackageManager().resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY);
        return info != null && info.activityInfo != null
                ? new ComponentName(info.activityInfo.packageName, info.activityInfo.name).flattenToShortString()
                : "?";
    }
}
