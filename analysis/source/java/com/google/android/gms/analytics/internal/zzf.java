package com.google.android.gms.analytics.internal;

import android.content.Context;
import com.google.android.gms.analytics.GoogleAnalytics;
import com.google.android.gms.internal.zzht;
import com.google.android.gms.internal.zzhv;
import com.google.android.gms.internal.zzkk;

/* JADX INFO: loaded from: classes.dex */
public class zzf {
    private final Context zzFV;
    private final Context zzoh;

    public zzf(Context context) {
        com.google.android.gms.common.internal.zzv.zzr(context);
        Context applicationContext = context.getApplicationContext();
        com.google.android.gms.common.internal.zzv.zzb(applicationContext, "Application context can't be null");
        this.zzoh = applicationContext;
        this.zzFV = applicationContext;
    }

    public Context getApplicationContext() {
        return this.zzoh;
    }

    protected zzkk zzK(Context context) {
        return zzkk.zzak(context);
    }

    protected zzt zza(zze zzeVar) {
        return new zzt(zzeVar);
    }

    protected zzj zzb(zze zzeVar) {
        return new zzj(zzeVar);
    }

    protected zza zzc(zze zzeVar) {
        return new zza(zzeVar);
    }

    protected zzm zzd(zze zzeVar) {
        return new zzm(zzeVar);
    }

    protected zzam zze(zze zzeVar) {
        return new zzam(zzeVar);
    }

    protected zzae zzf(zze zzeVar) {
        return new zzae(zzeVar);
    }

    protected zzq zzg(zze zzeVar) {
        return new zzq(zzeVar);
    }

    public Context zzgT() {
        return this.zzFV;
    }

    protected zzht zzh(zze zzeVar) {
        return zzhv.zznd();
    }

    protected GoogleAnalytics zzi(zze zzeVar) {
        return new GoogleAnalytics(zzeVar);
    }

    zzk zzj(zze zzeVar) {
        return new zzk(zzeVar, this);
    }

    zzaf zzk(zze zzeVar) {
        return new zzaf(zzeVar);
    }

    protected zzb zzl(zze zzeVar) {
        return new zzb(zzeVar, this);
    }

    public zzi zzm(zze zzeVar) {
        return new zzi(zzeVar);
    }

    public zzag zzn(zze zzeVar) {
        return new zzag(zzeVar);
    }

    public zzh zzo(zze zzeVar) {
        return new zzh(zzeVar);
    }

    public zzu zzp(zze zzeVar) {
        return new zzu(zzeVar);
    }

    public zzah zzq(zze zzeVar) {
        return new zzah(zzeVar);
    }
}