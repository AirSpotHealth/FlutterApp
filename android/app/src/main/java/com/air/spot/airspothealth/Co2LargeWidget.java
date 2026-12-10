package com.air.spot.airspothealth;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.Context;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.RectF;
import android.net.Uri;
import android.util.Log;
import android.view.View;
import android.widget.RemoteViews;

import java.util.List;

import org.json.JSONObject;
import org.json.JSONArray;
import org.json.JSONException;

import es.antonborri.home_widget.HomeWidgetPlugin;

/**
 * Implementation of App Widget functionality for Large CO2 monitoring widget.
 */
public class Co2LargeWidget extends AppWidgetProvider {

    private static final String TAG = "Co2LargeWidget";
    private static final String WIDGET_DATA_KEY = "widget_data_json";
    private static final String WIDGET_DEVICES_DATA_KEY = "widget_devices_data";
    static void updateAppWidget(Context context, AppWidgetManager appWidgetManager, int appWidgetId) {
        Log.d(TAG, "Updating large widget: " + appWidgetId);
        
        RemoteViews views = new RemoteViews(context.getPackageName(), R.layout.co2_large_widget);
        
        try {
            // Get the configured device ID for this widget instance
            String configuredDeviceId = WidgetConfigurationActivity.loadDeviceIdPref(context, appWidgetId);
            Log.d(TAG, "Widget " + appWidgetId + " configured for device: " + configuredDeviceId);
            
            JSONObject widgetData;
            
            if (configuredDeviceId != null) {
                // Load multi-device data and extract the specific device's data
                String allDevicesJson = HomeWidgetPlugin.Companion.getData(context).getString(WIDGET_DEVICES_DATA_KEY, "{}");
                JSONObject allDevices = new JSONObject(allDevicesJson);
                
                if (allDevices.has(configuredDeviceId)) {
                    widgetData = allDevices.getJSONObject(configuredDeviceId);
                    Log.d(TAG, "Loaded data for configured device: " + configuredDeviceId);
                } else {
                    // Configured device not found in data - use fallback
                    Log.w(TAG, "Configured device " + configuredDeviceId + " not found in data");
                    widgetData = new JSONObject();
                }
            } else {
                // No device configured - use legacy single device data for backward compatibility
                Log.d(TAG, "No device configured, using legacy data");
                String widgetDataJson = HomeWidgetPlugin.Companion.getData(context).getString(WIDGET_DATA_KEY, "{}");
                widgetData = new JSONObject(widgetDataJson);
            }
            
            // Extract all values from JSON with fallbacks
            int co2Int = widgetData.optInt("co2Value", 0);
            String co2Value = co2Int == 0 ? "----" : String.valueOf(co2Int);
            String deviceId = widgetData.optString("deviceId", "");
            String deviceName = widgetData.optString("deviceName", "");
            
            // ALWAYS prefer alias from widget_device_list (source of truth for aliases)
            // This ensures widgets show aliases even if widget_devices_data has BLE name
            String aliasFromList = "";
            if (configuredDeviceId != null) {
                aliasFromList = Co2WidgetViews.getDeviceNameFromList(context, configuredDeviceId);
            }
            
            // Use alias from list if available, otherwise fall back to deviceName from data
            if (!aliasFromList.isEmpty()) {
                deviceName = aliasFromList;
                Log.d(TAG, "Using alias from device list: " + deviceName);
            } else if (deviceName.isEmpty()) {
                // Final fallback
                deviceName = "AirSpot Device";
            }
            
            String powerMode = widgetData.optString("powerMode", "Now");
            String batteryLevel = String.valueOf(widgetData.optInt("batteryLevel", 0));
            boolean isCharging = widgetData.optBoolean("isCharging", false);
            boolean alarmEnabled = widgetData.optBoolean("alarmEnabled", false);
            boolean vibrationEnabled = widgetData.optBoolean("vibrationEnabled", false);
            boolean isConnected = widgetData.optBoolean("isConnected", false);
            boolean isRefreshing = widgetData.optBoolean("isRefreshing", false);
            
            // Extract lastUpdated timestamp
            long lastUpdatedMs = widgetData.optLong("lastUpdated", System.currentTimeMillis());
            String lastUpdatedTime = Co2WidgetViews.formatDataTimestamp(lastUpdatedMs);
            
            // Graph data
            JSONArray co2HistoryArray = widgetData.optJSONArray("co2History");
            List<Integer> co2History = Co2WidgetViews.parseJsonArrayToIntList(co2HistoryArray);
            int greenUpperLimit = widgetData.optInt("greenUpperLimit", 800);
            int yellowUpperLimit = widgetData.optInt("yellowUpperLimit", 1000);
            
            // Zone analysis data
            int greenZonePercentage = widgetData.optInt("greenZonePercentage", 0);
            int yellowZonePercentage = widgetData.optInt("yellowZonePercentage", 0);
            int redZonePercentage = widgetData.optInt("redZonePercentage", 0);
            String dominantZone = widgetData.optString("dominantZone", "none");
            int dominantZonePercentage = widgetData.optInt("dominantZonePercentage", 0);
            
            // Check if we have a valid device connection
            boolean hasValidDevice = !deviceId.isEmpty() && isConnected;
            
            if (hasValidDevice) {
                // Device name and time
                views.setTextViewText(R.id.device_name, deviceName);
                views.setTextViewText(R.id.last_updated, lastUpdatedTime);
                
                // CO2 value with color coding
                views.setTextViewText(R.id.co2_value, co2Value);
                int co2Color = co2Int == 0 ? Color.GRAY : Co2WidgetViews.getDynamicColorForCO2Value(co2Int, greenUpperLimit, yellowUpperLimit);
                views.setTextColor(R.id.co2_value, co2Color);
                
                // Status icons
                Co2WidgetViews.updateStatusIcons(views, batteryLevel, isCharging, alarmEnabled, vibrationEnabled, powerMode, isConnected);
                
                // CO2 History Graph (bar-style like Co2ValueWidget)
                Bitmap graphBitmap = Co2WidgetViews.createBarGraph(context, co2History, greenUpperLimit, yellowUpperLimit);
                views.setImageViewBitmap(R.id.co2_graph, graphBitmap);
                
                // Zone Analysis - Pie Chart and Summary
                Bitmap pieChartBitmap = createZonePieChart(context, greenZonePercentage, yellowZonePercentage, redZonePercentage);
                views.setImageViewBitmap(R.id.zone_pie_chart, pieChartBitmap);
                
                String zoneSummary = greenZonePercentage + "% green zone air environment today";
                views.setTextViewText(R.id.zone_summary, zoneSummary);
                
            } else {
                // No device connected state
                views.setTextViewText(R.id.device_name, "");
                views.setTextViewText(R.id.last_updated, "");
                views.setTextViewText(R.id.co2_value, "----");
                views.setTextColor(R.id.co2_value, Color.GRAY);
                
                // Hide all status icons
                views.setViewVisibility(R.id.battery_icon, View.GONE);
                views.setViewVisibility(R.id.battery_percentage, View.GONE);
                views.setViewVisibility(R.id.alarm_icon, View.GONE);
                views.setViewVisibility(R.id.timer_icon, View.GONE);
                views.setViewVisibility(R.id.power_mode, View.GONE);
                views.setViewVisibility(R.id.vibration_icon, View.GONE);
                
                // Show no data graph
                views.setImageViewResource(R.id.co2_graph, R.drawable.no_data_graph);
                
                // Show empty zone analysis
                views.setImageViewResource(R.id.zone_pie_chart, R.drawable.zone_pie_chart_placeholder);
                views.setTextViewText(R.id.zone_summary, "No data available");
            }
            
            // ALWAYS handle refresh state and setup refresh button (regardless of device connection)
            Co2WidgetViews.showRefreshState(views, isRefreshing, isConnected);
            if (!isRefreshing || !isConnected) views.setBoolean(R.id.refresh_button, "setEnabled", true);
            setupRefreshButton(context, views, appWidgetId, deviceId);
            
            // Set up click intent using deep link with widget flag
            Intent intent = new Intent(context, MainActivity.class);
            intent.setData(Uri.parse("airspothealth://devices?from=widget"));
            intent.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            PendingIntent pendingIntent = PendingIntent.getActivity(context, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
            views.setOnClickPendingIntent(R.id.widget_container, pendingIntent);
            
        } catch (JSONException e) {
            Log.e(TAG, "Error parsing widget data", e);
            // Set fallback values
            views.setTextViewText(R.id.device_name, "AirSpot Device");
            views.setTextViewText(R.id.co2_value, "----");
            views.setTextColor(R.id.co2_value, Color.GRAY);
        }
        
        // Update the widget
        appWidgetManager.updateAppWidget(appWidgetId, views);
    }

    private static Bitmap createZonePieChart(Context context, int greenPercentage, int yellowPercentage, int redPercentage) {
        float density = context.getResources().getDisplayMetrics().density;
        int size = (int)(100 * density); // match iOS 100px
        Bitmap bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888);
        Canvas canvas = new Canvas(bitmap);
        
        // Background circle
        Paint backgroundPaint = new Paint();
        backgroundPaint.setColor(Color.parseColor("#333333"));
        backgroundPaint.setAntiAlias(true);
        canvas.drawCircle(size / 2f, size / 2f, size / 2f, backgroundPaint);
        
        // Pie chart (use same colors as graph bars)
        RectF rect = new RectF(10, 10, size - 10, size - 10);
        Paint paint = new Paint();
        paint.setAntiAlias(true);
        
        float startAngle = 0f;
        
        // Green slice
        if (greenPercentage > 0) {
            paint.setColor(Color.parseColor("#4CAF50"));
            float sweepAngle = (greenPercentage * 360f) / 100f;
            canvas.drawArc(rect, startAngle, sweepAngle, true, paint);
            startAngle += sweepAngle;
        }
        
        // Yellow slice
        if (yellowPercentage > 0) {
            paint.setColor(Color.parseColor("#FF9800"));
            float sweepAngle = (yellowPercentage * 360f) / 100f;
            canvas.drawArc(rect, startAngle, sweepAngle, true, paint);
            startAngle += sweepAngle;
        }
        
        // Red slice
        if (redPercentage > 0) {
            paint.setColor(Color.parseColor("#F44336"));
            float sweepAngle = (redPercentage * 360f) / 100f;
            canvas.drawArc(rect, startAngle, sweepAngle, true, paint);
        }
        
        return bitmap;
    }

    private static void setupRefreshButton(Context context, RemoteViews views, int appWidgetId, String deviceId) {
        // When the refresh button is clicked, send the REFRESH_DATA broadcast
        Intent intent = new Intent(context, Co2LargeWidget.class);
        intent.setAction("com.air.spot.airspothealth.REFRESH_DATA");
        // Optionally, add deviceId as extra if needed
        if (deviceId != null && !deviceId.isEmpty()) {
            intent.putExtra("deviceId", deviceId);
        }
        PendingIntent refreshPendingIntent = PendingIntent.getBroadcast(context, appWidgetId, intent, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        views.setOnClickPendingIntent(R.id.refresh_button, refreshPendingIntent);
        Log.d(TAG, "Refresh button setup to send REFRESH_DATA broadcast");
    }

    @Override
    public void onUpdate(Context context, AppWidgetManager appWidgetManager, int[] appWidgetIds) {
        // There may be multiple widgets active, so update all of them
        for (int appWidgetId : appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId);
        }
    }

    @Override
    public void onEnabled(Context context) {
        // Enter relevant functionality for when the first widget is created
        Log.d(TAG, "Large widget enabled");
    }

    @Override
    public void onDisabled(Context context) {
        // Enter relevant functionality for when the last widget is disabled
        Log.d(TAG, "Large widget disabled");
    }

    @Override
    public void onDeleted(Context context, int[] appWidgetIds) {
        // Clean up preferences when widgets are deleted
        for (int appWidgetId : appWidgetIds) {
            WidgetConfigurationActivity.deleteDeviceIdPref(context, appWidgetId);
            Log.d(TAG, "Cleaned up preferences for widget: " + appWidgetId);
        }
    }

    @Override
    public void onReceive(Context context, Intent intent) {
        super.onReceive(context, intent);
        if ("com.air.spot.airspothealth.REFRESH_DATA".equals(intent.getAction())) {
            // Extract deviceId from the original intent and forward it
            String deviceId = intent.getStringExtra("deviceId");
            Log.d(TAG, "Widget received REFRESH_DATA with deviceId: " + deviceId);
            sendRefreshBroadcast(context, deviceId);
        }
    }

    // Add a static method to send the REFRESH_DATA broadcast
    public static void sendRefreshBroadcast(Context context, String deviceId) {
        Intent broadcastIntent = new Intent("com.air.spot.airspothealth.REFRESH_DATA");
        if (deviceId != null && !deviceId.isEmpty()) {
            broadcastIntent.putExtra("deviceId", deviceId);
            Log.d(TAG, "Sent REFRESH_DATA broadcast from Co2LargeWidget for device: " + deviceId);
        } else {
            Log.d(TAG, "Sent REFRESH_DATA broadcast from Co2LargeWidget (no device specified)");
        }
        context.sendBroadcast(broadcastIntent);
    }
}
