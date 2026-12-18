package com.google.android.gms.internal;

import android.text.TextUtils;
import java.util.HashMap;

/* JADX INFO: loaded from: classes.dex */
public final class zzku extends zzki<zzku> {
    public String zzadH;
    public boolean zzawL;

    public String getDescription() {
        return this.zzadH;
    }

    public void setDescription(String description) {
        this.zzadH = description;
    }

    public String toString() {
        HashMap map = new HashMap();
        map.put("description", this.zzadH);
        map.put("fatal", Boolean.valueOf(this.zzawL));
        return zzu(map);
    }

    @Override // com.google.android.gms.internal.zzki
    public void zza(zzku zzkuVar) {
        if (!TextUtils.isEmpty(this.zzadH)) {
            zzkuVar.setDescription(this.zzadH);
        }
        if (this.zzawL) {
            zzkuVar.zzab(this.zzawL);
        }
    }

    public void zzab(boolean z) {
        this.zzawL = z;
    }

    public boolean zzuJ() {
        return this.zzawL;
    }
}