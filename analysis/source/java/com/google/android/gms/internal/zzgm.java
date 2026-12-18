package com.google.android.gms.internal;

import java.util.Collections;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public final class zzgm extends zzki<zzgm> {
    private Map<Integer, String> zzFd = new HashMap(4);

    public String toString() {
        HashMap map = new HashMap();
        for (Map.Entry<Integer, String> entry : this.zzFd.entrySet()) {
            map.put("dimension" + entry.getKey(), entry.getValue());
        }
        return zzu(map);
    }

    @Override // com.google.android.gms.internal.zzki
    public void zza(zzgm zzgmVar) {
        zzgmVar.zzFd.putAll(this.zzFd);
    }

    public Map<Integer, String> zzgh() {
        return Collections.unmodifiableMap(this.zzFd);
    }
}