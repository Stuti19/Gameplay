package com.example.gameplay;

import androidx.annotation.NonNull;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;
import android.content.pm.PackageManager;
import android.content.pm.ApplicationInfo;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.drawable.Drawable;
import android.os.Build;
import android.util.Base64;
import android.graphics.drawable.BitmapDrawable;
import android.content.Intent;
import android.util.Log;
import android.view.KeyEvent;
import android.view.MotionEvent;
import android.view.InputDevice;

import java.io.ByteArrayOutputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class MainActivity extends FlutterActivity {
    private static final String CHANNEL = "com.example.gameplay/games";
    private static final String CONTROLLER_CHANNEL = "game_controller_channel";
    private MethodChannel controllerChannel;

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        // Game list & launcher channel
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL)
            .setMethodCallHandler((call, result) -> {
                if (call.method.equals("getInstalledGames")) {
                    try {
                        List<Map<String, Object>> games = getInstalledGames();
                        result.success(games);
                    } catch (Exception e) {
                        result.error("ERROR", "Failed to get installed games", e.getMessage());
                    }
                } else if (call.method.equals("launchApp")) {
                    try {
                        String packageName = call.argument("packageName");
                        launchApp(packageName);
                        result.success(null);
                    } catch (Exception e) {
                        result.error("ERROR", "Failed to launch app", e.getMessage());
                    }
                } else {
                    result.notImplemented();
                }
            });

        // Controller event channel
        controllerChannel = new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CONTROLLER_CHANNEL);
        controllerChannel.setMethodCallHandler((call, result) -> {
            if (call.method.equals("isControllerConnected")) {
                result.success(isAnyGamepadConnected());
            } else {
                result.notImplemented();
            }
        });
    }

    @Override
    public boolean dispatchKeyEvent(KeyEvent event) {
        if ((event.getSource() & InputDevice.SOURCE_JOYSTICK) == InputDevice.SOURCE_JOYSTICK ||
            (event.getSource() & InputDevice.SOURCE_GAMEPAD) == InputDevice.SOURCE_GAMEPAD ||
            (event.getSource() & InputDevice.SOURCE_DPAD) == InputDevice.SOURCE_DPAD) {

            String type = "button";
            String name = KeyEvent.keyCodeToString(event.getKeyCode());
            boolean value = event.getAction() == KeyEvent.ACTION_DOWN;

            if (controllerChannel != null) {
                controllerChannel.invokeMethod("onControllerEvent", new HashMap<String, Object>() {{
                    put("type", type);
                    put("name", name);
                    put("value", value);
                }});
            }
        }
        return super.dispatchKeyEvent(event);
    }

    @Override
    public boolean dispatchGenericMotionEvent(MotionEvent event) {
        if ((event.getSource() & InputDevice.SOURCE_JOYSTICK) == InputDevice.SOURCE_JOYSTICK) {
            int[] axes = new int[] {
                MotionEvent.AXIS_X, MotionEvent.AXIS_Y,
                MotionEvent.AXIS_Z, MotionEvent.AXIS_RZ,
                MotionEvent.AXIS_LTRIGGER, MotionEvent.AXIS_RTRIGGER
            };
            for (int axis : axes) {
                float value = event.getAxisValue(axis);
                if (controllerChannel != null) {
                    controllerChannel.invokeMethod("onControllerEvent", new HashMap<String, Object>() {{
                        put("type", "axis");
                        put("name", MotionEvent.axisToString(axis));
                        put("value", value);
                    }});
                }
            }
        }
        return super.dispatchGenericMotionEvent(event);
    }

    private boolean isAnyGamepadConnected() {
        int[] deviceIds = InputDevice.getDeviceIds();
        for (int deviceId : deviceIds) {
            InputDevice device = InputDevice.getDevice(deviceId);
            if (device != null) {
                int sources = device.getSources();
                if ((sources & InputDevice.SOURCE_GAMEPAD) == InputDevice.SOURCE_GAMEPAD ||
                    (sources & InputDevice.SOURCE_JOYSTICK) == InputDevice.SOURCE_JOYSTICK) {
                    return true;
                }
            }
        }
        return false;
    }

    private void launchApp(String packageName) {
        Intent intent = getPackageManager().getLaunchIntentForPackage(packageName);
        if (intent != null) {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(intent);
        } else {
            // Log.e("GameDebug", "No activity found to launch app: " + packageName);
        }
    }

    private List<Map<String, Object>> getInstalledGames() {
        PackageManager pm = getContext().getPackageManager();
        List<ApplicationInfo> installedApps = pm.getInstalledApplications(PackageManager.GET_META_DATA);
        List<Map<String, Object>> games = new ArrayList<>();

        for (ApplicationInfo app : installedApps) {
            try {
                boolean isGame;
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    isGame = app.category == ApplicationInfo.CATEGORY_GAME;
                } else {
                    ApplicationInfo ai = pm.getApplicationInfo(app.packageName, 0);
                    isGame = !isSystemApp(ai) && isLikelyGame(app.packageName, pm.getApplicationLabel(ai).toString());
                }

                if (isGame) {
                    String appName = pm.getApplicationLabel(app).toString();
                    Map<String, Object> gameInfo = new HashMap<>();
                    gameInfo.put("name", appName);
                    gameInfo.put("packageName", app.packageName);

                    try {
                        Drawable iconDrawable = pm.getApplicationIcon(app);
                        Bitmap bitmap;

                        int width = iconDrawable.getIntrinsicWidth() > 0 ? iconDrawable.getIntrinsicWidth() : 96;
                        int height = iconDrawable.getIntrinsicHeight() > 0 ? iconDrawable.getIntrinsicHeight() : 96;

                        bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888);
                        Canvas canvas = new Canvas(bitmap);
                        iconDrawable.setBounds(0, 0, canvas.getWidth(), canvas.getHeight());
                        iconDrawable.draw(canvas);

                        Bitmap scaledBitmap = Bitmap.createScaledBitmap(bitmap, 96, 96, true);

                        ByteArrayOutputStream stream = new ByteArrayOutputStream();
                        scaledBitmap.compress(Bitmap.CompressFormat.PNG, 100, stream);
                        String base64Icon = Base64.encodeToString(stream.toByteArray(), Base64.NO_WRAP);
                        gameInfo.put("icon", base64Icon);

                        bitmap.recycle();
                        if (scaledBitmap != bitmap) scaledBitmap.recycle();
                    } catch (Exception e) {
                        gameInfo.put("icon", null);
                        // Log.e("GameDebug", "Failed to get icon for " + appName + ": " + e.getMessage());
                    }

                    games.add(gameInfo);
                }
            } catch (Exception ignored) {}
        }

        return games;
    }

    private boolean isSystemApp(ApplicationInfo ai) {
        return (ai.flags & ApplicationInfo.FLAG_SYSTEM) != 0;
    }

    private boolean isLikelyGame(String packageName, String appName) {
        String[] gameKeywords = {"game", "play", "gaming", "arcade", "rpg"};
        String name = (packageName + " " + appName).toLowerCase();
        for (String keyword : gameKeywords) {
            if (name.contains(keyword)) return true;
        }
        return false;
    }
}
