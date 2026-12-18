package com.google.android.gms.internal;

import android.text.TextUtils;
import com.google.android.gms.common.internal.zzv;
import java.util.HashMap;

/* JADX INFO: loaded from: classes.dex */
public final class zzgp extends zzki<zzgp> {
    private String zzFf;
    private String zzFg;
    private String zzFh;
    private String zzFi;
    private boolean zzFj;
    private String zzFk;
    private boolean zzFl;
    private double zzFm;

    public String getClientId() {
        return this.zzFg;
    }

    public void setClientId(String clientId) {
        this.zzFg = clientId;
    }

    public void setSampleRate(double percentage) {
        zzv.zzb(percentage >= 0.0d && percentage <= 100.0d, "Sample rate must be between 0% and 100%");
        this.zzFm = percentage;
    }

    public String toString() {
        HashMap map = new HashMap();
        map.put("hitType", this.zzFf);
        map.put("clientId", this.zzFg);
        map.put("userId", this.zzFh);
        map.put("androidAdId", this.zzFi);
        map.put("AdTargetingEnabled", Boolean.valueOf(this.zzFj));
        map.put("sessionControl", this.zzFk);
        map.put("nonInteraction", Boolean.valueOf(this.zzFl));
        map.put("sampleRate", Double.valueOf(this.zzFm));
        return zzu(map);
    }

    public void zzE(boolean z) {
        this.zzFj = z;
    }

    public void zzF(boolean z) {
        this.zzFl = z;
    }

    @Override // com.google.android.gms.internal.zzki
    public void zza(zzgp zzgpVar) {
        if (!TextUtils.isEmpty(this.zzFf)) {
            zzgpVar.zzay(this.zzFf);
        }
        if (!TextUtils.isEmpty(this.zzFg)) {
            zzgpVar.setClientId(this.zzFg);
        }
        if (!TextUtils.isEmpty(this.zzFh)) {
            zzgpVar.zzaz(this.zzFh);
        }
        if (!TextUtils.isEmpty(this.zzFi)) {
            zzgpVar.zzaA(this.zzFi);
        }
        if (this.zzFj) {
            zzgpVar.zzE(true);
        }
        if (!TextUtils.isEmpty(this.zzFk)) {
            zzgpVar.zzaB(this.zzFk);
        }
        if (this.zzFl) {
            zzgpVar.zzF(this.zzFl);
        }
        if (this.zzFm != 0.0d) {
            zzgpVar.setSampleRate(this.zzFm);
        }
    }

    public void zzaA(String str) {
        this.zzFi = str;
    }

    public void zzaB(String str) {
        this.zzFk = str;
    }

    public void zzay(String str) {
        this.zzFf = str;
    }

    public void zzaz(String str) {
        this.zzFh = str;
    }

    public String zzgk() {
        return this.zzFf;
    }

    public String zzgl() {
        return this.zzFh;
    }

    public String zzgm() {
        return this.zzFi;
    }

    public boolean zzgn() {
        return this.zzFj;
    }

    public String zzgo() {
        return this.zzFk;
    }

    public boolean zzgp() {
        return this.zzFl;
    }

    public double zzgq() {
        return this.zzFm;
    }
}