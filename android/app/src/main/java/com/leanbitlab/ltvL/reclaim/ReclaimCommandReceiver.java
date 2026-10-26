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

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;

import com.leanbitlab.ltvL.MainActivity;

/**
 * Commands for setup scripts, sent over ADB:
 * <pre>
 * adb shell am broadcast -a dev.nirb.reclaim.action.IMPORT_PROVISION \
 *     -n dev.nirb.reclaim.launcher/com.leanbitlab.ltvL.reclaim.ReclaimCommandReceiver
 * </pre>
 * The manifest guards the receiver with android.permission.DUMP, which the ADB shell holds and
 * ordinary apps can't be granted, so only ADB (or a system app) can send them. A command brings the
 * launcher to the front with {@link #EXTRA_COMMAND} set; {@link ReclaimPlugin} hands it to Dart.
 */
public final class ReclaimCommandReceiver extends BroadcastReceiver {
    static final String ACTION_IMPORT_PROVISION = "dev.nirb.reclaim.action.IMPORT_PROVISION";
    static final String EXTRA_COMMAND = "dev.nirb.reclaim.extra.COMMAND";
    static final String COMMAND_IMPORT_PROVISION = "importProvision";
    /** When the command was sent (elapsedRealtime), so a relaunch of the home task much later ignores it. */
    static final String EXTRA_COMMAND_AT = "dev.nirb.reclaim.extra.COMMAND_AT";

    @Override
    public void onReceive(Context context, Intent intent) {
        if (intent == null || !ACTION_IMPORT_PROVISION.equals(intent.getAction())) return;
        Log.i(ReclaimPlugin.TAG, "command " + COMMAND_IMPORT_PROVISION + " received");
        context.startActivity(new Intent(context, MainActivity.class)
                .setAction(Intent.ACTION_MAIN)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                .putExtra(EXTRA_COMMAND, COMMAND_IMPORT_PROVISION)
                .putExtra(EXTRA_COMMAND_AT, android.os.SystemClock.elapsedRealtime()));
    }
}
