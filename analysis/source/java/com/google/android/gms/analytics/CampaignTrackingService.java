package com.google.android.gms.analytics;

import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.os.Handler;
import android.os.IBinder;
import android.os.PowerManager;
import android.text.TextUtils;
import com.google.android.gms.analytics.internal.zzae;
import com.google.android.gms.analytics.internal.zzal;
import com.google.android.gms.analytics.internal.zze;
import com.google.android.gms.common.internal.zzv;

/* JADX INFO: loaded from: classes.dex */
public class CampaignTrackingService extends Service {
    private static Boolean zzEf;
    private Handler mHandler;

    private Handler getHandler() {
        Handler handler = this.mHandler;
        if (handler != null) {
            return handler;
        }
        Handler handler2 = new Handler(getMainLooper());
        this.mHandler = handler2;
        return handler2;
    }

    public static boolean zzI(Context context) {
        zzv.zzr(context);
        if (zzEf != null) {
            return zzEf.booleanValue();
        }
        boolean zZza = zzal.zza(context, (Class<? extends Service>) CampaignTrackingService.class);
        zzEf = Boolean.valueOf(zZza);
        return zZza;
    }

    private void zzfQ() {
        try {
            synchronized (CampaignTrackingReceiver.zznu) {
                try {
                    PowerManager.WakeLock wakeLock = CampaignTrackingReceiver.zzEd;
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
        zze.zzJ(this).zzgH().zzaF("CampaignTrackingService is starting up");
    }

    @Override // android.app.Service
    public void onDestroy() {
        zze.zzJ(this).zzgH().zzaF("CampaignTrackingService is shutting down");
        super.onDestroy();
    }

    @Override // android.app.Service
    public int onStartCommand(Intent intent, int flags, final int startId) {
        zzfQ();
        zze zzeVarZzJ = zze.zzJ(this);
        final zzae zzaeVarZzgH = zzeVarZzJ.zzgH();
        String stringExtra = null;
        if (zzeVarZzJ.zzgI().zzhP()) {
            zzaeVarZzgH.zzaJ("Unexpected installation campaign (package side)");
        } else {
            stringExtra = intent.getStringExtra("referrer");
        }
        final Handler handler = getHandler();
        if (TextUtils.isEmpty(stringExtra)) {
            if (!zzeVarZzJ.zzgI().zzhP()) {
                zzaeVarZzgH.zzaI("No campaign found on com.android.vending.INSTALL_REFERRER \"referrer\" extra");
            }
            zzeVarZzJ.zzgJ().zze(new Runnable() { // from class: com.google.android.gms.analytics.CampaignTrackingService.1
                @Override // java.lang.Runnable
                public void run() {
                    CampaignTrackingService.this.zza(zzaeVarZzgH, handler, startId);
                }
            });
        } else {
            int iZzhT = zzeVarZzJ.zzgI().zzhT();
            if (stringExtra.length() > iZzhT) {
                zzaeVarZzgH.zzc("Campaign data exceed the maximum supported size and will be clipped. size, limit", Integer.valueOf(stringExtra.length()), Integer.valueOf(iZzhT));
                stringExtra = stringExtra.substring(0, iZzhT);
            }
            zzaeVarZzgH.zza("CampaignTrackingService called. startId, campaign", Integer.valueOf(startId), stringExtra);
            zzeVarZzJ.zzfZ().zza(stringExtra, new Runnable() { // from class: com.google.android.gms.analytics.CampaignTrackingService.2
                @Override // java.lang.Runnable
                public void run() {
                    CampaignTrackingService.this.zza(zzaeVarZzgH, handler, startId);
                }
            });
        }
        return 2;
    }

    protected void zza(final zzae zzaeVar, Handler handler, final int i) {
        handler.post(new Runnable() { // from class: com.google.android.gms.analytics.CampaignTrackingService.3
            @Override // java.lang.Runnable
            public void run() {
                boolean zStopSelfResult = CampaignTrackingService.this.stopSelfResult(i);
                if (zStopSelfResult) {
                    zzaeVar.zza("Install campaign broadcast processed", Boolean.valueOf(zStopSelfResult));
                }
            }
        });
    }
}