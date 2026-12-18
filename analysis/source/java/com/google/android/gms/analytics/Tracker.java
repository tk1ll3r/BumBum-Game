package com.google.android.gms.analytics;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.text.TextUtils;
import com.google.android.gms.analytics.internal.zzaa;
import com.google.android.gms.analytics.internal.zzac;
import com.google.android.gms.analytics.internal.zzak;
import com.google.android.gms.analytics.internal.zzal;
import com.google.android.gms.analytics.internal.zzd;
import com.google.android.gms.analytics.internal.zze;
import com.google.android.gms.analytics.internal.zzg;
import com.google.android.gms.common.internal.zzv;
import com.google.android.gms.internal.zzkp;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.Random;

/* JADX INFO: loaded from: classes.dex */
public class Tracker extends zzd {
    private boolean zzEK;
    private final Map<String, String> zzEL;
    private final zzac zzEM;
    private final zza zzEN;
    private ExceptionReporter zzEO;
    private zzak zzEP;
    private final Map<String, String> zzvi;

    private class zza extends zzd implements GoogleAnalytics.zza {
        private boolean zzEY;
        private int zzEZ;
        private long zzFa;
        private boolean zzFb;
        private long zzFc;

        protected zza(zze zzeVar) {
            super(zzeVar);
            this.zzFa = -1L;
        }

        private void zzgf() {
            if (this.zzFa >= 0 || this.zzEY) {
                zzfT().zza(Tracker.this.zzEN);
            } else {
                zzfT().zzb(Tracker.this.zzEN);
            }
        }

        public void enableAutoActivityTracking(boolean enabled) {
            this.zzEY = enabled;
            zzgf();
        }

        public void setSessionTimeout(long sessionTimeout) {
            this.zzFa = sessionTimeout;
            zzgf();
        }

        @Override // com.google.android.gms.analytics.internal.zzd
        protected void zzgb() {
        }

        public synchronized boolean zzge() {
            boolean z;
            z = this.zzFb;
            this.zzFb = false;
            return z;
        }

        boolean zzgg() {
            return zzgG().elapsedRealtime() >= this.zzFc + Math.max(1000L, this.zzFa);
        }

        @Override // com.google.android.gms.analytics.GoogleAnalytics.zza
        public void zzn(Activity activity) {
            if (this.zzEZ == 0 && zzgg()) {
                this.zzFb = true;
            }
            this.zzEZ++;
            if (this.zzEY) {
                Intent intent = activity.getIntent();
                if (intent != null) {
                    Tracker.this.setCampaignParamsOnNextHit(intent.getData());
                }
                HashMap map = new HashMap();
                map.put("&t", "screenview");
                Tracker.this.set("&cd", Tracker.this.zzEP != null ? Tracker.this.zzEP.zzq(activity) : activity.getClass().getCanonicalName());
                if (TextUtils.isEmpty((CharSequence) map.get("&dr"))) {
                    String strZzp = Tracker.zzp(activity);
                    if (!TextUtils.isEmpty(strZzp)) {
                        map.put("&dr", strZzp);
                    }
                }
                Tracker.this.send(map);
            }
        }

        @Override // com.google.android.gms.analytics.GoogleAnalytics.zza
        public void zzo(Activity activity) {
            this.zzEZ--;
            this.zzEZ = Math.max(0, this.zzEZ);
            if (this.zzEZ == 0) {
                this.zzFc = zzgG().elapsedRealtime();
            }
        }
    }

    Tracker(zze analytics, String trackingId, zzac rateLimiter) {
        super(analytics);
        this.zzvi = new HashMap();
        this.zzEL = new HashMap();
        if (trackingId != null) {
            this.zzvi.put("&tid", trackingId);
        }
        this.zzvi.put("useSecure", "1");
        this.zzvi.put("&a", Integer.toString(new Random().nextInt(Integer.MAX_VALUE) + 1));
        if (rateLimiter == null) {
            this.zzEM = new zzac("tracking");
        } else {
            this.zzEM = rateLimiter;
        }
        this.zzEN = new zza(analytics);
    }

    private static void zza(Map<String, String> map, Map<String, String> map2) {
        zzv.zzr(map2);
        if (map == null) {
            return;
        }
        for (Map.Entry<String, String> entry : map.entrySet()) {
            String strZzb = zzb(entry);
            if (strZzb != null) {
                map2.put(strZzb, entry.getValue());
            }
        }
    }

    private static boolean zza(Map.Entry<String, String> entry) {
        String key = entry.getKey();
        entry.getValue();
        return key.startsWith("&") && key.length() >= 2;
    }

    private static String zzb(Map.Entry<String, String> entry) {
        if (zza(entry)) {
            return entry.getKey().substring(1);
        }
        return null;
    }

    private static void zzb(Map<String, String> map, Map<String, String> map2) {
        zzv.zzr(map2);
        if (map == null) {
            return;
        }
        for (Map.Entry<String, String> entry : map.entrySet()) {
            String strZzb = zzb(entry);
            if (strZzb != null && !map2.containsKey(strZzb)) {
                map2.put(strZzb, entry.getValue());
            }
        }
    }

    private boolean zzgc() {
        return this.zzEO != null;
    }

    static String zzp(Activity activity) {
        zzv.zzr(activity);
        Intent intent = activity.getIntent();
        if (intent == null) {
            return null;
        }
        String stringExtra = intent.getStringExtra("android.intent.extra.REFERRER_NAME");
        if (TextUtils.isEmpty(stringExtra)) {
            return null;
        }
        return stringExtra;
    }

    public void enableAdvertisingIdCollection(boolean enabled) {
        this.zzEK = enabled;
    }

    public void enableAutoActivityTracking(boolean enabled) {
        this.zzEN.enableAutoActivityTracking(enabled);
    }

    public void enableExceptionReporting(boolean enable) {
        synchronized (this) {
            if (zzgc() == enable) {
                return;
            }
            if (enable) {
                this.zzEO = new ExceptionReporter(this, Thread.getDefaultUncaughtExceptionHandler(), getContext());
                Thread.setDefaultUncaughtExceptionHandler(this.zzEO);
                zzaF("Uncaught exceptions will be reported to Google Analytics");
            } else {
                Thread.setDefaultUncaughtExceptionHandler(this.zzEO.zzfU());
                zzaF("Uncaught exceptions will not be reported to Google Analytics");
            }
        }
    }

    public String get(String key) {
        zzgR();
        if (TextUtils.isEmpty(key)) {
            return null;
        }
        if (this.zzvi.containsKey(key)) {
            return this.zzvi.get(key);
        }
        if (key.equals("&ul")) {
            return zzal.zza(Locale.getDefault());
        }
        if (key.equals("&cid")) {
            return zzgM().zzhI();
        }
        if (key.equals("&sr")) {
            return zzgP().zziy();
        }
        if (key.equals("&aid")) {
            return zzgO().zzhq().zzqT();
        }
        if (key.equals("&an")) {
            return zzgO().zzhq().zziE();
        }
        if (key.equals("&av")) {
            return zzgO().zzhq().zziG();
        }
        if (key.equals("&aiid")) {
            return zzgO().zzhq().zzus();
        }
        return null;
    }

    public void send(Map<String, String> params) {
        final long jCurrentTimeMillis = zzgG().currentTimeMillis();
        if (zzfT().getAppOptOut()) {
            zzaG("AppOptOut is set to true. Not sending Google Analytics hit");
            return;
        }
        final boolean zIsDryRunEnabled = zzfT().isDryRunEnabled();
        final HashMap map = new HashMap();
        zza(this.zzvi, map);
        zza(params, map);
        final boolean zZze = zzal.zze(this.zzvi.get("useSecure"), true);
        zzb(this.zzEL, map);
        this.zzEL.clear();
        final String str = map.get("t");
        if (TextUtils.isEmpty(str)) {
            zzgH().zze(map, "Missing hit type parameter");
            return;
        }
        final String str2 = map.get("tid");
        if (TextUtils.isEmpty(str2)) {
            zzgH().zze(map, "Missing tracking id parameter");
            return;
        }
        final boolean zZzgd = zzgd();
        synchronized (this) {
            if ("screenview".equalsIgnoreCase(str) || "pageview".equalsIgnoreCase(str) || "appview".equalsIgnoreCase(str) || TextUtils.isEmpty(str)) {
                int i = Integer.parseInt(this.zzvi.get("&a")) + 1;
                if (i >= Integer.MAX_VALUE) {
                    i = 1;
                }
                this.zzvi.put("&a", Integer.toString(i));
            }
        }
        zzgJ().zze(new Runnable() { // from class: com.google.android.gms.analytics.Tracker.1
            @Override // java.lang.Runnable
            public void run() {
                if (Tracker.this.zzEN.zzge()) {
                    map.put("sc", "start");
                }
                zzal.zzc(map, "cid", Tracker.this.zzfT().getClientId());
                if (map.get("&sf") != null) {
                    double dZza = zzal.zza((String) map.get("&sf"), 100.0d);
                    if (zzal.zza(dZza, (String) map.get("&cid"))) {
                        Tracker.this.zzb("Sampling enabled. Hit sampled out. sample rate", Double.valueOf(dZza));
                        return;
                    }
                }
                com.google.android.gms.analytics.internal.zza zzaVarZzgN = Tracker.this.zzgN();
                if (zZzgd) {
                    zzal.zzb((Map<String, String>) map, "ate", zzaVarZzgN.zzgn());
                    zzal.zzb((Map<String, String>) map, "adid", zzaVarZzgN.zzgr());
                } else {
                    map.remove("ate");
                    map.remove("adid");
                }
                zzkp zzkpVarZzhq = Tracker.this.zzgO().zzhq();
                zzal.zzb((Map<String, String>) map, "an", zzkpVarZzhq.zziE());
                zzal.zzb((Map<String, String>) map, "av", zzkpVarZzhq.zziG());
                zzal.zzb((Map<String, String>) map, "aid", zzkpVarZzhq.zzqT());
                zzal.zzb((Map<String, String>) map, "aiid", zzkpVarZzhq.zzus());
                map.put("v", "1");
                map.put("_v", "ma4.5.0");
                zzal.zzb((Map<String, String>) map, "ul", Tracker.this.zzgP().zzix().getLanguage());
                zzal.zzb((Map<String, String>) map, "sr", Tracker.this.zzgP().zziy());
                if (!(str.equals("transaction") || str.equals("item")) && !Tracker.this.zzEM.zziU()) {
                    Tracker.this.zzgH().zze(map, "Too many hits sent too quickly, rate limiting invoked");
                    return;
                }
                long jZzaV = zzal.zzaV((String) map.get("ht"));
                if (jZzaV == 0) {
                    jZzaV = jCurrentTimeMillis;
                }
                if (zIsDryRunEnabled) {
                    Tracker.this.zzgH().zzc("Dry run enabled. Would have sent hit", new zzaa(Tracker.this, map, jZzaV, zZze));
                    return;
                }
                String str3 = (String) map.get("cid");
                HashMap map2 = new HashMap();
                zzal.zza(map2, "uid", (Map<String, String>) map);
                zzal.zza(map2, "an", (Map<String, String>) map);
                zzal.zza(map2, "aid", (Map<String, String>) map);
                zzal.zza(map2, "av", (Map<String, String>) map);
                zzal.zza(map2, "aiid", (Map<String, String>) map);
                map.put("_s", String.valueOf(Tracker.this.zzfZ().zza(new zzg(0L, str3, str2, TextUtils.isEmpty((CharSequence) map.get("adid")) ? false : true, 0L, map2))));
                Tracker.this.zzfZ().zza(new zzaa(Tracker.this, map, jZzaV, zZze));
            }
        });
    }

    public void set(String key, String value) {
        zzv.zzb(key, "Key should be non-null");
        if (TextUtils.isEmpty(key)) {
            return;
        }
        this.zzvi.put(key, value);
    }

    public void setAnonymizeIp(boolean anonymize) {
        set("&aip", zzal.zzH(anonymize));
    }

    public void setAppId(String appId) {
        set("&aid", appId);
    }

    public void setAppInstallerId(String appInstallerId) {
        set("&aiid", appInstallerId);
    }

    public void setAppName(String appName) {
        set("&an", appName);
    }

    public void setAppVersion(String appVersion) {
        set("&av", appVersion);
    }

    public void setCampaignParamsOnNextHit(Uri uri) {
        if (uri == null || uri.isOpaque()) {
            return;
        }
        String queryParameter = uri.getQueryParameter("referrer");
        if (TextUtils.isEmpty(queryParameter)) {
            return;
        }
        Uri uri2 = Uri.parse("http://hostname/?" + queryParameter);
        String queryParameter2 = uri2.getQueryParameter("utm_id");
        if (queryParameter2 != null) {
            this.zzEL.put("&ci", queryParameter2);
        }
        String queryParameter3 = uri2.getQueryParameter("anid");
        if (queryParameter3 != null) {
            this.zzEL.put("&anid", queryParameter3);
        }
        String queryParameter4 = uri2.getQueryParameter("utm_campaign");
        if (queryParameter4 != null) {
            this.zzEL.put("&cn", queryParameter4);
        }
        String queryParameter5 = uri2.getQueryParameter("utm_content");
        if (queryParameter5 != null) {
            this.zzEL.put("&cc", queryParameter5);
        }
        String queryParameter6 = uri2.getQueryParameter("utm_medium");
        if (queryParameter6 != null) {
            this.zzEL.put("&cm", queryParameter6);
        }
        String queryParameter7 = uri2.getQueryParameter("utm_source");
        if (queryParameter7 != null) {
            this.zzEL.put("&cs", queryParameter7);
        }
        String queryParameter8 = uri2.getQueryParameter("utm_term");
        if (queryParameter8 != null) {
            this.zzEL.put("&ck", queryParameter8);
        }
        String queryParameter9 = uri2.getQueryParameter("dclid");
        if (queryParameter9 != null) {
            this.zzEL.put("&dclid", queryParameter9);
        }
        String queryParameter10 = uri2.getQueryParameter("gclid");
        if (queryParameter10 != null) {
            this.zzEL.put("&gclid", queryParameter10);
        }
        String queryParameter11 = uri2.getQueryParameter("aclid");
        if (queryParameter11 != null) {
            this.zzEL.put("&aclid", queryParameter11);
        }
    }

    public void setClientId(String clientId) {
        set("&cid", clientId);
    }

    public void setEncoding(String encoding) {
        set("&de", encoding);
    }

    public void setHostname(String hostname) {
        set("&dh", hostname);
    }

    public void setLanguage(String language) {
        set("&ul", language);
    }

    public void setLocation(String location) {
        set("&dl", location);
    }

    public void setPage(String page) {
        set("&dp", page);
    }

    public void setReferrer(String referrer) {
        set("&dr", referrer);
    }

    public void setSampleRate(double sampleRate) {
        set("&sf", Double.toString(sampleRate));
    }

    public void setScreenColors(String screenColors) {
        set("&sd", screenColors);
    }

    public void setScreenName(String screenName) {
        set("&cd", screenName);
    }

    public void setScreenResolution(int width, int height) {
        if (width >= 0 || height >= 0) {
            set("&sr", width + "x" + height);
        } else {
            zzaI("Invalid width or height. The values should be non-negative.");
        }
    }

    public void setSessionTimeout(long sessionTimeout) {
        this.zzEN.setSessionTimeout(1000 * sessionTimeout);
    }

    public void setTitle(String title) {
        set("&dt", title);
    }

    public void setUseSecure(boolean useSecure) {
        set("useSecure", zzal.zzH(useSecure));
    }

    public void setViewportSize(String viewportSize) {
        set("&vp", viewportSize);
    }

    void zza(zzak zzakVar) {
        zzaF("Loading Tracker config values");
        this.zzEP = zzakVar;
        if (this.zzEP.zzjr()) {
            String strZzjs = this.zzEP.zzjs();
            set("&tid", strZzjs);
            zza("trackingId loaded", strZzjs);
        }
        if (this.zzEP.zzjt()) {
            String string = Double.toString(this.zzEP.zzju());
            set("&sf", string);
            zza("Sample frequency loaded", string);
        }
        if (this.zzEP.zzjv()) {
            int sessionTimeout = this.zzEP.getSessionTimeout();
            setSessionTimeout(sessionTimeout);
            zza("Session timeout loaded", Integer.valueOf(sessionTimeout));
        }
        if (this.zzEP.zzjw()) {
            boolean zZzjx = this.zzEP.zzjx();
            enableAutoActivityTracking(zZzjx);
            zza("Auto activity tracking loaded", Boolean.valueOf(zZzjx));
        }
        if (this.zzEP.zzjy()) {
            boolean zZzjz = this.zzEP.zzjz();
            if (zZzjz) {
                set("&aip", "1");
            }
            zza("Anonymize ip loaded", Boolean.valueOf(zZzjz));
        }
        enableExceptionReporting(this.zzEP.zzjA());
    }

    @Override // com.google.android.gms.analytics.internal.zzd
    protected void zzgb() {
        this.zzEN.zzfV();
        String strZziE = zzga().zziE();
        if (strZziE != null) {
            set("&an", strZziE);
        }
        String strZziG = zzga().zziG();
        if (strZziG != null) {
            set("&av", strZziG);
        }
    }

    boolean zzgd() {
        return this.zzEK;
    }
}