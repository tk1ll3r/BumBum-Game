package com.google.android.gms.analytics.internal;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.ComponentName;
import android.content.Intent;
import android.content.pm.ActivityInfo;
import android.content.pm.PackageManager;
import com.google.android.gms.analytics.AnalyticsReceiver;

/* JADX INFO: loaded from: classes.dex */
public class zzu extends zzd {
    private boolean zzHa;
    private boolean zzHb;
    private AlarmManager zzHc;

    protected zzu(zze zzeVar) {
        super(zzeVar);
        this.zzHc = (AlarmManager) getContext().getSystemService("alarm");
    }

    private PendingIntent zziB() {
        Intent intent = new Intent(getContext(), (Class<?>) AnalyticsReceiver.class);
        intent.setAction("com.google.android.gms.analytics.ANALYTICS_DISPATCH");
        return PendingIntent.getBroadcast(getContext(), 0, intent, 0);
    }

    public void cancel() {
        zzgR();
        this.zzHb = false;
        this.zzHc.cancel(zziB());
    }

    public boolean zzaK() {
        return this.zzHb;
    }

    @Override // com.google.android.gms.analytics.internal.zzd
    protected void zzgb() {
        ActivityInfo receiverInfo;
        try {
            this.zzHc.cancel(zziB());
            if (zzgI().zzhY() <= 0 || (receiverInfo = getContext().getPackageManager().getReceiverInfo(new ComponentName(getContext(), (Class<?>) AnalyticsReceiver.class), 2)) == null || !receiverInfo.enabled) {
                return;
            }
            zzaF("Receiver registered. Using alarm for local dispatch.");
            this.zzHa = true;
        } catch (PackageManager.NameNotFoundException e) {
        }
    }

    public void zziA() {
        zzgR();
        com.google.android.gms.common.internal.zzv.zza(zziz(), "Receiver not registered");
        long jZzhY = zzgI().zzhY();
        if (jZzhY > 0) {
            cancel();
            long jElapsedRealtime = zzgG().elapsedRealtime() + jZzhY;
            this.zzHb = true;
            this.zzHc.setInexactRepeating(2, jElapsedRealtime, 0L, zziB());
        }
    }

    public boolean zziz() {
        return this.zzHa;
    }
}