package com.google.android.gms.analytics;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.os.PowerManager;
import android.text.TextUtils;
import com.google.android.gms.analytics.internal.zzae;
import com.google.android.gms.analytics.internal.zzal;
import com.google.android.gms.analytics.internal.zze;
import com.google.android.gms.common.internal.zzv;

/* JADX INFO: loaded from: classes.dex */
public class CampaignTrackingReceiver extends BroadcastReceiver {
    static PowerManager.WakeLock zzEd;
    static Boolean zzEe;
    static Object zznu = new Object();

    public static boolean zzH(Context context) {
        zzv.zzr(context);
        if (zzEe != null) {
            return zzEe.booleanValue();
        }
        boolean zZza = zzal.zza(context, (Class<? extends BroadcastReceiver>) CampaignTrackingReceiver.class, true);
        zzEe = Boolean.valueOf(zZza);
        return zZza;
    }

    @Override // android.content.BroadcastReceiver
    public void onReceive(Context context, Intent intent) {
        zze zzeVarZzJ = zze.zzJ(context);
        zzae zzaeVarZzgH = zzeVarZzJ.zzgH();
        String stringExtra = intent.getStringExtra("referrer");
        String action = intent.getAction();
        zzaeVarZzgH.zza("CampaignTrackingReceiver received", action);
        if (!"com.android.vending.INSTALL_REFERRER".equals(action) || TextUtils.isEmpty(stringExtra)) {
            zzaeVarZzgH.zzaI("CampaignTrackingReceiver received unexpected intent without referrer extra");
            return;
        }
        boolean zZzI = CampaignTrackingService.zzI(context);
        if (!zZzI) {
            zzaeVarZzgH.zzaI("CampaignTrackingService not registered or disabled. Installation tracking not possible. See http://goo.gl/8Rd3yj for instructions.");
        }
        zzaw(stringExtra);
        if (zzeVarZzJ.zzgI().zzhP()) {
            zzaeVarZzgH.zzaJ("Received unexpected installation campaign on package side");
            return;
        }
        Class<? extends CampaignTrackingService> clsZzfS = zzfS();
        zzv.zzr(clsZzfS);
        Intent intent2 = new Intent(context, clsZzfS);
        intent2.putExtra("referrer", stringExtra);
        synchronized (zznu) {
            context.startService(intent2);
            if (zZzI) {
                try {
                    PowerManager powerManager = (PowerManager) context.getSystemService("power");
                    if (zzEd == null) {
                        zzEd = powerManager.newWakeLock(1, "Analytics campaign WakeLock");
                        zzEd.setReferenceCounted(false);
                    }
                    zzEd.acquire(1000L);
                } catch (SecurityException e) {
                    zzaeVarZzgH.zzaI("CampaignTrackingService service at risk of not starting. For more reliable installation campaign reports, add the WAKE_LOCK permission to your manifest. See http://goo.gl/8Rd3yj for instructions.");
                }
            }
        }
    }

    protected void zzaw(String str) {
    }

    protected Class<? extends CampaignTrackingService> zzfS() {
        return CampaignTrackingService.class;
    }
}