package com.google.android.gms.analytics.internal;

/* JADX INFO: loaded from: classes.dex */
public abstract class zzd extends zzc {
    private boolean zzFE;
    private boolean zzFF;

    protected zzd(zze zzeVar) {
        super(zzeVar);
    }

    public boolean isInitialized() {
        return this.zzFE && !this.zzFF;
    }

    public void zzfV() {
        zzgb();
        this.zzFE = true;
    }

    protected void zzgR() {
        if (!isInitialized()) {
            throw new IllegalStateException("Not initialized");
        }
    }

    protected abstract void zzgb();
}