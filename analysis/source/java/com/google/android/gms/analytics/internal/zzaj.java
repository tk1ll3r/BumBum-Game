package com.google.android.gms.analytics.internal;

/* JADX INFO: loaded from: classes.dex */
public class zzaj extends zzp<zzak> {

    private static class zza extends zzc implements zzp.zza<zzak> {
        private final zzak zzIH;

        public zza(zze zzeVar) {
            super(zzeVar);
            this.zzIH = new zzak();
        }

        @Override // com.google.android.gms.analytics.internal.zzp.zza
        public void zzc(String str, int i) {
            if ("ga_sessionTimeout".equals(str)) {
                this.zzIH.zzIJ = i;
            } else {
                zzd("int configuration name not recognized", str);
            }
        }

        @Override // com.google.android.gms.analytics.internal.zzp.zza
        public void zzc(String str, boolean z) {
            if ("ga_autoActivityTracking".equals(str)) {
                this.zzIH.zzIK = z ? 1 : 0;
                return;
            }
            if ("ga_anonymizeIp".equals(str)) {
                this.zzIH.zzIL = z ? 1 : 0;
            } else if (!"ga_reportUncaughtExceptions".equals(str)) {
                zzd("bool configuration name not recognized", str);
            } else {
                this.zzIH.zzIM = z ? 1 : 0;
            }
        }

        @Override // com.google.android.gms.analytics.internal.zzp.zza
        public void zzj(String str, String str2) {
            this.zzIH.zzIN.put(str, str2);
        }

        @Override // com.google.android.gms.analytics.internal.zzp.zza
        /* JADX INFO: renamed from: zzjq, reason: merged with bridge method [inline-methods] */
        public zzak zzhO() {
            return this.zzIH;
        }

        @Override // com.google.android.gms.analytics.internal.zzp.zza
        public void zzk(String str, String str2) {
            if ("ga_trackingId".equals(str)) {
                this.zzIH.zzEm = str2;
                return;
            }
            if (!"ga_sampleFrequency".equals(str)) {
                zzd("string configuration name not recognized", str);
                return;
            }
            try {
                this.zzIH.zzII = Double.parseDouble(str2);
            } catch (NumberFormatException e) {
                zzc("Error parsing ga_sampleFrequency value", str2, e);
            }
        }
    }

    public zzaj(zze zzeVar) {
        super(zzeVar, new zza(zzeVar));
    }
}