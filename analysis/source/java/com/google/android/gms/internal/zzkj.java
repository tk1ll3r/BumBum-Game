package com.google.android.gms.internal;

import com.google.android.gms.common.internal.zzv;
import com.google.android.gms.internal.zzkj;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public abstract class zzkj<T extends zzkj> {
    private final zzkk zzawh;
    protected final zzkg zzawi;
    private final List<zzkh> zzawj;

    protected zzkj(zzkk zzkkVar, zzht zzhtVar) {
        zzv.zzr(zzkkVar);
        this.zzawh = zzkkVar;
        this.zzawj = new ArrayList();
        zzkg zzkgVar = new zzkg(this, zzhtVar);
        zzkgVar.zzuj();
        this.zzawi = zzkgVar;
    }

    protected void zza(zzkg zzkgVar) {
    }

    protected void zzd(zzkg zzkgVar) {
        Iterator<zzkh> it = this.zzawj.iterator();
        while (it.hasNext()) {
            it.next().zza(this, zzkgVar);
        }
    }

    public zzkg zzfP() {
        zzkg zzkgVarZztZ = this.zzawi.zztZ();
        zzd(zzkgVarZztZ);
        return zzkgVarZztZ;
    }

    protected zzkk zzuh() {
        return this.zzawh;
    }

    public zzkg zzuk() {
        return this.zzawi;
    }

    public List<zzkm> zzul() {
        return this.zzawi.zzub();
    }
}