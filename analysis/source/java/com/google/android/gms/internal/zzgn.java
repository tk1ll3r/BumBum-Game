package com.google.android.gms.internal;

import java.util.Collections;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public final class zzgn extends zzki<zzgn> {
    private Map<Integer, Double> zzFe = new HashMap(4);

    public String toString() {
        HashMap map = new HashMap();
        for (Map.Entry<Integer, Double> entry : this.zzFe.entrySet()) {
            map.put("metric" + entry.getKey(), entry.getValue());
        }
        return zzu(map);
    }

    @Override // com.google.android.gms.internal.zzki
    public void zza(zzgn zzgnVar) {
        zzgnVar.zzFe.putAll(this.zzFe);
    }

    public Map<Integer, Double> zzgi() {
        return Collections.unmodifiableMap(this.zzFe);
    }
}