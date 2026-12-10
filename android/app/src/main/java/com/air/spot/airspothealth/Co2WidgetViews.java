package com.air.spot.airspothealth;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.RectF;
import android.util.Log;
import android.view.View;
import android.widget.RemoteViews;
import java.util.Locale;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import org.json.JSONObject;
import org.json.JSONArray;
import org.json.JSONException;
import es.antonborri.home_widget.HomeWidgetPlugin;

/** Rendering shared by the Android home widget sizes. */
final class Co2WidgetViews {
    private static final String TAG = "Co2WidgetViews";

    private Co2WidgetViews() {}

    static int getDynamicColorForCO2Value(int co2Value, int greenUpperLimit, int yellowUpperLimit) {
        if (co2Value <= greenUpperLimit) {
            return 0xFF4CAF50; // Brand Green
        } else if (co2Value <= yellowUpperLimit) {
            return 0xFFFF9800; // Brand Amber
        } else {
            return 0xFFF44336; // Brand Red
        }
    }

    static String getDeviceNameFromList(Context context, String deviceId) {
        try {
            String deviceListJson = HomeWidgetPlugin.Companion.getData(context)
                    .getString("widget_device_list", "[]");

            if (deviceListJson.isEmpty() || deviceListJson.equals("[]")) {
                return "";
            }

            JSONArray deviceList = new JSONArray(deviceListJson);
            for (int i = 0; i < deviceList.length(); i++) {
                JSONObject device = deviceList.getJSONObject(i);
                String id = device.optString("deviceId", "");
                if (id.equals(deviceId)) {
                    String name = device.optString("deviceName", "");
                    Log.d(TAG, "Found device name from list: " + name + " for device: " + deviceId);
                    return name;
                }
            }
        } catch (JSONException e) {
            Log.e(TAG, "Error reading device list for fallback name", e);
        }
        return "";
    }

    static int getBatteryIcon(int level, boolean isCharging) {
        if (isCharging) {
            return R.drawable.battery_100percent_bolt;
        } else if (level > 75) {
            return R.drawable.battery_100percent;
        } else if (level > 50) {
            return R.drawable.battery_75percent;
        } else if (level > 25) {
            return R.drawable.battery_50percent;
        } else if (level > 10) {
            return R.drawable.battery_25percent;
        } else {
            return R.drawable.battery_0percent;
        }
    }

    static String formatDataTimestamp(long timestampMs) {
        Date date = new Date(timestampMs);
        SimpleDateFormat timeFormat = new SimpleDateFormat("h:mm a", Locale.getDefault());
        return "at " + timeFormat.format(date);
    }

    static Bitmap createBarGraph(Context context, List<Integer> co2History, int greenUpperLimit, int yellowUpperLimit) {
        float density = context.getResources().getDisplayMetrics().density;
        int width = (int)(300 * density);
        int height = (int)(60 * density);
        int padding = (int)(8 * density);
        Bitmap bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888);
        Canvas canvas = new Canvas(bitmap);

        // Background rounded rect
        Paint bg = new Paint();
        bg.setAntiAlias(true);
        bg.setColor(0x1A000000);
        canvas.drawRoundRect(new android.graphics.RectF(0,0,width,height), 8 * density, 8 * density, bg);

        float drawableWidth = width - (2 * padding);
        float drawableHeight = height - (2 * padding);

        if (co2History == null) co2History = new ArrayList<>();
        int maxBars = Math.min(40, co2History.size());
        int startIndex = Math.max(0, co2History.size() - maxBars);

        float barSpacing = 2 * density;
        float barWidth = (drawableWidth - (barSpacing * (40 - 1))) / 40f;

        // Grey background bars
        Paint grey = new Paint();
        grey.setAntiAlias(true);
        grey.setColor(0x40808080);
        for (int i = 0; i < 40; i++) {
            float left = padding + (i * (barWidth + barSpacing));
            android.graphics.RectF r = new android.graphics.RectF(left, padding, left + barWidth, height - padding);
            canvas.drawRoundRect(r, 2 * density, 2 * density, grey);
        }

        // Colored overlay bars
        Paint bar = new Paint();
        bar.setAntiAlias(true);
        int graphMinValue = 0;
        int graphMaxValue = Math.max(yellowUpperLimit * 2, 1600);
        for (int i = 0; i < maxBars; i++) {
            int value = co2History.get(startIndex + i);
            float ratio = (float)(value - graphMinValue) / (graphMaxValue - graphMinValue);
            ratio = Math.max(0.05f, Math.min(1.0f, ratio));
            float barHeight = drawableHeight * ratio;
            int barIndex = (40 - maxBars) + i;
            float left = padding + (barIndex * (barWidth + barSpacing));
            float top = height - padding - barHeight;
            android.graphics.RectF r = new android.graphics.RectF(left, top, left + barWidth, height - padding);
            int color = getDynamicColorForCO2Value(value, greenUpperLimit, yellowUpperLimit);
            bar.setColor(color);
            canvas.drawRoundRect(r, 2 * density, 2 * density, bar);
        }
        return bitmap;
    }

    static void updateStatusIcons(RemoteViews views, String batteryLevel, boolean isCharging,
                                        boolean alarmEnabled, boolean vibrationEnabled, String powerMode, boolean isConnected) {
        // Battery icon and percentage
        views.setViewVisibility(R.id.battery_icon, View.VISIBLE);
        views.setViewVisibility(R.id.battery_percentage, View.VISIBLE);
        int batteryLevelInt = Integer.parseInt(batteryLevel);
        int batteryIcon = getBatteryIcon(batteryLevelInt, isCharging);
        views.setImageViewResource(R.id.battery_icon, batteryIcon);
        views.setTextViewText(R.id.battery_percentage, batteryLevel + "%");

        // Alarm icon
        views.setViewVisibility(R.id.alarm_icon, View.VISIBLE);
        views.setImageViewResource(R.id.alarm_icon, alarmEnabled ? R.drawable.ic_bell : R.drawable.ic_bell_slash);

        // Timer icon and power mode
        views.setViewVisibility(R.id.timer_icon, View.VISIBLE);
        views.setViewVisibility(R.id.power_mode, View.VISIBLE);
        views.setImageViewResource(R.id.timer_icon, R.drawable.ic_timer);
        views.setTextViewText(R.id.power_mode, powerMode);

        // Vibration icon
        views.setViewVisibility(R.id.vibration_icon, View.VISIBLE);
        views.setImageViewResource(R.id.vibration_icon, vibrationEnabled ? R.drawable.ic_iphone_radiowaves : R.drawable.ic_iphone_slash);
    }

    static List<Integer> parseJsonArrayToIntList(JSONArray jsonArray) {
        List<Integer> list = new ArrayList<>();
        if (jsonArray != null) {
            for (int i = 0; i < jsonArray.length(); i++) {
                try {
                    list.add(jsonArray.getInt(i));
                } catch (JSONException e) {
                    Log.e(TAG, "Error parsing CO2 history array", e);
                }
            }
        }
        return list;
    }

    static void showRefreshState(RemoteViews views, boolean refreshing, boolean connected) {
        boolean showProgress = refreshing && connected;
        views.setViewVisibility(R.id.progress_refresh, showProgress ? View.VISIBLE : View.GONE);
        views.setViewVisibility(R.id.refresh_button, showProgress ? View.GONE : View.VISIBLE);
        if (!showProgress) {
            views.setImageViewResource(R.id.refresh_button, connected ? R.drawable.refresh_button_widget : R.drawable.ic_bt_off);
        }
    }
}
