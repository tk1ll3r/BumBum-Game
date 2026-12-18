package com.google.android.gms.internal;

import android.net.Uri;
import android.text.TextUtils;
import android.util.LogPrinter;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.Iterator;

/* JADX INFO: loaded from: classes.dex */
public final class zzkf implements zzkm {
    private static final Uri zzavU;
    private final LogPrinter zzavV = new LogPrinter(4, "GA/LogCatTransport");

    static {
        Uri.Builder builder = new Uri.Builder();
        builder.scheme("uri");
        builder.authority("local");
        zzavU = builder.build();
    }

    @Override // com.google.android.gms.internal.zzkm
    public void zzb(zzkg zzkgVar) {
        ArrayList arrayList = new ArrayList(zzkgVar.zzua());
        Collections.sort(arrayList, new Comparator<zzki>() { // from class: com.google.android.gms.internal.zzkf.1
            @Override // java.util.Comparator
            /* JADX INFO: renamed from: zza, reason: merged with bridge method [inline-methods] */
            public int compare(zzki zzkiVar, zzki zzkiVar2) {
                return zzkiVar.getClass().getCanonicalName().compareTo(zzkiVar2.getClass().getCanonicalName());
            }
        });
        StringBuilder sb = new StringBuilder();
        Iterator it = arrayList.iterator();
        while (it.hasNext()) {
            String string = ((zzki) it.next()).toString();
            if (!TextUtils.isEmpty(string)) {
                if (sb.length() != 0) {
                    sb.append(", ");
                }
                sb.append(string);
            }
        }
        this.zzavV.println(sb.toString());
    }

    @Override // com.google.android.gms.internal.zzkm
    public Uri zzfR() {
        return zzavU;
    }
}