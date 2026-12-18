package com.google.android.gms.analytics.internal;

import android.text.TextUtils;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public class zzaa {
    private final List<Command> zzId;
    private final long zzIe;
    private final long zzIf;
    private final int zzIg;
    private final boolean zzIh;
    private final String zzIi;
    private final Map<String, String> zzvi;

    public zzaa(zzc zzcVar, Map<String, String> map, long j, boolean z) {
        this(zzcVar, map, j, z, 0L, 0, null);
    }

    public zzaa(zzc zzcVar, Map<String, String> map, long j, boolean z, long j2, int i) {
        this(zzcVar, map, j, z, j2, i, null);
    }

    public zzaa(zzc zzcVar, Map<String, String> map, long j, boolean z, long j2, int i, List<Command> list) {
        String strZza;
        String strZza2;
        com.google.android.gms.common.internal.zzv.zzr(zzcVar);
        com.google.android.gms.common.internal.zzv.zzr(map);
        this.zzIf = j;
        this.zzIh = z;
        this.zzIe = j2;
        this.zzIg = i;
        this.zzId = list != null ? list : Collections.EMPTY_LIST;
        this.zzIi = zzf(list);
        HashMap map2 = new HashMap();
        for (Map.Entry<String, String> entry : map.entrySet()) {
            if (zzg(entry.getKey()) && (strZza2 = zza(zzcVar, entry.getKey())) != null) {
                map2.put(strZza2, zzb(zzcVar, entry.getValue()));
            }
        }
        for (Map.Entry<String, String> entry2 : map.entrySet()) {
            if (!zzg(entry2.getKey()) && (strZza = zza(zzcVar, entry2.getKey())) != null) {
                map2.put(strZza, zzb(zzcVar, entry2.getValue()));
            }
        }
        if (!TextUtils.isEmpty(this.zzIi)) {
            zzal.zzb(map2, "_v", this.zzIi);
            if (this.zzIi.equals("ma4.0.0") || this.zzIi.equals("ma4.0.1")) {
                map2.remove("adid");
            }
        }
        this.zzvi = Collections.unmodifiableMap(map2);
    }

    public static zzaa zza(zzc zzcVar, zzaa zzaaVar, Map<String, String> map) {
        return new zzaa(zzcVar, map, zzaaVar.zziP(), zzaaVar.zziR(), zzaaVar.zziO(), zzaaVar.zziN(), zzaaVar.zziQ());
    }

    private static String zza(zzc zzcVar, Object obj) {
        if (obj == null) {
            return null;
        }
        String string = obj.toString();
        if (string.startsWith("&")) {
            string = string.substring(1);
        }
        int length = string.length();
        if (length > 256) {
            string = string.substring(0, 256);
            zzcVar.zzc("Hit param name is too long and will be trimmed", Integer.valueOf(length), string);
        }
        if (TextUtils.isEmpty(string)) {
            return null;
        }
        return string;
    }

    private static String zzb(zzc zzcVar, Object obj) {
        String string = obj == null ? "" : obj.toString();
        int length = string.length();
        if (length <= 8192) {
            return string;
        }
        String strSubstring = string.substring(0, 8192);
        zzcVar.zzc("Hit param value is too long and will be trimmed", Integer.valueOf(length), strSubstring);
        return strSubstring;
    }

    private static String zzf(List<Command> list) {
        String value;
        if (list == null) {
            value = null;
            break;
        }
        Iterator<Command> it = list.iterator();
        while (true) {
            if (!it.hasNext()) {
                value = null;
                break;
            }
            Command next = it.next();
            if ("appendVersion".equals(next.getId())) {
                value = next.getValue();
                break;
            }
        }
        if (TextUtils.isEmpty(value)) {
            return null;
        }
        return value;
    }

    private static boolean zzg(Object obj) {
        if (obj == null) {
            return false;
        }
        return obj.toString().startsWith("&");
    }

    private String zzm(String str, String str2) {
        com.google.android.gms.common.internal.zzv.zzbS(str);
        com.google.android.gms.common.internal.zzv.zzb(!str.startsWith("&"), "Short param name required");
        String str3 = this.zzvi.get(str);
        return str3 != null ? str3 : str2;
    }

    public String toString() {
        StringBuffer stringBuffer = new StringBuffer();
        stringBuffer.append("ht=").append(this.zzIf);
        if (this.zzIe != 0) {
            stringBuffer.append(", dbId=").append(this.zzIe);
        }
        if (this.zzIg != 0) {
            stringBuffer.append(", appUID=").append(this.zzIg);
        }
        ArrayList<String> arrayList = new ArrayList(this.zzvi.keySet());
        Collections.sort(arrayList);
        for (String str : arrayList) {
            stringBuffer.append(", ");
            stringBuffer.append(str);
            stringBuffer.append("=");
            stringBuffer.append(this.zzvi.get(str));
        }
        return stringBuffer.toString();
    }

    public Map<String, String> zzhe() {
        return this.zzvi;
    }

    public int zziN() {
        return this.zzIg;
    }

    public long zziO() {
        return this.zzIe;
    }

    public long zziP() {
        return this.zzIf;
    }

    public List<Command> zziQ() {
        return this.zzId;
    }

    public boolean zziR() {
        return this.zzIh;
    }

    public long zziS() {
        return zzal.zzaV(zzm("_s", "0"));
    }

    public String zziT() {
        return zzm("_m", "");
    }
}