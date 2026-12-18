package com.google.android.gms.analytics;

import android.net.Uri;
import android.text.TextUtils;
import com.google.android.gms.analytics.internal.zze;
import com.google.android.gms.common.internal.zzv;
import com.google.android.gms.internal.zzgp;
import com.google.android.gms.internal.zzkg;
import com.google.android.gms.internal.zzkj;
import com.google.android.gms.internal.zzkm;
import java.util.ListIterator;

/* JADX INFO: loaded from: classes.dex */
public class zza extends zzkj<zza> {
    private final zze zzEb;
    private boolean zzEc;

    public zza(zze zzeVar) {
        super(zzeVar.zzgJ(), zzeVar.zzgG());
        this.zzEb = zzeVar;
    }

    public void enableAdvertisingIdCollection(boolean enable) {
        this.zzEc = enable;
    }

    @Override // com.google.android.gms.internal.zzkj
    protected void zza(zzkg zzkgVar) {
        zzgp zzgpVar = (zzgp) zzkgVar.zze(zzgp.class);
        if (TextUtils.isEmpty(zzgpVar.getClientId())) {
            zzgpVar.setClientId(this.zzEb.zzgY().zzhI());
        }
        if (this.zzEc && TextUtils.isEmpty(zzgpVar.zzgm())) {
            com.google.android.gms.analytics.internal.zza zzaVarZzgX = this.zzEb.zzgX();
            zzgpVar.zzaA(zzaVarZzgX.zzgr());
            zzgpVar.zzE(zzaVarZzgX.zzgn());
        }
    }

    public void zzat(String str) {
        zzv.zzbS(str);
        zzau(str);
        zzul().add(new zzb(this.zzEb, str));
    }

    public void zzau(String str) {
        Uri uriZzav = zzb.zzav(str);
        ListIterator<zzkm> listIterator = zzul().listIterator();
        while (listIterator.hasNext()) {
            if (uriZzav.equals(listIterator.next().zzfR())) {
                listIterator.remove();
            }
        }
    }

    zze zzfO() {
        return this.zzEb;
    }

    @Override // com.google.android.gms.internal.zzkj
    public zzkg zzfP() {
        zzkg zzkgVarZztZ = zzuk().zztZ();
        zzkgVarZztZ.zzb(this.zzEb.zzgO().zzhq());
        zzkgVarZztZ.zzb(this.zzEb.zzgP().zzix());
        zzd(zzkgVarZztZ);
        return zzkgVarZztZ;
    }
}