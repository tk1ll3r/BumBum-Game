package com.google.android.gms.internal;

import android.text.TextUtils;
import java.util.HashMap;

/* JADX INFO: loaded from: classes.dex */
public final class zzkp extends zzki<zzkp> {
    private String zzHY;
    private String zzHZ;
    private String zzawA;
    private String zzawz;

    public void setAppId(String value) {
        this.zzawz = value;
    }

    public void setAppInstallerId(String value) {
        this.zzawA = value;
    }

    public void setAppName(String value) {
        this.zzHY = value;
    }

    public void setAppVersion(String value) {
        this.zzHZ = value;
    }

    public String toString() {
        HashMap map = new HashMap();
        map.put("appName", this.zzHY);
        map.put("appVersion", this.zzHZ);
        map.put("appId", this.zzawz);
        map.put("appInstallerId", this.zzawA);
        return zzu(map);
    }

    @Override // com.google.android.gms.internal.zzki
    public void zza(zzkp zzkpVar) {
        if (!TextUtils.isEmpty(this.zzHY)) {
            zzkpVar.setAppName(this.zzHY);
        }
        if (!TextUtils.isEmpty(this.zzHZ)) {
            zzkpVar.setAppVersion(this.zzHZ);
        }
        if (!TextUtils.isEmpty(this.zzawz)) {
            zzkpVar.setAppId(this.zzawz);
        }
        if (TextUtils.isEmpty(this.zzawA)) {
            return;
        }
        zzkpVar.setAppInstallerId(this.zzawA);
    }

    public String zziE() {
        return this.zzHY;
    }

    public String zziG() {
        return this.zzHZ;
    }

    public String zzqT() {
        return this.zzawz;
    }

    public String zzus() {
        return this.zzawA;
    }
}