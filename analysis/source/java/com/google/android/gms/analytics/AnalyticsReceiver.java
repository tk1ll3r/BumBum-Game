package com.google.android.gms.analytics;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.os.PowerManager;
import com.google.android.gms.analytics.internal.zzae;
import com.google.android.gms.analytics.internal.zzal;
import com.google.android.gms.analytics.internal.zze;
import com.google.android.gms.common.internal.zzv;

/* JADX INFO: loaded from: classes.dex */
public final class AnalyticsReceiver extends BroadcastReceiver {
    static PowerManager.WakeLock zzEd;
    static Boolean zzEe;
    static Object zznu = new Object();

    public static boolean zzH(Context context) {
        zzv.zzr(context);
        if (zzEe != null) {
            return zzEe.booleanValue();
        }
        boolean zZza = zzal.zza(context, (Class<? extends BroadcastReceiver>) AnalyticsReceiver.class, false);
        zzEe = Boolean.valueOf(zZza);
        return zZza;
    }

    @Override // android.content.BroadcastReceiver
    public void onReceive(Context context, Intent intent) {
        zze zzeVarZzJ = zze.zzJ(context);
        zzae zzaeVarZzgH = zzeVarZzJ.zzgH();
        String action = intent.getAction();
        if (zzeVarZzJ.zzgI().zzhP()) {
            zzaeVarZzgH.zza("Device AnalyticsReceiver got", action);
        } else {
            zzaeVarZzgH.zza("Local AnalyticsReceiver got", action);
        }
        if ("com.google.android.gms.analytics.ANALYTICS_DISPATCH".equals(action)) {
            boolean zZzI = AnalyticsService.zzI(context);
            Intent intent2 = new Intent(context, (Class<?>) AnalyticsService.class);
            intent2.setAction("com.google.android.gms.analytics.ANALYTICS_DISPATCH");
            synchronized (zznu) {
                context.startService(intent2);
                if (zZzI) {
                    try {
                        PowerManager powerManager = (PowerManager) context.getSystemService("power");
                        if (zzEd == null) {
                            zzEd = powerManager.newWakeLock(1, "Analytics WakeLock");
                            zzEd.setReferenceCounted(false);
                        }
                        zzEd.acquire(1000L);
                    } catch (SecurityException e) {
                        zzaeVarZzgH.zzaI("Analytics service at risk of not starting. For more reliable analytics, add the WAKE_LOCK permission to your manifest. See http://goo.gl/8Rd3yj for instructions.");
                    }
                }
            }
        }
    }
}