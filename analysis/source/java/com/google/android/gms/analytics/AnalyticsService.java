package com.google.android.gms.analytics;

import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.os.Handler;
import android.os.IBinder;
import android.os.PowerManager;
import com.google.android.gms.analytics.internal.zzae;
import com.google.android.gms.analytics.internal.zzal;
import com.google.android.gms.analytics.internal.zze;
import com.google.android.gms.common.internal.zzv;

/* JADX INFO: loaded from: classes.dex */
public final class AnalyticsService extends Service {
    private static Boolean zzEf;
    private final Handler mHandler = new Handler();

    public static boolean zzI(Context context) {
        zzv.zzr(context);
        if (zzEf != null) {
            return zzEf.booleanValue();
        }
        boolean zZza = zzal.zza(context, (Class<? extends Service>) AnalyticsService.class);
        zzEf = Boolean.valueOf(zZza);
        return zZza;
    }

    private void zzfQ() {
        try {
            synchronized (AnalyticsReceiver.zznu) {
                try {
                    PowerManager.WakeLock wakeLock = AnalyticsReceiver.zzEd;
                    if (wakeLock != null && wakeLock.isHeld()) {
                        wakeLock.release();
                    }
                } catch (Throwable th) {
                    throw th;
                }
            }
        } catch (SecurityException e) {
        }
    }

    @Override // android.app.Service
    public IBinder onBind(Intent intent) {
        return null;
    }

    @Override // android.app.Service
    public void onCreate() {
        super.onCreate();
        zze zzeVarZzJ = zze.zzJ(this);
        zzae zzaeVarZzgH = zzeVarZzJ.zzgH();
        if (zzeVarZzJ.zzgI().zzhP()) {
            zzaeVarZzgH.zzaF("Device AnalyticsService is starting up");
        } else {
            zzaeVarZzgH.zzaF("Local AnalyticsService is starting up");
        }
    }

    @Override // android.app.Service
    public void onDestroy() {
        zze zzeVarZzJ = zze.zzJ(this);
        zzae zzaeVarZzgH = zzeVarZzJ.zzgH();
        if (zzeVarZzJ.zzgI().zzhP()) {
            zzaeVarZzgH.zzaF("Device AnalyticsService is shutting down");
        } else {
            zzaeVarZzgH.zzaF("Local AnalyticsService is shutting down");
        }
        super.onDestroy();
    }

    @Override // android.app.Service
    public int onStartCommand(Intent intent, int flags, final int startId) {
        zzfQ();
        final zze zzeVarZzJ = zze.zzJ(this);
        final zzae zzaeVarZzgH = zzeVarZzJ.zzgH();
        String action = intent.getAction();
        if (zzeVarZzJ.zzgI().zzhP()) {
            zzaeVarZzgH.zza("Device AnalyticsService called. startId, action", Integer.valueOf(startId), action);
        } else {
            zzaeVarZzgH.zza("Local AnalyticsService called. startId, action", Integer.valueOf(startId), action);
        }
        if ("com.google.android.gms.analytics.ANALYTICS_DISPATCH".equals(action)) {
            zzeVarZzJ.zzfZ().zza(new com.google.android.gms.analytics.internal.zzv() { // from class: com.google.android.gms.analytics.AnalyticsService.1
                @Override // com.google.android.gms.analytics.internal.zzv
                public void zzc(Throwable th) {
                    AnalyticsService.this.mHandler.post(new Runnable() { // from class: com.google.android.gms.analytics.AnalyticsService.1.1
                        @Override // java.lang.Runnable
                        public void run() {
                            if (AnalyticsService.this.stopSelfResult(startId)) {
                                if (zzeVarZzJ.zzgI().zzhP()) {
                                    zzaeVarZzgH.zzaF("Device AnalyticsService processed last dispatch request");
                                } else {
                                    zzaeVarZzgH.zzaF("Local AnalyticsService processed last dispatch request");
                                }
                            }
                        }
                    });
                }
            });
        }
        return 2;
    }
}