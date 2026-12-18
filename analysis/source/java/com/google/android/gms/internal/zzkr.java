package com.google.android.gms.internal;

import android.text.TextUtils;
import java.util.HashMap;

/* JADX INFO: loaded from: classes.dex */
public final class zzkr extends zzki<zzkr> {
    private String zzMf;
    public int zzawH;
    public int zzawI;
    public int zzawJ;
    public int zzvR;
    public int zzvS;

    public String getLanguage() {
        return this.zzMf;
    }

    public void setLanguage(String language) {
        this.zzMf = language;
    }

    public String toString() {
        HashMap map = new HashMap();
        map.put("language", this.zzMf);
        map.put("screenColors", Integer.valueOf(this.zzawH));
        map.put("screenWidth", Integer.valueOf(this.zzvR));
        map.put("screenHeight", Integer.valueOf(this.zzvS));
        map.put("viewportWidth", Integer.valueOf(this.zzawI));
        map.put("viewportHeight", Integer.valueOf(this.zzawJ));
        return zzu(map);
    }

    @Override // com.google.android.gms.internal.zzki
    public void zza(zzkr zzkrVar) {
        if (this.zzawH != 0) {
            zzkrVar.zzgD(this.zzawH);
        }
        if (this.zzvR != 0) {
            zzkrVar.zzgE(this.zzvR);
        }
        if (this.zzvS != 0) {
            zzkrVar.zzgF(this.zzvS);
        }
        if (this.zzawI != 0) {
            zzkrVar.zzgG(this.zzawI);
        }
        if (this.zzawJ != 0) {
            zzkrVar.zzgH(this.zzawJ);
        }
        if (TextUtils.isEmpty(this.zzMf)) {
            return;
        }
        zzkrVar.setLanguage(this.zzMf);
    }

    public void zzgD(int i) {
        this.zzawH = i;
    }

    public void zzgE(int i) {
        this.zzvR = i;
    }

    public void zzgF(int i) {
        this.zzvS = i;
    }

    public void zzgG(int i) {
        this.zzawI = i;
    }

    public void zzgH(int i) {
        this.zzawJ = i;
    }

    public int zzuA() {
        return this.zzvR;
    }

    public int zzuB() {
        return this.zzvS;
    }

    public int zzuC() {
        return this.zzawI;
    }

    public int zzuD() {
        return this.zzawJ;
    }

    public int zzuz() {
        return this.zzawH;
    }
}