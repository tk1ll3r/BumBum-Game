package com.google.android.gms.internal;

import android.text.TextUtils;
import java.util.HashMap;

/* JADX INFO: loaded from: classes.dex */
public final class zzkt extends zzki<zzkt> {
    private String mCategory;
    private long zzahF;
    private String zzawK;
    private String zzso;

    public String getAction() {
        return this.zzso;
    }

    public String getLabel() {
        return this.zzawK;
    }

    public long getValue() {
        return this.zzahF;
    }

    public String toString() {
        HashMap map = new HashMap();
        map.put("category", this.mCategory);
        map.put("action", this.zzso);
        map.put("label", this.zzawK);
        map.put("value", Long.valueOf(this.zzahF));
        return zzu(map);
    }

    public void zzL(long j) {
        this.zzahF = j;
    }

    @Override // com.google.android.gms.internal.zzki
    public void zza(zzkt zzktVar) {
        if (!TextUtils.isEmpty(this.mCategory)) {
            zzktVar.zzda(this.mCategory);
        }
        if (!TextUtils.isEmpty(this.zzso)) {
            zzktVar.zzdb(this.zzso);
        }
        if (!TextUtils.isEmpty(this.zzawK)) {
            zzktVar.zzdc(this.zzawK);
        }
        if (this.zzahF != 0) {
            zzktVar.zzL(this.zzahF);
        }
    }

    public void zzda(String str) {
        this.mCategory = str;
    }

    public void zzdb(String str) {
        this.zzso = str;
    }

    public void zzdc(String str) {
        this.zzawK = str;
    }

    public String zzuI() {
        return this.mCategory;
    }
}