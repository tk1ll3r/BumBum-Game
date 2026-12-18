package com.google.android.gms.analytics.internal;

import com.google.android.gms.internal.zzkp;

/* JADX INFO: loaded from: classes.dex */
public class zzj extends zzd {
    private final zzkp zzGq;

    zzj(zze zzeVar) {
        super(zzeVar);
        this.zzGq = new zzkp();
    }

    public void zzfW() {
        zzam zzamVarZzga = zzga();
        String strZziE = zzamVarZzga.zziE();
        if (strZziE != null) {
            this.zzGq.setAppName(strZziE);
        }
        String strZziG = zzamVarZzga.zziG();
        if (strZziG != null) {
            this.zzGq.setAppVersion(strZziG);
        }
    }

    @Override // com.google.android.gms.analytics.internal.zzd
    protected void zzgb() {
        zzgJ().zzum().zza(this.zzGq);
        zzfW();
    }

    public zzkp zzhq() {
        zzgR();
        return this.zzGq;
    }
}