package com.google.android.gms.analytics.internal;

import android.app.Application;
import android.content.Context;
import com.google.android.gms.analytics.GoogleAnalytics;
import com.google.android.gms.internal.zzht;
import com.google.android.gms.internal.zzhv;
import com.google.android.gms.internal.zzkk;

/* JADX INFO: loaded from: classes.dex */
public class zze {
    private static zze zzFG;
    private final Context mContext;
    private final Context zzFH;
    private final zzq zzFI;
    private final zzae zzFJ;
    private final zzkk zzFK;
    private final zzb zzFL;
    private final zzu zzFM;
    private final zzam zzFN;
    private final zzah zzFO;
    private final GoogleAnalytics zzFP;
    private final zzm zzFQ;
    private final zza zzFR;
    private final zzj zzFS;
    private final zzt zzFT;
    private final zzht zznR;

    protected zze(zzf zzfVar) {
        Context applicationContext = zzfVar.getApplicationContext();
        com.google.android.gms.common.internal.zzv.zzb(applicationContext, "Application context can't be null");
        com.google.android.gms.common.internal.zzv.zzb(applicationContext instanceof Application, "getApplicationContext didn't return the application");
        Context contextZzgT = zzfVar.zzgT();
        com.google.android.gms.common.internal.zzv.zzr(contextZzgT);
        this.mContext = applicationContext;
        this.zzFH = contextZzgT;
        this.zznR = zzfVar.zzh(this);
        this.zzFI = zzfVar.zzg(this);
        zzae zzaeVarZzf = zzfVar.zzf(this);
        zzaeVarZzf.zzfV();
        this.zzFJ = zzaeVarZzf;
        if (zzgI().zzhP()) {
            zzgH().zzaH("Google Analytics 4.5.0/" + zzgZ() + " is starting up.");
        } else {
            zzgH().zzaH("Google Analytics 4.5.0/" + zzgZ() + " is starting up. To enable debug logging on a device run:\n  adb shell setprop log.tag.GAv4 DEBUG\n  adb logcat -s GAv4");
        }
        zzah zzahVarZzq = zzfVar.zzq(this);
        zzahVarZzq.zzfV();
        this.zzFO = zzahVarZzq;
        zzam zzamVarZze = zzfVar.zze(this);
        zzamVarZze.zzfV();
        this.zzFN = zzamVarZze;
        zzb zzbVarZzl = zzfVar.zzl(this);
        zzm zzmVarZzd = zzfVar.zzd(this);
        zza zzaVarZzc = zzfVar.zzc(this);
        zzj zzjVarZzb = zzfVar.zzb(this);
        zzt zztVarZza = zzfVar.zza(this);
        zzkk zzkkVarZzK = zzfVar.zzK(applicationContext);
        zzkkVarZzK.zza(zzgS());
        this.zzFK = zzkkVarZzK;
        GoogleAnalytics googleAnalyticsZzi = zzfVar.zzi(this);
        zzmVarZzd.zzfV();
        this.zzFQ = zzmVarZzd;
        zzaVarZzc.zzfV();
        this.zzFR = zzaVarZzc;
        zzjVarZzb.zzfV();
        this.zzFS = zzjVarZzb;
        zztVarZza.zzfV();
        this.zzFT = zztVarZza;
        zzu zzuVarZzp = zzfVar.zzp(this);
        zzuVarZzp.zzfV();
        this.zzFM = zzuVarZzp;
        zzbVarZzl.zzfV();
        this.zzFL = zzbVarZzl;
        if (zzgI().zzhP()) {
            zzgH().zzb("Device AnalyticsService version", zzfZ().zzgy());
        }
        googleAnalyticsZzi.zzfV();
        this.zzFP = googleAnalyticsZzi;
        zzbVarZzl.start();
    }

    public static zze zzJ(Context context) {
        com.google.android.gms.common.internal.zzv.zzr(context);
        if (zzFG == null) {
            synchronized (zze.class) {
                if (zzFG == null) {
                    zzht zzhtVarZznd = zzhv.zznd();
                    long jElapsedRealtime = zzhtVarZznd.elapsedRealtime();
                    zze zzeVar = new zze(new zzf(context.getApplicationContext()));
                    zzFG = zzeVar;
                    GoogleAnalytics.zzfX();
                    long jElapsedRealtime2 = zzhtVarZznd.elapsedRealtime() - jElapsedRealtime;
                    long jLongValue = zzx.zzHT.get().longValue();
                    if (jElapsedRealtime2 > jLongValue) {
                        zzeVar.zzgH().zzc("Slow initialization (ms)", Long.valueOf(jElapsedRealtime2), Long.valueOf(jLongValue));
                    }
                }
            }
        }
        return zzFG;
    }

    private void zza(zzd zzdVar) {
        com.google.android.gms.common.internal.zzv.zzb(zzdVar, "Analytics service not created/initialized");
        com.google.android.gms.common.internal.zzv.zzb(zzdVar.isInitialized(), "Analytics service not initialized");
    }

    static int zzgZ() {
        return 7327;
    }

    public Context getContext() {
        return this.mContext;
    }

    public zzb zzfZ() {
        zza(this.zzFL);
        return this.zzFL;
    }

    public void zzgF() {
        zzkk.zzgF();
    }

    public zzht zzgG() {
        return this.zznR;
    }

    public zzae zzgH() {
        zza(this.zzFJ);
        return this.zzFJ;
    }

    public zzq zzgI() {
        return this.zzFI;
    }

    public zzkk zzgJ() {
        com.google.android.gms.common.internal.zzv.zzr(this.zzFK);
        return this.zzFK;
    }

    public zzu zzgK() {
        zza(this.zzFM);
        return this.zzFM;
    }

    public zzah zzgL() {
        zza(this.zzFO);
        return this.zzFO;
    }

    public zzj zzgO() {
        zza(this.zzFS);
        return this.zzFS;
    }

    public zzt zzgP() {
        return this.zzFT;
    }

    protected Thread.UncaughtExceptionHandler zzgS() {
        return new Thread.UncaughtExceptionHandler() { // from class: com.google.android.gms.analytics.internal.zze.1
            @Override // java.lang.Thread.UncaughtExceptionHandler
            public void uncaughtException(Thread thread, Throwable error) {
                zzae zzaeVarZzgU = zze.this.zzgU();
                if (zzaeVarZzgU != null) {
                    zzaeVarZzgU.zze("Job execution failed", error);
                }
            }
        };
    }

    public Context zzgT() {
        return this.zzFH;
    }

    public zzae zzgU() {
        return this.zzFJ;
    }

    public GoogleAnalytics zzgV() {
        com.google.android.gms.common.internal.zzv.zzr(this.zzFP);
        com.google.android.gms.common.internal.zzv.zzb(this.zzFP.isInitialized(), "Analytics instance not initialized");
        return this.zzFP;
    }

    public zzah zzgW() {
        if (this.zzFO == null || !this.zzFO.isInitialized()) {
            return null;
        }
        return this.zzFO;
    }

    public zza zzgX() {
        zza(this.zzFR);
        return this.zzFR;
    }

    public zzm zzgY() {
        zza(this.zzFQ);
        return this.zzFQ;
    }

    public zzam zzga() {
        zza(this.zzFN);
        return this.zzFN;
    }
}