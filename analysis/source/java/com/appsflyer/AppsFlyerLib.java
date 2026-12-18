package com.appsflyer;

import android.app.Activity;
import android.content.BroadcastReceiver;
import android.content.ContentResolver;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.database.Cursor;
import android.net.ConnectivityManager;
import android.net.NetworkInfo;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Process;
import android.provider.Settings;
import android.telephony.TelephonyManager;
import android.util.Log;
import com.appsflyer.cache.CacheManager;
import com.appsflyer.cache.RequestCacheData;
import com.facebook.internal.ServerProtocol;
import com.google.android.gms.ads.identifier.AdvertisingIdClient;
import com.wsg.dnd.AndroidHelper;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.io.UnsupportedEncodingException;
import java.lang.ref.WeakReference;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.text.SimpleDateFormat;
import java.util.Arrays;
import java.util.Date;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class AppsFlyerLib extends BroadcastReceiver {
    static final String AF_COUNTER_PREF = "appsFlyerCount";
    static final String AF_EVENT_COUNTER_PREF = "appsFlyerCount";
    protected static final String AF_SHARED_PREF = "appsflyer-data";
    private static final String ANDROID_ID_CACHED_PREF = "androidIdCached";
    public static final String APPS_TRACKING_URL = "https://track.appsflyer.com/api/v2.3/androidevent?buildnumber=1.17&app_id=";
    public static final String ATTRIBUTION_ID_COLUMN_NAME = "aid";
    static final String ATTRIBUTION_ID_PREF = "attributionId";
    private static final String CACHED_CHANNEL_PREF = "CACHED_CHANNEL";
    private static final String CACHED_URL_PARAMTER = "&isCachedRequest=true";
    private static final String CALL_SERVER_ACTION = "call server.";
    private static final String DEEPLINK_ATTR_PREF = "deeplinkAttribution";
    private static final String ERROR_PREFIX = "ERROR:";
    public static final String EVENTS_TRACKING_URL = "https://events.appsflyer.com/api/v2.3/androidevent?buildnumber=1.17&app_id=";
    static final String FIRST_INSTALL_PREF = "appsFlyerFirstInstall";
    private static final String IMEI_CACHED_PREF = "imeiCached";
    private static final String INSTALL_STORE_PREF = "INSTALL_STORE";
    private static final String INSTALL_UPDATE_DATE_FORMAT = "yyyy-MM-dd_hhmmZ";
    private static final String IN_APP_EVENTS_API = "1";
    public static final String LOG_TAG = "AppsFlyer_1.17";
    private static final String ON_RECIEVE_CALLED = "onRecieve called. refferer=";
    private static final String PREPARE_DATA_ACTION = "collect data for server";
    private static final String PRE_INSTALL_PREF = "preInstallName";
    protected static final String REFERRER_PREF = "referrer";
    public static final String SDK_BUILD_NUMBER = "1.17";
    static final String SENT_SUCCESSFULLY_PREF = "sentSuccessfully";
    public static final String SERVER_BUILD_NUMBER = "2.3";
    private static final String SERVER_RESPONDED_ACTION = "response from server. status=";
    private static final String UNINSTALL_URL = "https://track.appsflyer.com/api/v2.3/uninsall?buildnumber=1.17";
    private static final String WARNING_PREFIX = "WARNING:";
    private static long lastCacheCheck;
    public static final Uri ATTRIBUTION_ID_CONTENT_URI = Uri.parse("content://com.facebook.katana.provider.AttributionIdProvider");
    private static final List<String> IGNORABLE_KEYS = Arrays.asList("is_cache");
    private static AppsFlyerConversionListener conversionDataListener = null;
    private static boolean isDuringCheckCache = false;
    private static ScheduledExecutorService cacheScheduler = null;

    @Override // android.content.BroadcastReceiver
    public void onReceive(Context context, Intent intent) {
        if ("android.intent.action.PACKAGE_REMOVED".equals(intent.getAction())) {
            String packageName = intent.getDataString();
            sendUninstall(packageName, context);
            return;
        }
        String shouldMonitor = intent.getStringExtra(AppsFlyerProperties.IS_MONITOR);
        if (shouldMonitor != null) {
            Log.i(LOG_TAG, "Turning on monitoring.");
            AppsFlyerProperties.getInstance().set(AppsFlyerProperties.IS_MONITOR, shouldMonitor.equals(ServerProtocol.DIALOG_RETURN_SCOPES_TRUE));
            monitor(context, null, MonitorMessages.START_TRACKING, context.getPackageName());
            return;
        }
        Log.i(LOG_TAG, "****** onReceive called *******");
        debugAction("******* onReceive: ", "", context);
        AppsFlyerProperties.getInstance().setOnReceiveCalled();
        String referrer = intent.getStringExtra(REFERRER_PREF);
        if (shouldLog(context)) {
            Log.i(LOG_TAG, LogMessages.PLAY_STORE_REFERRER_RECIEVED + referrer);
        }
        if (referrer != null) {
            debugAction("BroadcastReceiver got referrer: ", referrer, context);
            debugAction(ON_RECIEVE_CALLED, referrer, context);
            SharedPreferences sharedPreferences = context.getSharedPreferences(AF_SHARED_PREF, 0);
            SharedPreferences.Editor editor = sharedPreferences.edit();
            editor.putString(REFERRER_PREF, referrer);
            editor.commit();
            AppsFlyerProperties.getInstance().setReferrer(referrer);
            if (AppsFlyerProperties.getInstance().isLaunchCollectedReferrerd()) {
                Log.i(LOG_TAG, "onReceive: isLaunchCalled");
                runInBackground(context, null, null, null, referrer, false);
            }
        }
    }

    private void sendUninstall(String packageName, Context context) {
        HttpURLConnection connection = null;
        try {
            try {
                String urlString = UNINSTALL_URL;
                if (shouldLog(context)) {
                    Log.i(LOG_TAG, "Calling server for uninstall url: " + urlString);
                }
                Map<String, String> parameters = new HashMap<>();
                parameters.put(MonitorMessages.PACKAGE, packageName);
                addAdvertiserIDData(context, parameters);
                addDeviceTracking(context, parameters);
                String postData = mapToString(parameters);
                URL url = new URL(urlString);
                HttpURLConnection connection2 = (HttpURLConnection) url.openConnection();
                connection2.setRequestMethod("POST");
                int contentLength = postData.getBytes().length;
                connection2.setRequestProperty("Content-Length", contentLength + "");
                connection2.setRequestProperty("Connection", "close");
                connection2.setConnectTimeout(AndroidHelper.EXITGAME_DIALOG_SHOW);
                connection2.setDoOutput(true);
                OutputStreamWriter out = null;
                try {
                    OutputStreamWriter out2 = new OutputStreamWriter(connection2.getOutputStream());
                    try {
                        out2.write(postData);
                        if (out2 != null) {
                            out2.close();
                        }
                        int statusCode = connection2.getResponseCode();
                        if (statusCode == 200) {
                            if (shouldLog(context)) {
                                Log.i(LOG_TAG, "Uninstall sent successfully: " + packageName);
                            }
                        } else if (shouldLog(context)) {
                            Log.i(LOG_TAG, "Failed to send uninstall: " + packageName);
                        }
                        if (connection2 != null) {
                            connection2.disconnect();
                        }
                    } catch (Throwable th) {
                        th = th;
                        out = out2;
                        if (out != null) {
                            out.close();
                        }
                        throw th;
                    }
                } catch (Throwable th2) {
                    th = th2;
                }
            } catch (Throwable t) {
                if (shouldLog(context)) {
                    Log.i(LOG_TAG, "Failed to send uninstall: " + packageName + " :" + t.getLocalizedMessage());
                }
                if (0 != 0) {
                    connection.disconnect();
                }
            }
        } catch (Throwable th3) {
            if (0 != 0) {
                connection.disconnect();
            }
            throw th3;
        }
    }

    private static void debugAction(String actionMsg, String parameter, Context context) {
        if (context != null && "com.appsflyer".equals(context.getPackageName())) {
            DebugLogQueue.getInstance().push(actionMsg + parameter);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static boolean shouldLog(Context context) {
        return !AppsFlyerProperties.getInstance().isDisableLog();
    }

    protected static void setProperty(String key, String value) {
        AppsFlyerProperties.getInstance().set(key, value);
    }

    public static String getProperty(String key) {
        return AppsFlyerProperties.getInstance().getString(key);
    }

    public static void setAppUserId(String id) {
        setProperty(AppsFlyerProperties.APP_USER_ID, id);
    }

    public static void setUserEmail(String email) {
        setProperty(AppsFlyerProperties.USER_EMAIL, email);
    }

    public static void setUserEmails(String... emails) {
        AppsFlyerProperties.getInstance().set(AppsFlyerProperties.USER_EMAILS, emails);
    }

    public static void setUseHTTPFalback(boolean isUseHttp) {
        setProperty(AppsFlyerProperties.USE_HTTP_FALLBACK, Boolean.toString(isUseHttp));
    }

    public static void setCollectAndroidID(boolean isCollect) {
        setProperty(AppsFlyerProperties.COLLECT_ANDROID_ID, Boolean.toString(isCollect));
    }

    public static void setCollectMACAddress(boolean isCollect) {
        setProperty(AppsFlyerProperties.COLLECT_MAC, Boolean.toString(isCollect));
    }

    public static void setCollectIMEI(boolean isCollect) {
        setProperty(AppsFlyerProperties.COLLECT_IMEI, Boolean.toString(isCollect));
    }

    public static void setAppsFlyerKey(String key) {
        setProperty(AppsFlyerProperties.AF_KEY, key);
        LogMessages.setDevKey(key);
    }

    public static String getAppUserId() {
        return getProperty(AppsFlyerProperties.APP_USER_ID);
    }

    public static void setAppId(String id) {
        setProperty(AppsFlyerProperties.APP_ID, id);
    }

    public static String getAppId() {
        return getProperty(AppsFlyerProperties.APP_ID);
    }

    public static void setExtension(String extension) {
        AppsFlyerProperties.getInstance().set(AppsFlyerProperties.EXTENSION, extension);
    }

    public static void setIsUpdate(boolean isUpdate) {
        AppsFlyerProperties.getInstance().set(AppsFlyerProperties.IS_UPDATE, isUpdate);
    }

    public static void setCurrencyCode(String currencyCode) {
        AppsFlyerProperties.getInstance().set(AppsFlyerProperties.CURRENCY_CODE, currencyCode);
    }

    public static void sendTracking(Context context) {
        sendTracking(context, null);
        if (shouldLog(context)) {
            Log.i(LOG_TAG, LogMessages.START_LOG_MESSAGE + context.getPackageName());
        }
    }

    public static void trackEvent(Context context, String eventName, Map<String, Object> eventValues) {
        if (eventValues == null) {
            eventValues = new HashMap<>();
        }
        JSONObject jsonObject = new JSONObject(eventValues);
        String referrer = AppsFlyerProperties.getInstance().getReferrer(context);
        runInBackground(context, null, eventName, jsonObject.toString(), referrer == null ? "" : referrer, true);
    }

    private static void monitor(Context context, String eventIdentifier, String message, String value) {
        if (AppsFlyerProperties.getInstance().getBoolean(AppsFlyerProperties.IS_MONITOR, false)) {
            Intent localIntent = new Intent(MonitorMessages.BROADCAST_ACTION);
            localIntent.setPackage("com.appsflyer.nightvision");
            localIntent.putExtra("message", message);
            localIntent.putExtra(MonitorMessages.VALUE, value);
            localIntent.putExtra(MonitorMessages.PACKAGE, ServerProtocol.DIALOG_RETURN_SCOPES_TRUE);
            localIntent.putExtra(MonitorMessages.PROCESS_ID, new Integer(Process.myPid()));
            localIntent.putExtra(MonitorMessages.EVENT_IDENTIFIER, eventIdentifier);
            localIntent.putExtra("sdk", "2.3.1.17");
            context.sendBroadcast(localIntent);
        }
    }

    public static void setDeviceTrackingDisabled(boolean isDisabled) {
        AppsFlyerProperties.getInstance().set(AppsFlyerProperties.DEVICE_TRACKING_DISABLED, isDisabled);
    }

    @Deprecated
    public static void sendTracking(Context context, String appsFlyerKey) {
        sendTrackingWithEvent(context, appsFlyerKey, null, null);
    }

    public static void sendTrackingWithEvent(Context context, String eventName, String eventValue) {
        sendTrackingWithEvent(context, null, eventName, eventValue);
    }

    public static Map<String, String> getConversionData(Context context) throws AttributionIDNotReady {
        SharedPreferences sharedPreferences = context.getSharedPreferences(AF_SHARED_PREF, 0);
        String referrer = AppsFlyerProperties.getInstance().getReferrer(context);
        if (referrer != null && referrer.length() > 0 && referrer.contains("af_tranid")) {
            return referrerStringToMap(referrer, context);
        }
        String attributionString = sharedPreferences.getString(ATTRIBUTION_ID_PREF, null);
        if (attributionString != null && attributionString.length() > 0) {
            return attributionStringToMap(attributionString);
        }
        throw new AttributionIDNotReady();
    }

    public static void registerConversionListener(Context context, AppsFlyerConversionListener conversionDataListener2) {
        if (conversionDataListener2 != null) {
            conversionDataListener = conversionDataListener2;
        }
    }

    @Deprecated
    public static void getConversionData(Context context, final ConversionDataListener conversionDataListener2) {
        registerConversionListener(context, new AppsFlyerConversionListener() { // from class: com.appsflyer.AppsFlyerLib.1
            @Override // com.appsflyer.AppsFlyerConversionListener
            public void onInstallConversionDataLoaded(Map<String, String> conversionData) {
                conversionDataListener2.onConversionDataLoaded(conversionData);
            }

            @Override // com.appsflyer.AppsFlyerConversionListener
            public void onInstallConversionFailure(String errorMessage) {
                conversionDataListener2.onConversionFailure(errorMessage);
            }

            @Override // com.appsflyer.AppsFlyerConversionListener
            public void onAppOpenAttribution(Map<String, String> attributionData) {
            }

            @Override // com.appsflyer.AppsFlyerConversionListener
            public void onAttributionFailure(String errorMessage) {
            }
        });
    }

    private static Map<String, String> referrerStringToMap(String referrer, Context context) {
        boolean didFindPrt = false;
        Map<String, String> conversionData = new HashMap<>();
        int separator = referrer.indexOf(38);
        if (separator >= 0 && referrer.length() > separator + 1) {
            String[] params = referrer.split("\\&");
            for (String param : params) {
                String[] keyAndValue = param.split("=");
                String value = keyAndValue.length > 1 ? keyAndValue[1] : "";
                String name = keyAndValue[0];
                if (name.equals("c")) {
                    name = "campaign";
                } else if (name.equals(MonitorMessages.PROCESS_ID)) {
                    name = "media_source";
                } else if (name.equals("af_prt")) {
                    didFindPrt = true;
                    conversionData.put(name, value);
                    name = "agency";
                }
                conversionData.put(name, value);
            }
            try {
                if (!conversionData.containsKey("install_time")) {
                    PackageInfo packageInfo = context.getPackageManager().getPackageInfo(context.getPackageName(), 0);
                    long firstInstallTime = packageInfo.firstInstallTime;
                    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss");
                    conversionData.put("install_time", dateFormat.format(new Date(firstInstallTime)));
                }
            } catch (Exception e) {
                Log.w(LOG_TAG, "Could not fetch install time");
            }
            if (!conversionData.containsKey("af_status")) {
                conversionData.put("af_status", "Non-organic");
            }
        }
        if (didFindPrt) {
            conversionData.remove("media_source");
        }
        return conversionData;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static Map<String, String> attributionStringToMap(String inputString) {
        Map<String, String> conversionData = new HashMap<>();
        try {
            JSONObject jsonObject = new JSONObject(inputString);
            Iterator<String> itKeys = jsonObject.keys();
            while (itKeys.hasNext()) {
                String key = itKeys.next();
                if (!IGNORABLE_KEYS.contains(key)) {
                    conversionData.put(key, jsonObject.getString(key));
                }
            }
            return conversionData;
        } catch (JSONException e) {
            Log.w(LOG_TAG, e);
            return null;
        }
    }

    @Deprecated
    public static void sendTrackingWithEvent(Context context, String appsFlyerKey, String eventName, String eventValue) {
        if (eventName != null && eventValue != null && eventValue.matches("-?\\d+(\\.\\d+)?")) {
            Log.i(LOG_TAG, "AppsFLyer: numeric value '" + eventValue + "' for event '" + eventName + "' will be categorized as a revenue event.");
        }
        String referrer = AppsFlyerProperties.getInstance().getReferrer(context);
        runInBackground(context, appsFlyerKey, eventName, eventValue, referrer == null ? "" : referrer, false);
    }

    private static void runInBackground(Context context, String appsFlyerKey, String eventName, String eventValue, String referrer, boolean isNewAPI) {
        ScheduledExecutorService scheduler = Executors.newSingleThreadScheduledExecutor();
        scheduler.schedule(new DataCollector(context, appsFlyerKey, eventName, eventValue, referrer, isNewAPI, scheduler), 5L, TimeUnit.MILLISECONDS);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static String getEventTag(Map<String, String> params) {
        String timestamp = params.get(ServerParameters.TIMESTAMP);
        return (timestamp == null || timestamp.length() < 5) ? LOG_TAG : "AppsFlyer_1.17-" + timestamp.substring(4);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void sendTrackingWithEvent(Context context, String appsFlyerKey, String eventName, String eventValue, String referrer, boolean isUseNewAPI) {
        String deeplinkAttribute;
        boolean isLaunchEvent = eventName == null;
        Map<String, String> params = new HashMap<>();
        params.put(ServerParameters.TIMESTAMP, Long.toString(new Date().getTime()));
        String logTag = getEventTag(params);
        try {
            if (shouldLog(context)) {
                debugAction(PREPARE_DATA_ACTION, "", context);
                Log.i(logTag, LogMessages.EVENT_CREATED_WITH_NAME + (isLaunchEvent ? "Launch" : eventName));
                debugAction("********* sendTrackingWithEvent: ", isLaunchEvent ? "Launch" : eventName, context);
            }
            monitor(context, logTag, MonitorMessages.EVENT_CREATED_WITH_NAME, isLaunchEvent ? "Launch" : eventName);
            CacheManager.getInstance().init(context);
            try {
                List<String> requestedPermissions = Arrays.asList(context.getPackageManager().getPackageInfo(context.getPackageName(), 4096).requestedPermissions);
                if (!requestedPermissions.contains("android.permission.INTERNET")) {
                    Log.w(LOG_TAG, LogMessages.PERMISSION_INTERNET_MISSING);
                    monitor(context, null, MonitorMessages.PERMISSION_INTERNET_MISSING, null);
                }
                if (!requestedPermissions.contains("android.permission.ACCESS_NETWORK_STATE")) {
                    Log.w(LOG_TAG, LogMessages.PERMISSION_ACCESS_NETWORK_MISSING);
                }
                if (!requestedPermissions.contains("android.permission.ACCESS_WIFI_STATE")) {
                    Log.w(LOG_TAG, LogMessages.PERMISSION_ACCESS_WIFI_MISSING);
                }
            } catch (Exception e) {
            }
            StringBuilder urlString = new StringBuilder();
            urlString.append(isUseNewAPI ? EVENTS_TRACKING_URL : APPS_TRACKING_URL).append(context.getPackageName());
            if (isUseNewAPI) {
                params.put("af_events_api", "1");
            }
            params.put("brand", Build.BRAND);
            params.put("device", Build.DEVICE);
            params.put("product", Build.PRODUCT);
            params.put("sdk", Integer.toString(Build.VERSION.SDK_INT));
            params.put("model", Build.MODEL);
            params.put("deviceType", Build.TYPE);
            String sdkExtension = AppsFlyerProperties.getInstance().getString(AppsFlyerProperties.EXTENSION);
            if (sdkExtension != null && sdkExtension.length() > 0) {
                params.put(AppsFlyerProperties.EXTENSION, sdkExtension);
            }
            String currentChannel = getConfiguredChannel(context);
            String originalChannel = getCachedChannel(context, currentChannel);
            if (originalChannel != null) {
                params.put("channel", originalChannel);
            }
            if ((originalChannel != null && !originalChannel.equals(currentChannel)) || (originalChannel == null && currentChannel != null)) {
                params.put(ServerParameters.LATEST_CHANNEL_SERVER_PARAM, currentChannel);
            }
            String installStore = getCachedStore(context);
            if (installStore != null) {
                params.put(ServerParameters.INSTALL_STORE, installStore.toLowerCase());
            }
            String preInstallName = getPreInstallName(context);
            if (preInstallName != null) {
                params.put(ServerParameters.PRE_INSTALL_NAME, preInstallName.toLowerCase());
            }
            String currentStore = getCurrentStore(context);
            if (currentStore != null) {
                params.put(ServerParameters.CURRENT_STORE, currentStore.toLowerCase());
            }
            String afKEy = appsFlyerKey;
            if (afKEy == null || afKEy.length() == 0) {
                afKEy = getProperty(AppsFlyerProperties.AF_KEY);
            }
            if (afKEy != null && afKEy.length() > 0) {
                params.put(ServerParameters.AF_DEV_KEY, afKEy);
                if (afKEy.length() > 8) {
                    params.put("dkh", afKEy.substring(0, 8));
                }
                String appUserId = getAppUserId();
                if (appUserId != null) {
                    params.put("appUserId", appUserId);
                }
                String[] userEmails = AppsFlyerProperties.getInstance().getStringArray(AppsFlyerProperties.USER_EMAILS);
                if (userEmails != null) {
                    StringBuilder emailsSH1AsString = new StringBuilder();
                    for (String email : userEmails) {
                        if (emailsSH1AsString.length() > 1) {
                            emailsSH1AsString.append(',');
                        }
                        emailsSH1AsString.append(HashUtils.toSHA1(email));
                    }
                    params.put("sha1_el_arr", emailsSH1AsString.toString());
                } else {
                    String userEmail = getProperty(AppsFlyerProperties.USER_EMAIL);
                    if (userEmail != null) {
                        params.put("sha1_el", HashUtils.toSHA1(userEmail));
                    }
                }
                if (eventName != null) {
                    params.put(ServerParameters.EVENT_NAME, eventName);
                    if (eventValue != null) {
                        params.put(ServerParameters.EVENT_VALUE, eventValue);
                    }
                }
                if (getProperty(AppsFlyerProperties.APP_ID) != null) {
                    params.put(AppsFlyerProperties.APP_ID, getProperty(AppsFlyerProperties.APP_ID));
                }
                String currencyCode = getProperty(AppsFlyerProperties.CURRENCY_CODE);
                if (currencyCode != null) {
                    if (currencyCode.length() != 3) {
                        Log.w(LOG_TAG, "WARNING:currency code should be 3 characters!!! '" + currencyCode + "' is not a legal value.");
                    }
                    params.put("currency", currencyCode);
                }
                String isUpdate = getProperty(AppsFlyerProperties.IS_UPDATE);
                if (isUpdate != null) {
                    params.put("isUpdate", isUpdate);
                }
                boolean isPreInstall = isPreInstalledApp(context);
                params.put("af_preinstalled", Boolean.toString(isPreInstall));
                String facebookAttributeId = getAttributionId(context.getContentResolver());
                if (facebookAttributeId != null) {
                    params.put("fb", facebookAttributeId);
                }
                addDeviceTracking(context, params);
                try {
                    String uid = Installation.id(context);
                    if (uid != null) {
                        params.put(ServerParameters.AF_USER_ID, uid);
                    }
                } catch (Exception e2) {
                    Log.i(LOG_TAG, ERROR_PREFIX + ERROR_PREFIX + "could not get uid " + e2.getMessage());
                }
                try {
                    params.put("lang", Locale.getDefault().getDisplayLanguage());
                } catch (Exception e3) {
                }
                try {
                    params.put("lang_code", Locale.getDefault().getLanguage());
                } catch (Exception e4) {
                }
                try {
                    params.put("country", Locale.getDefault().getCountry());
                } catch (Exception e5) {
                }
                try {
                    TelephonyManager manager = (TelephonyManager) context.getSystemService("phone");
                    params.put("operator", manager.getSimOperatorName());
                    params.put("carrier", manager.getNetworkOperatorName());
                } catch (Exception e6) {
                }
                try {
                    params.put("network", getNetwork(context));
                } catch (Throwable e7) {
                    Log.i(LOG_TAG, "checking network error " + e7.getMessage());
                }
                addAdvertiserIDData(context, params);
                SimpleDateFormat dateFormat = new SimpleDateFormat(INSTALL_UPDATE_DATE_FORMAT);
                if (Build.VERSION.SDK_INT >= 9) {
                    try {
                        long installed = context.getPackageManager().getPackageInfo(context.getPackageName(), 0).firstInstallTime;
                        params.put("installDate", dateFormat.format(new Date(installed)));
                    } catch (Exception e8) {
                    }
                }
                try {
                    PackageInfo packageInfo = context.getPackageManager().getPackageInfo(context.getPackageName(), 0);
                    params.put("app_version_code", Integer.toString(packageInfo.versionCode));
                    params.put("app_version_name", packageInfo.versionName);
                    long firstInstallTime = packageInfo.firstInstallTime;
                    long lastUpdateTime = packageInfo.lastUpdateTime;
                    params.put("date1", dateFormat.format(new Date(firstInstallTime)));
                    params.put("date2", dateFormat.format(new Date(lastUpdateTime)));
                    String firstInstallDate = getFirstInstallDate(dateFormat, context);
                    params.put("firstLaunchDate", firstInstallDate);
                } catch (PackageManager.NameNotFoundException e9) {
                } catch (NoSuchFieldError e10) {
                }
                if (referrer.length() > 0) {
                    params.put(REFERRER_PREF, referrer);
                }
                SharedPreferences sharedPreferences = context.getSharedPreferences(AF_SHARED_PREF, 0);
                String attributionString = sharedPreferences.getString(ATTRIBUTION_ID_PREF, null);
                if (attributionString != null && attributionString.length() > 0) {
                    params.put("installAttribution", attributionString);
                }
                if (isLaunchEvent && (context instanceof Activity)) {
                    Intent intent = ((Activity) context).getIntent();
                    String action = intent.getAction();
                    if (action == "android.intent.action.VIEW") {
                        Uri uri = intent.getData();
                        if (uri.getQueryParameter("af_deeplink") != null) {
                            params.put("af_deeplink_launch", ServerProtocol.DIALOG_RETURN_SCOPES_TRUE);
                            Map<String, String> attributionMap = referrerStringToMap(uri.getQuery().toString(), context);
                            if (uri.getPath() != null) {
                                attributionMap.put("path", uri.getPath());
                            }
                            if (uri.getScheme() != null) {
                                attributionMap.put("scheme", uri.getScheme());
                            }
                            String json = new JSONObject(attributionMap).toString();
                            params.put(ServerParameters.DEEP_LINK_ATTRIBUTE, json);
                            SharedPreferences.Editor editor = sharedPreferences.edit();
                            editor.putString(DEEPLINK_ATTR_PREF, json);
                            editor.commit();
                            if (conversionDataListener != null) {
                                conversionDataListener.onAppOpenAttribution(attributionMap);
                            }
                        } else {
                            ScheduledExecutorService scheduler = Executors.newSingleThreadScheduledExecutor();
                            String afDevKey = getProperty(AppsFlyerProperties.AF_KEY);
                            scheduler.schedule(new ReAttributionIdFetcher(context.getApplicationContext(), afDevKey, scheduler), 100L, TimeUnit.MILLISECONDS);
                        }
                        System.out.println("AppsFlyerLib.sendTrackingWithEvent");
                    }
                } else if (!isLaunchEvent && (deeplinkAttribute = sharedPreferences.getString(DEEPLINK_ATTR_PREF, null)) != null) {
                    params.put(ServerParameters.DEEP_LINK_ATTRIBUTE, deeplinkAttribute);
                }
                new SendToServerRunnable(urlString.toString(), params, context.getApplicationContext(), isLaunchEvent).run();
                return;
            }
            Log.e(logTag, LogMessages.DEV_KEY_MISSING);
            monitor(context, logTag, MonitorMessages.DEV_KEY_MISSING, null);
            Log.e(logTag, "AppsFlyer will not track this event.");
        } catch (Throwable e11) {
            Log.e(logTag, e11.getLocalizedMessage(), e11);
        }
    }

    private static void addDeviceTracking(Context context, Map<String, String> params) {
        boolean deviceTrackingDisabled = AppsFlyerProperties.getInstance().getBoolean(AppsFlyerProperties.DEVICE_TRACKING_DISABLED, false);
        if (deviceTrackingDisabled) {
            params.put(AppsFlyerProperties.DEVICE_TRACKING_DISABLED, ServerProtocol.DIALOG_RETURN_SCOPES_TRUE);
            return;
        }
        SharedPreferences sharedPreferences = context.getSharedPreferences(AF_SHARED_PREF, 0);
        boolean collectIMEI = AppsFlyerProperties.getInstance().getBoolean(AppsFlyerProperties.COLLECT_IMEI, true);
        String imeiCachedString = sharedPreferences.getString(IMEI_CACHED_PREF, null);
        if (collectIMEI) {
            try {
                TelephonyManager manager = (TelephonyManager) context.getSystemService("phone");
                String imei = (String) manager.getClass().getMethod("getDeviceId", new Class[0]).invoke(manager, new Object[0]);
                if (imei == null) {
                    imei = imeiCachedString;
                } else if (imeiCachedString == null) {
                    SharedPreferences.Editor editor = sharedPreferences.edit();
                    editor.putString(IMEI_CACHED_PREF, imei);
                    if (Build.VERSION.SDK_INT >= 9) {
                        editor.apply();
                    } else {
                        editor.commit();
                    }
                }
                if (imei != null) {
                    params.put("imei", imei);
                }
            } catch (Exception e) {
                Log.i(LOG_TAG, "WARNING:READ_PHONE_STATE is missing");
            }
        }
        boolean collectAndroidId = AppsFlyerProperties.getInstance().getBoolean(AppsFlyerProperties.COLLECT_ANDROID_ID, true);
        String androidIdCachedString = sharedPreferences.getString(ANDROID_ID_CACHED_PREF, null);
        if (collectAndroidId) {
            try {
                String androidId = Settings.Secure.getString(context.getContentResolver(), "android_id");
                if (androidId == null) {
                    androidId = androidIdCachedString;
                } else {
                    SharedPreferences.Editor editor2 = sharedPreferences.edit();
                    editor2.putString(ANDROID_ID_CACHED_PREF, androidId);
                    if (Build.VERSION.SDK_INT >= 9) {
                        editor2.apply();
                    } else {
                        editor2.commit();
                    }
                }
                if (androidId != null) {
                    params.put("android_id", androidId);
                }
            } catch (Exception e2) {
            }
        }
    }

    private static boolean isAppsFlyerFirstLaunch(Context context) {
        SharedPreferences sharedPreferences = context.getSharedPreferences(AF_SHARED_PREF, 0);
        return !sharedPreferences.contains("appsFlyerCount");
    }

    private static String getCachedStore(Context context) {
        SharedPreferences sharedPreferences = context.getSharedPreferences(AF_SHARED_PREF, 0);
        if (sharedPreferences.contains(INSTALL_STORE_PREF)) {
            return sharedPreferences.getString(INSTALL_STORE_PREF, null);
        }
        boolean isFirstLaunch = isAppsFlyerFirstLaunch(context);
        SharedPreferences.Editor editor = sharedPreferences.edit();
        String store = isFirstLaunch ? getCurrentStore(context) : null;
        editor.putString(INSTALL_STORE_PREF, store);
        editor.commit();
        return store;
    }

    /* JADX WARN: Unsupported multi-entry loop pattern (BACK_EDGE: B:16:0x0034 -> B:17:0x0020). Please report as a decompilation issue!!! */
    private static String getCurrentStore(Context context) {
        String string;
        Object storeObj;
        try {
            ApplicationInfo applicationInfo = context.getPackageManager().getApplicationInfo(context.getPackageName(), 128);
            Bundle bundle = applicationInfo.metaData;
            if (bundle != null && (storeObj = bundle.get("AF_STORE")) != null) {
                string = storeObj instanceof String ? (String) storeObj : storeObj.toString();
            } else {
                string = null;
            }
        } catch (Exception e) {
            if (shouldLog(context)) {
                Log.i(LOG_TAG, "Could not find AF_STORE value in the manifest", e);
            }
        }
        return string;
    }

    private static String getPreInstallName(Context context) {
        Object storeObj;
        SharedPreferences sharedPreferences = context.getSharedPreferences(AF_SHARED_PREF, 0);
        if (sharedPreferences.contains(PRE_INSTALL_PREF)) {
            return sharedPreferences.getString(PRE_INSTALL_PREF, null);
        }
        boolean isFirstLaunch = isAppsFlyerFirstLaunch(context);
        SharedPreferences.Editor editor = sharedPreferences.edit();
        String preInstallProviderName = null;
        if (isFirstLaunch) {
            try {
                ApplicationInfo applicationInfo = context.getPackageManager().getApplicationInfo(context.getPackageName(), 128);
                Bundle bundle = applicationInfo.metaData;
                if (bundle != null && (storeObj = bundle.get("AF_PRE_INSTALL_NAME")) != null) {
                    preInstallProviderName = storeObj instanceof String ? (String) storeObj : storeObj.toString();
                }
            } catch (Exception e) {
                if (shouldLog(context)) {
                    Log.i(LOG_TAG, "Could not find AF_PRE_INSTALL_NAME value in the manifest", e);
                }
            }
        }
        editor.putString(PRE_INSTALL_PREF, preInstallProviderName);
        editor.commit();
        return preInstallProviderName;
    }

    private static void checkCache(Context context) {
        if (!isDuringCheckCache && System.currentTimeMillis() - lastCacheCheck >= 15000 && cacheScheduler == null) {
            cacheScheduler = Executors.newSingleThreadScheduledExecutor();
            cacheScheduler.schedule(new CachedRequestSender(context), 1L, TimeUnit.SECONDS);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static String getConfiguredChannel(Context context) {
        Object channelObj;
        String channel = AppsFlyerProperties.getInstance().getString("channel");
        if (channel == null) {
            try {
                ApplicationInfo applicationInfo = context.getPackageManager().getApplicationInfo(context.getPackageName(), 128);
                Bundle bundle = applicationInfo.metaData;
                if (bundle != null && (channelObj = bundle.get("CHANNEL")) != null) {
                    channel = channelObj instanceof String ? (String) channelObj : channelObj.toString();
                }
            } catch (Exception e) {
                Log.i(LOG_TAG, "Could not load CHANNEL value", e);
            }
        }
        return channel;
    }

    public static boolean isPreInstalledApp(Context context) {
        try {
            ApplicationInfo applicationInfo = context.getPackageManager().getApplicationInfo(context.getPackageName(), 0);
            return (applicationInfo.flags & 1) != 0;
        } catch (PackageManager.NameNotFoundException e) {
            Log.e(LOG_TAG, "Could not check if app is pre installed", e);
            return false;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static String getCachedChannel(Context context, String currentChannel) throws PackageManager.NameNotFoundException {
        SharedPreferences sharedPreferences = context.getSharedPreferences(AF_SHARED_PREF, 0);
        if (sharedPreferences.contains(CACHED_CHANNEL_PREF)) {
            return sharedPreferences.getString(CACHED_CHANNEL_PREF, null);
        }
        SharedPreferences.Editor editor = sharedPreferences.edit();
        editor.putString(CACHED_CHANNEL_PREF, currentChannel);
        editor.commit();
        return currentChannel;
    }

    private static String getFirstInstallDate(SimpleDateFormat dateFormat, Context context) {
        SharedPreferences sharedPreferences = context.getSharedPreferences(AF_SHARED_PREF, 0);
        String firstLaunchDate = sharedPreferences.getString(FIRST_INSTALL_PREF, null);
        if (firstLaunchDate == null) {
            if (isAppsFlyerFirstLaunch(context)) {
                if (shouldLog(context)) {
                    Log.d(LOG_TAG, "AppsFlyer: first launch detected");
                }
                firstLaunchDate = dateFormat.format(new Date());
            } else {
                firstLaunchDate = "";
            }
            SharedPreferences.Editor editor = sharedPreferences.edit();
            editor.putString(FIRST_INSTALL_PREF, firstLaunchDate);
            editor.commit();
        }
        if (shouldLog(context)) {
            Log.i(LOG_TAG, "AppsFlyer: first launch date: " + firstLaunchDate);
        }
        return firstLaunchDate;
    }

    private static void addAdvertiserIDData(Context context, Map<String, String> params) {
        try {
            Class.forName("com.google.android.gms.ads.identifier.AdvertisingIdClient");
            AdvertisingIdClient.Info adInfo = AdvertisingIdClient.getAdvertisingIdInfo(context);
            String advertiserId = adInfo.getId();
            params.put(ServerParameters.ADVERTISING_ID_PARAM, advertiserId);
            String advertiserIdEnabled = Boolean.toString(!adInfo.isLimitAdTrackingEnabled());
            params.put(ServerParameters.ADVERTISING_ID_ENABLED_PARAM, advertiserIdEnabled);
            AppsFlyerProperties.getInstance().set(ServerParameters.ADVERTISING_ID_PARAM, advertiserId);
            AppsFlyerProperties.getInstance().set(ServerParameters.ADVERTISING_ID_ENABLED_PARAM, advertiserIdEnabled);
        } catch (ClassNotFoundException e) {
            if (shouldLog(context)) {
                Log.i(LOG_TAG, "WARNING:Google Play services SDK jar is missing.");
            }
        } catch (Exception e2) {
            String advertiserId2 = AppsFlyerProperties.getInstance().getString(ServerParameters.ADVERTISING_ID_PARAM);
            if (advertiserId2 != null) {
                params.put(ServerParameters.ADVERTISING_ID_PARAM, advertiserId2);
            }
            String advertiserIdEnabled2 = AppsFlyerProperties.getInstance().getString(ServerParameters.ADVERTISING_ID_ENABLED_PARAM);
            if (advertiserIdEnabled2 != null) {
                params.put(ServerParameters.ADVERTISING_ID_ENABLED_PARAM, advertiserIdEnabled2);
            }
            if (e2.getLocalizedMessage() != null) {
                Log.i(LOG_TAG, e2.getLocalizedMessage());
            } else {
                Log.i(LOG_TAG, e2.toString());
            }
            debugAction("Could not fetch advertiser id: ", e2.getLocalizedMessage(), context);
        }
    }

    public static String getAttributionId(ContentResolver contentResolver) {
        String[] projection = {ATTRIBUTION_ID_COLUMN_NAME};
        Cursor cursor = contentResolver.query(ATTRIBUTION_ID_CONTENT_URI, projection, null, null, null);
        String attributionId = null;
        try {
            if (cursor != null) {
                try {
                    if (cursor.moveToFirst()) {
                        attributionId = cursor.getString(cursor.getColumnIndex(ATTRIBUTION_ID_COLUMN_NAME));
                        if (cursor != null) {
                            try {
                                cursor.close();
                            } catch (Exception e) {
                            }
                        }
                        return attributionId;
                    }
                } catch (Exception e2) {
                    Log.w(LOG_TAG, "Could not collect cursor attribution", e2);
                    if (cursor != null) {
                        try {
                            cursor.close();
                        } catch (Exception e3) {
                        }
                    }
                }
            }
            if (cursor == null) {
                return null;
            }
            try {
                cursor.close();
                return null;
            } catch (Exception e4) {
                return null;
            }
        } catch (Throwable th) {
            if (cursor != null) {
                try {
                    cursor.close();
                } catch (Exception e5) {
                }
            }
            throw th;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static int getCounter(Context context, boolean isIncrease) {
        SharedPreferences sharedPreferences = context.getSharedPreferences(AF_SHARED_PREF, 0);
        int counter = sharedPreferences.getInt("appsFlyerCount", 0);
        if (isIncrease) {
            int counter2 = counter + 1;
            SharedPreferences.Editor editor = sharedPreferences.edit();
            editor.putInt("appsFlyerCount", counter2);
            editor.commit();
            return counter2;
        }
        return counter;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static int getIAECounter(Context context, boolean isIncrease) {
        SharedPreferences sharedPreferences = context.getSharedPreferences(AF_SHARED_PREF, 0);
        int counter = sharedPreferences.getInt("appsFlyerCount", 0);
        if (isIncrease) {
            int counter2 = counter + 1;
            SharedPreferences.Editor editor = sharedPreferences.edit();
            editor.putInt("appsFlyerCount", counter2);
            editor.commit();
            return counter2;
        }
        return counter;
    }

    private static String getNetwork(Context context) {
        ConnectivityManager connectivityManager = (ConnectivityManager) context.getSystemService("connectivity");
        NetworkInfo wifi = connectivityManager.getNetworkInfo(1);
        if (wifi.isConnectedOrConnecting()) {
            return "WIFI";
        }
        NetworkInfo mobile = connectivityManager.getNetworkInfo(0);
        if (mobile != null && mobile.isConnectedOrConnecting()) {
            return "MOBILE";
        }
        return "unkown";
    }

    public static String getAppsFlyerUID(Context context) {
        return Installation.id(context);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void sendRequestToServer(String urlString, String postDataString, String afDevKey, WeakReference<Context> ctxReference, String cacheKey, String eventLogTag, boolean shouldRequestConversion) throws IOException {
        URL url = new URL(urlString);
        if (shouldLog(ctxReference.get())) {
            Log.i(eventLogTag, "url: " + url.toString());
        }
        debugAction(CALL_SERVER_ACTION, "\n" + url.toString() + "\nPOST:" + postDataString, ctxReference.get());
        if (shouldLog(ctxReference.get())) {
            LogMessages.logMessageMaskKey(LogMessages.EVENT_DATA + postDataString);
        }
        monitor(ctxReference.get(), eventLogTag, MonitorMessages.EVENT_DATA, postDataString);
        if (shouldRequestConversion) {
            AppsFlyerProperties.getInstance().setLaunchCollectedReferrer();
        }
        try {
            callServer(url, postDataString, afDevKey, ctxReference, cacheKey, eventLogTag, shouldRequestConversion);
        } catch (IOException e) {
            boolean useHttpFallback = AppsFlyerProperties.getInstance().getBoolean(AppsFlyerProperties.USE_HTTP_FALLBACK, false);
            if (useHttpFallback) {
                debugAction("https failed: " + e.getLocalizedMessage(), "", ctxReference.get());
                callServer(new URL(urlString.replace("https:", "http:")), postDataString, afDevKey, ctxReference, cacheKey, eventLogTag, shouldRequestConversion);
            } else {
                Log.i(eventLogTag, LogMessages.SERVER_CALL_FAILRED + e.getLocalizedMessage());
                monitor(ctxReference.get(), eventLogTag, MonitorMessages.ERROR, e.getLocalizedMessage());
            }
        }
    }

    private static void callServer(URL url, String postData, String appsFlyerDevKey, WeakReference<Context> ctxReference, String cacheKey, String eventLogTag, boolean shouldRequestConvesrion) throws IOException {
        Context context = ctxReference.get();
        HttpURLConnection connection = null;
        try {
            HttpURLConnection connection2 = (HttpURLConnection) url.openConnection();
            connection2.setRequestMethod("POST");
            int contentLength = postData.getBytes().length;
            connection2.setRequestProperty("Content-Length", contentLength + "");
            connection2.setRequestProperty("Connection", "close");
            connection2.setConnectTimeout(AndroidHelper.EXITGAME_DIALOG_SHOW);
            connection2.setDoOutput(true);
            OutputStreamWriter out = null;
            try {
                OutputStreamWriter out2 = new OutputStreamWriter(connection2.getOutputStream());
                try {
                    out2.write(postData);
                    if (out2 != null) {
                        out2.close();
                    }
                    int statusCode = connection2.getResponseCode();
                    if (shouldLog(context)) {
                        Log.i(eventLogTag, LogMessages.SERVER_RESPONSE_CODE + statusCode);
                    }
                    monitor(context, eventLogTag, MonitorMessages.SERVER_RESPONSE_CODE, Integer.toString(statusCode));
                    debugAction(SERVER_RESPONDED_ACTION, Integer.toString(statusCode), context);
                    SharedPreferences sharedPreferences = context.getSharedPreferences(AF_SHARED_PREF, 0);
                    if (statusCode == 200) {
                        if (cacheKey != null) {
                            CacheManager.getInstance().deleteRequest(cacheKey, context);
                        }
                        if (ctxReference.get() != null && cacheKey == null) {
                            SharedPreferences.Editor editor = sharedPreferences.edit();
                            editor.putString(SENT_SUCCESSFULLY_PREF, ServerProtocol.DIALOG_RETURN_SCOPES_TRUE);
                            editor.commit();
                            checkCache(context);
                        }
                    }
                    if (sharedPreferences.getString(ATTRIBUTION_ID_PREF, null) == null && appsFlyerDevKey != null && shouldRequestConvesrion) {
                        ScheduledExecutorService scheduler = Executors.newSingleThreadScheduledExecutor();
                        scheduler.schedule(new InstallAttributionIdFetcher(context.getApplicationContext(), appsFlyerDevKey, scheduler), 10L, TimeUnit.MILLISECONDS);
                    } else if (appsFlyerDevKey == null) {
                        Log.w(eventLogTag, "AppsFlyer dev key is missing.");
                    } else if (shouldRequestConvesrion && conversionDataListener != null && sharedPreferences.getString(ATTRIBUTION_ID_PREF, null) != null && getCounter(context, false) > 1) {
                        try {
                            Map<String, String> conversionData = getConversionData(context);
                            if (conversionData != null) {
                                conversionDataListener.onInstallConversionDataLoaded(conversionData);
                            }
                        } catch (AttributionIDNotReady e) {
                        }
                    }
                    if (connection2 != null) {
                        connection2.disconnect();
                    }
                } catch (Throwable th) {
                    th = th;
                    out = out2;
                    if (out != null) {
                        out.close();
                    }
                    throw th;
                }
            } catch (Throwable th2) {
                th = th2;
            }
        } catch (Throwable th3) {
            if (0 != 0) {
                connection.disconnect();
            }
            throw th3;
        }
    }

    private static class DataCollector implements Runnable {
        private String appsFlyerKey;
        private Context context;
        private String eventName;
        private String eventValue;
        private ExecutorService executor;
        private boolean isNewAPI;
        private String referrer;

        private DataCollector(Context context, String appsFlyerKey, String eventName, String eventValue, String referrer, boolean useNewAPI, ExecutorService executorService) {
            this.context = context;
            this.appsFlyerKey = appsFlyerKey;
            this.eventName = eventName;
            this.eventValue = eventValue;
            this.referrer = referrer;
            this.isNewAPI = useNewAPI;
            this.executor = executorService;
        }

        @Override // java.lang.Runnable
        public void run() {
            AppsFlyerLib.sendTrackingWithEvent(this.context, this.appsFlyerKey, this.eventName, this.eventValue, this.referrer, this.isNewAPI);
            this.executor.shutdown();
        }
    }

    private static class SendToServerRunnable implements Runnable {
        private WeakReference<Context> ctxReference;
        boolean isLaunch;
        Map<String, String> params;
        private String urlString;

        private SendToServerRunnable(String urlString, Map<String, String> params, Context ctx, boolean isLaunch) {
            this.ctxReference = null;
            this.urlString = urlString;
            this.params = params;
            this.ctxReference = new WeakReference<>(ctx);
            this.isLaunch = isLaunch;
        }

        @Override // java.lang.Runnable
        public void run() {
            String eventLogTag = AppsFlyerLib.getEventTag(this.params);
            try {
                Context context = this.ctxReference.get();
                boolean sentSuccessfully = false;
                if (context != null) {
                    String referrer = AppsFlyerProperties.getInstance().getReferrer(context);
                    if (referrer != null && referrer.length() > 0 && this.params.get(AppsFlyerLib.REFERRER_PREF) == null) {
                        this.params.put(AppsFlyerLib.REFERRER_PREF, referrer);
                    }
                    SharedPreferences sharedPreferences = context.getSharedPreferences(AppsFlyerLib.AF_SHARED_PREF, 0);
                    sentSuccessfully = ServerProtocol.DIALOG_RETURN_SCOPES_TRUE.equals(sharedPreferences.getString(AppsFlyerLib.SENT_SUCCESSFULLY_PREF, ""));
                    String eventName = this.params.get(ServerParameters.EVENT_NAME);
                    this.params.put("counter", Integer.toString(AppsFlyerLib.getCounter(context, eventName == null)));
                    this.params.put("iaecounter", Integer.toString(AppsFlyerLib.getIAECounter(context, eventName != null)));
                }
                this.params.put("isFirstCall", Boolean.toString(sentSuccessfully ? false : true));
                String afDevKey = this.params.get(ServerParameters.AF_DEV_KEY);
                if (afDevKey == null || afDevKey.length() == 0) {
                    Log.d(eventLogTag, "Not sending data yet, waiting for dev key");
                    return;
                }
                String hash = new HashUtils().getHashCode(this.params);
                this.params.put("af_v", hash);
                String postDataString = AppsFlyerLib.mapToString(this.params);
                AppsFlyerLib.sendRequestToServer(this.urlString, postDataString, afDevKey, this.ctxReference, null, eventLogTag, this.isLaunch);
            } catch (IOException t) {
                if (0 != 0 && this.ctxReference != null && !this.urlString.contains(AppsFlyerLib.CACHED_URL_PARAMTER)) {
                    Log.e(eventLogTag, t.getMessage(), t);
                    CacheManager.getInstance().cacheRequest(new RequestCacheData(this.urlString, null, AppsFlyerLib.SDK_BUILD_NUMBER), this.ctxReference.get());
                }
            } catch (Throwable t2) {
                Log.e(eventLogTag, t2.getMessage(), t2);
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static String mapToString(Map<String, String> params) throws UnsupportedEncodingException {
        StringBuilder postData = new StringBuilder();
        for (String key : params.keySet()) {
            String value = params.get(key);
            String value2 = value == null ? "" : URLEncoder.encode(value, "UTF-8");
            if (postData.length() > 0) {
                postData.append('&');
            }
            postData.append(key).append('=').append(value2);
        }
        return postData.toString();
    }

    private static class InstallAttributionIdFetcher extends AttributionIdFetcher {
        public InstallAttributionIdFetcher(Context context, String appsFlyerDevKey, ScheduledExecutorService executorService) {
            super(context, appsFlyerDevKey, executorService);
        }

        @Override // com.appsflyer.AppsFlyerLib.AttributionIdFetcher
        public String getUrl() {
            return "https://api.appsflyer.com/install_data/v3/";
        }

        @Override // com.appsflyer.AppsFlyerLib.AttributionIdFetcher
        protected void callback(Map<String, String> conversionData) {
            AppsFlyerLib.conversionDataListener.onInstallConversionDataLoaded(conversionData);
        }

        @Override // com.appsflyer.AppsFlyerLib.AttributionIdFetcher
        protected void callbackFailure(String error) {
            AppsFlyerLib.conversionDataListener.onInstallConversionFailure(error);
        }
    }

    private static class ReAttributionIdFetcher extends AttributionIdFetcher {
        public ReAttributionIdFetcher(Context context, String appsFlyerDevKey, ScheduledExecutorService executorService) {
            super(context, appsFlyerDevKey, executorService);
        }

        @Override // com.appsflyer.AppsFlyerLib.AttributionIdFetcher
        public String getUrl() {
            return "https://sdk.appsflyer.com/reattr_data/";
        }

        @Override // com.appsflyer.AppsFlyerLib.AttributionIdFetcher
        protected void callback(Map<String, String> attributionData) {
            AppsFlyerLib.conversionDataListener.onAppOpenAttribution(attributionData);
        }

        @Override // com.appsflyer.AppsFlyerLib.AttributionIdFetcher
        protected void callbackFailure(String error) {
            AppsFlyerLib.conversionDataListener.onAttributionFailure(error);
        }
    }

    private static abstract class AttributionIdFetcher implements Runnable {
        private static AtomicInteger currentRequestsCounter = new AtomicInteger(0);
        private String appsFlyerDevKey;
        private WeakReference<Context> ctxReference;
        private ScheduledExecutorService executorService;

        protected abstract void callback(Map<String, String> map);

        protected abstract void callbackFailure(String str);

        public abstract String getUrl();

        public AttributionIdFetcher(Context context, String appsFlyerDevKey, ScheduledExecutorService executorService) {
            this.ctxReference = null;
            this.ctxReference = new WeakReference<>(context);
            this.appsFlyerDevKey = appsFlyerDevKey;
            this.executorService = executorService;
        }

        @Override // java.lang.Runnable
        public void run() {
            Map<String, String> conversionData;
            if (this.appsFlyerDevKey == null || this.appsFlyerDevKey.length() == 0) {
                return;
            }
            currentRequestsCounter.incrementAndGet();
            HttpURLConnection connection = null;
            try {
                try {
                    Context context = this.ctxReference.get();
                    if (context == null) {
                        currentRequestsCounter.decrementAndGet();
                        if (0 != 0) {
                            connection.disconnect();
                            return;
                        }
                        return;
                    }
                    String channel = AppsFlyerLib.getCachedChannel(context, AppsFlyerLib.getConfiguredChannel(context));
                    String channelPostfix = channel != null ? "-" + channel : "";
                    StringBuilder urlString = new StringBuilder().append(getUrl()).append(context.getPackageName()).append(channelPostfix).append("?devkey=").append(this.appsFlyerDevKey).append("&device_id=").append(AppsFlyerLib.getAppsFlyerUID(context));
                    if (AppsFlyerLib.shouldLog(context)) {
                        LogMessages.logMessageMaskKey("Calling server for attribution url: " + urlString.toString());
                    }
                    HttpURLConnection connection2 = (HttpURLConnection) new URL(urlString.toString()).openConnection();
                    connection2.setRequestMethod("GET");
                    connection2.setConnectTimeout(AndroidHelper.EXITGAME_DIALOG_SHOW);
                    connection2.setRequestProperty("Connection", "close");
                    connection2.connect();
                    if (connection2.getResponseCode() == 200) {
                        BufferedReader reader = null;
                        StringBuilder stringBuilder = new StringBuilder();
                        InputStreamReader inputStreamReader = null;
                        try {
                            InputStreamReader inputStreamReader2 = new InputStreamReader(connection2.getInputStream());
                            try {
                                BufferedReader reader2 = new BufferedReader(inputStreamReader2);
                                while (true) {
                                    try {
                                        String line = reader2.readLine();
                                        if (line == null) {
                                            break;
                                        } else {
                                            stringBuilder.append(line).append('\n');
                                        }
                                    } catch (Throwable th) {
                                        th = th;
                                        inputStreamReader = inputStreamReader2;
                                        reader = reader2;
                                        if (reader != null) {
                                            reader.close();
                                        }
                                        if (inputStreamReader != null) {
                                            inputStreamReader.close();
                                        }
                                        throw th;
                                    }
                                }
                                if (reader2 != null) {
                                    reader2.close();
                                }
                                if (inputStreamReader2 != null) {
                                    inputStreamReader2.close();
                                }
                                if (AppsFlyerLib.shouldLog(context)) {
                                    LogMessages.logMessageMaskKey("Attribution data: " + stringBuilder.toString());
                                }
                                if (stringBuilder.length() > 0 && context != null) {
                                    Map<String, String> conversionDataMap = AppsFlyerLib.attributionStringToMap(stringBuilder.toString());
                                    String isCache = conversionDataMap.get("iscache");
                                    if (isCache == null || ServerProtocol.DIALOG_RETURN_SCOPES_TRUE.equals(isCache)) {
                                        SharedPreferences sharedPreferences = context.getSharedPreferences(AppsFlyerLib.AF_SHARED_PREF, 0);
                                        SharedPreferences.Editor editor = sharedPreferences.edit();
                                        editor.putString(AppsFlyerLib.ATTRIBUTION_ID_PREF, stringBuilder.toString());
                                        editor.commit();
                                        if (AppsFlyerLib.shouldLog(context)) {
                                            Log.d(AppsFlyerLib.LOG_TAG, "iscache=" + isCache + " caching conversion data");
                                        }
                                    }
                                    if (AppsFlyerLib.conversionDataListener != null && currentRequestsCounter.intValue() <= 1) {
                                        try {
                                            conversionData = AppsFlyerLib.getConversionData(context);
                                        } catch (AttributionIDNotReady e) {
                                            conversionData = conversionDataMap;
                                        }
                                        callback(conversionData);
                                    }
                                }
                            } catch (Throwable th2) {
                                th = th2;
                                inputStreamReader = inputStreamReader2;
                            }
                        } catch (Throwable th3) {
                            th = th3;
                        }
                    } else {
                        if (AppsFlyerLib.conversionDataListener != null) {
                            callbackFailure("Error connection to server: " + connection2.getResponseCode());
                        }
                        if (AppsFlyerLib.shouldLog(context)) {
                            LogMessages.logMessageMaskKey("AttributionIdFetcher response code: " + connection2.getResponseCode() + "  url: " + ((Object) urlString));
                        }
                    }
                    currentRequestsCounter.decrementAndGet();
                    if (connection2 != null) {
                        connection2.disconnect();
                    }
                    this.executorService.shutdown();
                } catch (Throwable th4) {
                    currentRequestsCounter.decrementAndGet();
                    if (0 != 0) {
                        connection.disconnect();
                    }
                    throw th4;
                }
            } catch (Throwable t) {
                if (AppsFlyerLib.conversionDataListener != null) {
                    callbackFailure(t.getMessage());
                }
                Log.e(AppsFlyerLib.LOG_TAG, t.getMessage(), t);
                currentRequestsCounter.decrementAndGet();
                if (0 != 0) {
                    connection.disconnect();
                }
            }
        }
    }

    private static class CachedRequestSender implements Runnable {
        private WeakReference<Context> ctxReference;

        public CachedRequestSender(Context context) {
            this.ctxReference = null;
            this.ctxReference = new WeakReference<>(context);
        }

        @Override // java.lang.Runnable
        public void run() {
            if (!AppsFlyerLib.isDuringCheckCache) {
                long unused = AppsFlyerLib.lastCacheCheck = System.currentTimeMillis();
                if (this.ctxReference != null) {
                    boolean unused2 = AppsFlyerLib.isDuringCheckCache = true;
                    try {
                        try {
                            String afDevKey = AppsFlyerLib.getProperty(AppsFlyerProperties.AF_KEY);
                            synchronized (this.ctxReference) {
                                try {
                                    for (RequestCacheData requestCacheData : CacheManager.getInstance().getCachedRequests(this.ctxReference.get())) {
                                        if (AppsFlyerLib.shouldLog(this.ctxReference.get())) {
                                            Log.i(AppsFlyerLib.LOG_TAG, "resending request: " + requestCacheData.getRequestURL());
                                        }
                                        try {
                                            AppsFlyerLib.sendRequestToServer(requestCacheData.getRequestURL() + AppsFlyerLib.CACHED_URL_PARAMTER, requestCacheData.getPostData(), afDevKey, this.ctxReference, requestCacheData.getCacheKey(), AppsFlyerLib.LOG_TAG, false);
                                        } catch (Exception e) {
                                            Log.i(AppsFlyerLib.LOG_TAG, "Failed to resend cached request");
                                        }
                                    }
                                } catch (Throwable th) {
                                    throw th;
                                }
                            }
                            boolean unused3 = AppsFlyerLib.isDuringCheckCache = false;
                        } catch (Exception e2) {
                            Log.e(AppsFlyerLib.LOG_TAG, "failed to check cache.");
                            boolean unused4 = AppsFlyerLib.isDuringCheckCache = false;
                        }
                        AppsFlyerLib.cacheScheduler.shutdown();
                        ScheduledExecutorService unused5 = AppsFlyerLib.cacheScheduler = null;
                    } catch (Throwable th2) {
                        boolean unused6 = AppsFlyerLib.isDuringCheckCache = false;
                        throw th2;
                    }
                }
            }
        }
    }
}