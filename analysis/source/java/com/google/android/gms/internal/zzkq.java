package com.google.android.gms.internal;

import android.text.TextUtils;
import com.facebook.share.internal.ShareConstants;
import java.util.HashMap;

/* JADX INFO: loaded from: classes.dex */
public final class zzkq extends zzki<zzkq> {
    private String mName;
    private String zzGM;
    private String zzarQ;
    private String zzawB;
    private String zzawC;
    private String zzawD;
    private String zzawE;
    private String zzawF;
    private String zzawG;
    private String zzsu;

    public String getContent() {
        return this.zzsu;
    }

    public String getId() {
        return this.zzGM;
    }

    public String getName() {
        return this.mName;
    }

    public String getSource() {
        return this.zzarQ;
    }

    public void setName(String name) {
        this.mName = name;
    }

    public String toString() {
        HashMap map = new HashMap();
        map.put("name", this.mName);
        map.put(ShareConstants.FEED_SOURCE_PARAM, this.zzarQ);
        map.put("medium", this.zzawB);
        map.put("keyword", this.zzawC);
        map.put("content", this.zzsu);
        map.put(ShareConstants.WEB_DIALOG_PARAM_ID, this.zzGM);
        map.put("adNetworkId", this.zzawD);
        map.put("gclid", this.zzawE);
        map.put("dclid", this.zzawF);
        map.put("aclid", this.zzawG);
        return zzu(map);
    }

    @Override // com.google.android.gms.internal.zzki
    public void zza(zzkq zzkqVar) {
        if (!TextUtils.isEmpty(this.mName)) {
            zzkqVar.setName(this.mName);
        }
        if (!TextUtils.isEmpty(this.zzarQ)) {
            zzkqVar.zzcR(this.zzarQ);
        }
        if (!TextUtils.isEmpty(this.zzawB)) {
            zzkqVar.zzcS(this.zzawB);
        }
        if (!TextUtils.isEmpty(this.zzawC)) {
            zzkqVar.zzcT(this.zzawC);
        }
        if (!TextUtils.isEmpty(this.zzsu)) {
            zzkqVar.zzcU(this.zzsu);
        }
        if (!TextUtils.isEmpty(this.zzGM)) {
            zzkqVar.zzcV(this.zzGM);
        }
        if (!TextUtils.isEmpty(this.zzawD)) {
            zzkqVar.zzcW(this.zzawD);
        }
        if (!TextUtils.isEmpty(this.zzawE)) {
            zzkqVar.zzcX(this.zzawE);
        }
        if (!TextUtils.isEmpty(this.zzawF)) {
            zzkqVar.zzcY(this.zzawF);
        }
        if (TextUtils.isEmpty(this.zzawG)) {
            return;
        }
        zzkqVar.zzcZ(this.zzawG);
    }

    public void zzcR(String str) {
        this.zzarQ = str;
    }

    public void zzcS(String str) {
        this.zzawB = str;
    }

    public void zzcT(String str) {
        this.zzawC = str;
    }

    public void zzcU(String str) {
        this.zzsu = str;
    }

    public void zzcV(String str) {
        this.zzGM = str;
    }

    public void zzcW(String str) {
        this.zzawD = str;
    }

    public void zzcX(String str) {
        this.zzawE = str;
    }

    public void zzcY(String str) {
        this.zzawF = str;
    }

    public void zzcZ(String str) {
        this.zzawG = str;
    }

    public String zzut() {
        return this.zzawB;
    }

    public String zzuu() {
        return this.zzawC;
    }

    public String zzuv() {
        return this.zzawD;
    }

    public String zzuw() {
        return this.zzawE;
    }

    public String zzux() {
        return this.zzawF;
    }

    public String zzuy() {
        return this.zzawG;
    }
}