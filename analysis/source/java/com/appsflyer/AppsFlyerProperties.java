package com.appsflyer;

import android.content.Context;
import android.content.SharedPreferences;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public class AppsFlyerProperties {
    public static final String AF_KEY = "AppsFlyerKey";
    public static final String APP_ID = "appid";
    public static final String APP_USER_ID = "AppUserId";
    public static final String CHANNEL = "channel";
    public static final String COLLECT_ANDROID_ID = "collectAndroidId";
    public static final String COLLECT_IMEI = "collectIMEI";
    public static final String COLLECT_MAC = "collectMAC";
    public static final String CURRENCY_CODE = "currencyCode";
    public static final String DEVICE_TRACKING_DISABLED = "deviceTrackingDisabled";
    public static final String EXTENSION = "sdkExtension";
    public static final String IS_MONITOR = "shouldMonitor";
    public static final String IS_UPDATE = "IS_UPDATE";
    public static final String USER_EMAIL = "userEmail";
    public static final String USER_EMAILS = "userEmails";
    public static final String USE_HTTP_FALLBACK = "useHttpFallback";
    private static AppsFlyerProperties instance = new AppsFlyerProperties();
    private boolean isDisableLog;
    private boolean isLaunchCalled;
    private boolean isOnReceiveCalled;
    private Map<String, Object> properties = new HashMap();
    private String referrer;

    private AppsFlyerProperties() {
    }

    public static AppsFlyerProperties getInstance() {
        return instance;
    }

    public void set(String key, String value) {
        this.properties.put(key, value);
    }

    public void set(String key, String[] value) {
        this.properties.put(key, value);
    }

    public String[] getStringArray(String key) {
        return (String[]) this.properties.get(key);
    }

    public String getString(String key) {
        return (String) this.properties.get(key);
    }

    public void set(String key, boolean value) {
        this.properties.put(key, Boolean.toString(value));
    }

    public boolean getBoolean(String key, boolean defaultValue) {
        String value = getString(key);
        if (value == null) {
            return defaultValue;
        }
        boolean defaultValue2 = Boolean.valueOf(value).booleanValue();
        return defaultValue2;
    }

    protected boolean isOnReceiveCalled() {
        return this.isOnReceiveCalled;
    }

    protected void setOnReceiveCalled() {
        this.isOnReceiveCalled = true;
    }

    protected boolean isLaunchCollectedReferrerd() {
        return this.isLaunchCalled;
    }

    protected void setLaunchCollectedReferrer() {
        this.isLaunchCalled = true;
    }

    protected void setReferrer(String referrer) {
        this.referrer = referrer;
    }

    public String getReferrer(Context context) {
        if (this.referrer != null) {
            return this.referrer;
        }
        SharedPreferences sharedPreferences = context.getSharedPreferences("appsflyer-data", 0);
        return sharedPreferences.getString("referrer", null);
    }

    public void disableLogOutput(boolean isDisable) {
        this.isDisableLog = isDisable;
    }

    public boolean isDisableLog() {
        return this.isDisableLog;
    }
}