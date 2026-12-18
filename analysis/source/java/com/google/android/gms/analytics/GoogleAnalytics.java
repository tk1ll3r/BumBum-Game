package com.google.android.gms.analytics;

import android.app.Activity;
import android.app.Application;
import android.content.Context;
import android.os.Build;
import android.os.Bundle;
import android.util.Log;
import com.google.android.gms.analytics.internal.zzad;
import com.google.android.gms.analytics.internal.zzaj;
import com.google.android.gms.analytics.internal.zzak;
import com.google.android.gms.analytics.internal.zzam;
import com.google.android.gms.analytics.internal.zze;
import com.google.android.gms.analytics.internal.zzx;
import com.google.android.gms.common.internal.zzv;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Set;

/* JADX INFO: loaded from: classes.dex */
public final class GoogleAnalytics extends com.google.android.gms.analytics.zza {
    private static List<Runnable> zzEw = new ArrayList();
    private boolean zzEA;
    private volatile boolean zzEB;
    private boolean zzEC;
    private boolean zzEx;
    private Set<zza> zzEy;
    private boolean zzEz;
    private boolean zznz;

    interface zza {
        void zzn(Activity activity);

        void zzo(Activity activity);
    }

    class zzb implements Application.ActivityLifecycleCallbacks {
        zzb() {
        }

        @Override // android.app.Application.ActivityLifecycleCallbacks
        public void onActivityCreated(Activity activity, Bundle savedInstanceState) {
        }

        @Override // android.app.Application.ActivityLifecycleCallbacks
        public void onActivityDestroyed(Activity activity) {
        }

        @Override // android.app.Application.ActivityLifecycleCallbacks
        public void onActivityPaused(Activity activity) {
        }

        @Override // android.app.Application.ActivityLifecycleCallbacks
        public void onActivityResumed(Activity activity) {
        }

        @Override // android.app.Application.ActivityLifecycleCallbacks
        public void onActivitySaveInstanceState(Activity activity, Bundle outState) {
        }

        @Override // android.app.Application.ActivityLifecycleCallbacks
        public void onActivityStarted(Activity activity) {
            GoogleAnalytics.this.zzl(activity);
        }

        @Override // android.app.Application.ActivityLifecycleCallbacks
        public void onActivityStopped(Activity activity) {
            GoogleAnalytics.this.zzm(activity);
        }
    }

    public GoogleAnalytics(zze context) {
        super(context);
        this.zzEy = new HashSet();
    }

    public static GoogleAnalytics getInstance(Context context) {
        return zze.zzJ(context).zzgV();
    }

    public static void zzfX() {
        synchronized (GoogleAnalytics.class) {
            if (zzEw != null) {
                Iterator<Runnable> it = zzEw.iterator();
                while (it.hasNext()) {
                    it.next().run();
                }
                zzEw = null;
            }
        }
    }

    private com.google.android.gms.analytics.internal.zzb zzfZ() {
        return zzfO().zzfZ();
    }

    private zzam zzga() {
        return zzfO().zzga();
    }

    public void dispatchLocalHits() {
        zzfZ().zzgw();
    }

    public void enableAutoActivityReports(Application application) {
        if (Build.VERSION.SDK_INT < 14 || this.zzEz) {
            return;
        }
        application.registerActivityLifecycleCallbacks(new zzb());
        this.zzEz = true;
    }

    public boolean getAppOptOut() {
        return this.zzEB;
    }

    public String getClientId() {
        zzv.zzbJ("getClientId can not be called from the main thread");
        return zzfO().zzgY().zzhI();
    }

    @Deprecated
    public Logger getLogger() {
        return zzad.getLogger();
    }

    public boolean isDryRunEnabled() {
        return this.zzEA;
    }

    public boolean isInitialized() {
        return this.zznz && !this.zzEx;
    }

    public Tracker newTracker(int configResId) {
        Tracker tracker;
        zzak zzakVarZzS;
        synchronized (this) {
            tracker = new Tracker(zzfO(), null, null);
            if (configResId > 0 && (zzakVarZzS = new zzaj(zzfO()).zzS(configResId)) != null) {
                tracker.zza(zzakVarZzS);
            }
            tracker.zzfV();
        }
        return tracker;
    }

    public Tracker newTracker(String trackingId) {
        Tracker tracker;
        synchronized (this) {
            tracker = new Tracker(zzfO(), trackingId, null);
            tracker.zzfV();
        }
        return tracker;
    }

    public void reportActivityStart(Activity activity) {
        if (this.zzEz) {
            return;
        }
        zzl(activity);
    }

    public void reportActivityStop(Activity activity) {
        if (this.zzEz) {
            return;
        }
        zzm(activity);
    }

    public void setAppOptOut(boolean optOut) {
        this.zzEB = optOut;
        if (this.zzEB) {
            zzfZ().zzgv();
        }
    }

    public void setDryRun(boolean dryRun) {
        this.zzEA = dryRun;
    }

    public void setLocalDispatchPeriod(int dispatchPeriodInSeconds) {
        zzfZ().setLocalDispatchPeriod(dispatchPeriodInSeconds);
    }

    @Deprecated
    public void setLogger(Logger logger) {
        zzad.setLogger(logger);
        if (this.zzEC) {
            return;
        }
        Log.i(zzx.zzHf.get(), "GoogleAnalytics.setLogger() is deprecated. To enable debug logging, please run:\nadb shell setprop log.tag." + zzx.zzHf.get() + " DEBUG");
        this.zzEC = true;
    }

    void zza(zza zzaVar) {
        this.zzEy.add(zzaVar);
        Context context = zzfO().getContext();
        if (context instanceof Application) {
            enableAutoActivityReports((Application) context);
        }
    }

    void zzb(zza zzaVar) {
        this.zzEy.remove(zzaVar);
    }

    public void zzfV() {
        zzfW();
        this.zznz = true;
    }

    void zzfW() {
        Logger logger;
        zzam zzamVarZzga = zzga();
        if (zzamVarZzga.zziH()) {
            getLogger().setLogLevel(zzamVarZzga.getLogLevel());
        }
        if (zzamVarZzga.zziL()) {
            setDryRun(zzamVarZzga.zziM());
        }
        if (!zzamVarZzga.zziH() || (logger = zzad.getLogger()) == null) {
            return;
        }
        logger.setLogLevel(zzamVarZzga.getLogLevel());
    }

    void zzfY() {
        zzfZ().zzgx();
    }

    void zzl(Activity activity) {
        Iterator<zza> it = this.zzEy.iterator();
        while (it.hasNext()) {
            it.next().zzn(activity);
        }
    }

    void zzm(Activity activity) {
        Iterator<zza> it = this.zzEy.iterator();
        while (it.hasNext()) {
            it.next().zzo(activity);
        }
    }
}