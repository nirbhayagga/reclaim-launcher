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
import android.graphics.Color;
import android.media.AudioAttributes;
import android.media.AudioFocusRequest;
import android.media.AudioManager;
import android.media.tv.TvContract;
import android.media.tv.TvInputInfo;
import android.media.tv.TvInputManager;
import android.media.tv.TvView;
import android.os.Build;
import android.os.Bundle;
import android.util.Log;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;

/**
 * The {@code tvview} input switching strategy, last in the "auto" chain: shows a passthrough input
 * (an HDMI port) full screen in a TvView tuned to its passthrough channel URI.
 *
 * Fire TV Edition TVs keep their own input player to Amazon apps (it requires
 * com.amazon.tv.permission.TUNE_INPUT), but any app may show a passthrough input in a TvView, which
 * is how other launchers switch inputs there.
 *
 * Back closes it and returns to the launcher; with the "Back goes to the device" setting, a short
 * Back goes to the input instead (for an HDMI-CEC device's own menus) and holding Back closes it.
 * Other keys go to the input, which may pass them on to an HDMI-CEC device. While the input reports no video, a short message replaces the black screen.
 * The screen stays on while video is showing, so the screensaver and sleep timer still work when a
 * port has nothing on it. It is singleTop: a second press of an input card re-tunes this instance
 * instead of stacking another player. Events are logged with tag ReclaimInputs.
 *
 * Sound: a hardware input's sound stays silent until the app sets the session's volume, so the
 * player takes audio focus while it's in front and sets the volume from it, as Android's Live
 * Channels app does: full with focus, ducked while another app briefly talks, silent while another
 * app holds focus.
 */
public final class ReclaimInputActivity extends Activity
        implements AudioManager.OnAudioFocusChangeListener {
    static final String EXTRA_INPUT_ID = "dev.nirb.reclaim.extra.INPUT_ID";
    static final String EXTRA_NAME = "dev.nirb.reclaim.extra.INPUT_NAME";

    // TvInputManager.VIDEO_UNAVAILABLE_REASON_* values; the last two are newer than Fire OS.
    private static final int REASON_TUNING = 1;
    private static final int REASON_WEAK_SIGNAL = 2;
    private static final int REASON_BUFFERING = 3;
    private static final int REASON_AUDIO_ONLY = 4;
    private static final int REASON_NOT_CONNECTED = 5;
    private static final int REASON_INSUFFICIENT_RESOURCE = 6;

    /** The Dart side's "Back goes to the device" preference. */
    private static final String PREFS = "FlutterSharedPreferences";
    private static final String BACK_TO_DEVICE_PREF = "flutter.reclaim_back_to_device";
    private static final long HOLD_MS = 700;

    static final float VOLUME_FULL = 1f;
    static final float VOLUME_DUCKED = 0.3f;
    static final float VOLUME_SILENT = 0f;

    private String inputId;
    private String name;
    private TvView tvView;
    private View messageBox;
    private TextView messageText;
    private TextView hint;
    private boolean backToDevice;
    private long backDownAt;
    private boolean backHeld;
    private AudioManager audioManager;
    private AudioFocusRequest focusRequest;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        inputId = getIntent().getStringExtra(EXTRA_INPUT_ID);
        if (inputId == null || inputId.isEmpty()) {
            Log.w(ReclaimInputs.TAG, "tvview started without an input id");
            finish();
            return;
        }
        name = getIntent().getStringExtra(EXTRA_NAME);
        if (name == null || name.trim().isEmpty()) name = systemName(this, inputId);

        FrameLayout root = new FrameLayout(this);
        root.setBackgroundColor(Color.BLACK);

        tvView = new TvView(this);
        tvView.setCallback(new Callback(this));
        // Focused, the TvView hands keys to the input session (for HDMI-CEC remote control).
        tvView.setFocusable(true);
        root.addView(tvView, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

        LinearLayout box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setGravity(Gravity.CENTER_HORIZONTAL);
        box.setVisibility(View.GONE);
        messageText = text(28, 0xFFFFFFFF);
        box.addView(messageText);
        backToDevice = getSharedPreferences(PREFS, MODE_PRIVATE).getBoolean(BACK_TO_DEVICE_PREF, false);
        hint = text(16, 0x99FFFFFF);
        hint.setText(backToDevice ? "Hold Back to return to the home screen" : "Press Back to return to the home screen");
        hint.setPadding(0, dp(12), 0, 0);
        box.addView(hint);
        root.addView(box, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT, Gravity.CENTER));
        messageBox = box;

        setContentView(root);
        tvView.requestFocus();
    }

    @Override
    protected void onStart() {
        super.onStart();
        requestAudioFocus();
        tune();
    }

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        setIntent(intent);
        String newId = intent.getStringExtra(EXTRA_INPUT_ID);
        if (newId == null || newId.isEmpty()) return;
        String newName = intent.getStringExtra(EXTRA_NAME);
        boolean changed = !newId.equals(inputId);
        inputId = newId;
        name = newName == null || newName.trim().isEmpty() ? systemName(this, inputId) : newName;
        Log.i(ReclaimInputs.TAG, "tvview asked again for " + inputId + (changed ? "" : " (already showing it)"));
        // onStart doesn't run again while the activity is in front, so re-tune here.
        if (changed && tvView != null) tune();
    }

    private void tune() {
        if (tvView == null) return;
        showMessage(null);
        try {
            tvView.tune(inputId, TvContract.buildChannelUriForPassthroughInput(inputId));
            Log.i(ReclaimInputs.TAG, "tvview tuning to " + inputId);
        } catch (RuntimeException e) {
            Log.w(ReclaimInputs.TAG, "tvview could not tune to " + inputId + ": " + e);
            showMessage(name + " is not available");
        }
    }

    @Override
    protected void onStop() {
        // Releases the input session; onStart tunes again if the player comes back.
        if (tvView != null) tvView.reset();
        abandonAudioFocus();
        keepScreenOn(false);
        super.onStop();
    }

    /**
     * Takes audio focus and turns the input's sound on. The TvView keeps the volume and applies it to
     * each session it opens, so it survives re-tuning. When focus is refused (a call, say) the sound
     * still comes on: a silent console is worse than one talking over something.
     */
    private void requestAudioFocus() {
        if (audioManager == null) audioManager = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
        int result = AudioManager.AUDIOFOCUS_REQUEST_FAILED;
        if (audioManager != null) {
            try {
                if (Build.VERSION.SDK_INT >= 26) {
                    if (focusRequest == null) {
                        focusRequest = new AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                                .setAudioAttributes(new AudioAttributes.Builder()
                                        .setUsage(AudioAttributes.USAGE_MEDIA)
                                        .setContentType(AudioAttributes.CONTENT_TYPE_MOVIE)
                                        .build())
                                .setOnAudioFocusChangeListener(this)
                                .build();
                    }
                    result = audioManager.requestAudioFocus(focusRequest);
                } else {
                    result = legacyRequestFocus();
                }
            } catch (RuntimeException e) {
                Log.w(ReclaimInputs.TAG, "tvview could not take audio focus: " + e);
            }
        }
        if (result != AudioManager.AUDIOFOCUS_REQUEST_GRANTED) {
            Log.w(ReclaimInputs.TAG, "tvview audio focus not granted (" + result + "), sound on anyway");
        }
        setVolume(VOLUME_FULL);
    }

    private void abandonAudioFocus() {
        if (audioManager == null) return;
        try {
            if (Build.VERSION.SDK_INT >= 26) {
                if (focusRequest != null) audioManager.abandonAudioFocusRequest(focusRequest);
            } else {
                legacyAbandonFocus();
            }
        } catch (RuntimeException e) {
            Log.w(ReclaimInputs.TAG, "tvview could not release audio focus: " + e);
        }
    }

    @SuppressWarnings("deprecation")
    private int legacyRequestFocus() {
        return audioManager.requestAudioFocus(this, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN);
    }

    @SuppressWarnings("deprecation")
    private void legacyAbandonFocus() {
        audioManager.abandonAudioFocus(this);
    }

    @Override
    public void onAudioFocusChange(int focusChange) {
        Log.i(ReclaimInputs.TAG, "tvview audio focus change " + focusChange);
        setVolume(volumeFor(focusChange));
    }

    /** The input's volume for an audio focus change. */
    static float volumeFor(int focusChange) {
        switch (focusChange) {
            case AudioManager.AUDIOFOCUS_GAIN:
                return VOLUME_FULL;
            case AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK:
                return VOLUME_DUCKED;
            default:
                return VOLUME_SILENT;
        }
    }

    private void setVolume(float volume) {
        if (tvView != null) tvView.setStreamVolume(volume);
    }

    /** Keeps the screen awake only while the input shows a picture. */
    void keepScreenOn(boolean on) {
        if (on) {
            getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        } else {
            getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        }
    }

    @Override
    public boolean dispatchKeyEvent(KeyEvent event) {
        switch (event.getKeyCode()) {
            case KeyEvent.KEYCODE_BACK:
            case KeyEvent.KEYCODE_ESCAPE:
                // Handled before the TvView sees it, so the input can't swallow it.
                if (backToDevice) return backToDeviceKey(event);
                if (event.getAction() == KeyEvent.ACTION_UP && !event.isCanceled()) finish();
                return true;
            case KeyEvent.KEYCODE_VOLUME_UP:
            case KeyEvent.KEYCODE_VOLUME_DOWN:
            case KeyEvent.KEYCODE_VOLUME_MUTE:
                // Left to the window's own volume handling.
                return false;
            default:
                return super.dispatchKeyEvent(event);
        }
    }

    /**
     * "Back goes to the device": a held Back ({@link #HOLD_MS}) closes the player; a short press is
     * replayed into the TvView as a complete press, so the input (and a CEC device behind it) gets
     * it. Returns true: the event never reaches the system.
     */
    private boolean backToDeviceKey(KeyEvent event) {
        if (event.getAction() == KeyEvent.ACTION_DOWN) {
            if (event.getRepeatCount() == 0) {
                backDownAt = event.getEventTime();
                backHeld = false;
            } else if (!backHeld && event.getEventTime() - backDownAt >= HOLD_MS) {
                backHeld = true;
                Log.i(ReclaimInputs.TAG, "tvview closed with a held Back");
                finish();
            }
            return true;
        }
        if (event.getAction() == KeyEvent.ACTION_UP && !backHeld && !event.isCanceled() && tvView != null) {
            long now = event.getEventTime();
            tvView.dispatchKeyEvent(new KeyEvent(now, now, KeyEvent.ACTION_DOWN, event.getKeyCode(), 0));
            tvView.dispatchKeyEvent(new KeyEvent(now, now, KeyEvent.ACTION_UP, event.getKeyCode(), 0));
        }
        return true;
    }

    /** Shows {@code message} over the input, or hides the message when null. */
    void showMessage(String message) {
        if (messageBox == null) return;
        if (message == null) {
            messageBox.setVisibility(View.GONE);
        } else {
            messageText.setText(message);
            messageBox.setVisibility(View.VISIBLE);
        }
    }

    /** Whether a video-unavailable reason is a pause in a working connection rather than nothing. */
    static boolean isTransient(int reason) {
        return reason == REASON_TUNING || reason == REASON_BUFFERING;
    }

    /** The message for a video-unavailable reason, or null for the transient ones. */
    static String unavailableMessage(int reason, String name) {
        switch (reason) {
            case REASON_TUNING:
            case REASON_BUFFERING:
                return null;
            case REASON_AUDIO_ONLY:
                return "No picture on " + name;
            case REASON_NOT_CONNECTED:
                return "Nothing is connected to " + name;
            case REASON_INSUFFICIENT_RESOURCE:
                return name + " is busy";
            case REASON_WEAK_SIGNAL:
            default:
                return "No signal on " + name;
        }
    }

    /** The input's label from the TV's settings, else its system label ("HDMI 1"). */
    static String systemName(Context context, String inputId) {
        try {
            TvInputManager manager = (TvInputManager) context.getSystemService(Context.TV_INPUT_SERVICE);
            TvInputInfo info = manager != null ? manager.getTvInputInfo(inputId) : null;
            if (info != null) {
                CharSequence custom = Build.VERSION.SDK_INT >= 24 ? info.loadCustomLabel(context) : null;
                if (custom != null && custom.length() > 0) return custom.toString();
                CharSequence label = info.loadLabel(context);
                if (label != null && label.length() > 0) return label.toString();
            }
        } catch (RuntimeException e) {
            Log.w(ReclaimInputs.TAG, "no label for " + inputId + ": " + e);
        }
        return "this input";
    }

    private TextView text(int sp, int color) {
        TextView view = new TextView(this);
        view.setTextColor(color);
        view.setTextSize(TypedValue.COMPLEX_UNIT_SP, sp);
        view.setGravity(Gravity.CENTER);
        return view;
    }

    private int dp(int value) {
        return Math.round(value * getResources().getDisplayMetrics().density);
    }

    /** TvView events: logged, and turned into the message. */
    private static final class Callback extends TvView.TvInputCallback {
        private final ReclaimInputActivity activity;

        Callback(ReclaimInputActivity activity) {
            this.activity = activity;
        }

        @Override
        public void onConnectionFailed(String inputId) {
            Log.w(ReclaimInputs.TAG, "tvview connection to " + inputId + " failed");
            activity.showMessage(activity.name + " is not available");
            activity.keepScreenOn(false);
        }

        @Override
        public void onDisconnected(String inputId) {
            Log.w(ReclaimInputs.TAG, "tvview disconnected from " + inputId);
            activity.showMessage(activity.name + " is not available");
            activity.keepScreenOn(false);
        }

        @Override
        public void onVideoAvailable(String inputId) {
            Log.i(ReclaimInputs.TAG, "tvview showing " + inputId);
            activity.showMessage(null);
            activity.keepScreenOn(true);
        }

        @Override
        public void onVideoUnavailable(String inputId, int reason) {
            Log.i(ReclaimInputs.TAG, "tvview has no video from " + inputId + " (reason " + reason + ")");
            activity.showMessage(unavailableMessage(reason, activity.name));
            // No signal: let the screensaver and sleep timer run, as on an empty port in the TV's own UI.
            if (!isTransient(reason)) activity.keepScreenOn(false);
        }
    }
}
