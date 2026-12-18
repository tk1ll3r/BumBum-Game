package com.google.android.gms.internal;

import com.google.android.gms.internal.zzns;
import java.io.IOException;
import java.lang.reflect.Array;

/* JADX INFO: loaded from: classes.dex */
public class zznt<M extends zzns<M>, T> {
    public final int tag;
    protected final int type;
    protected final Class<T> zzaNJ;
    protected final boolean zzaNK;

    int zzM(Object obj) {
        return this.zzaNK ? zzN(obj) : zzO(obj);
    }

    protected int zzN(Object obj) {
        int iZzO = 0;
        int length = Array.getLength(obj);
        for (int i = 0; i < length; i++) {
            if (Array.get(obj, i) != null) {
                iZzO += zzO(Array.get(obj, i));
            }
        }
        return iZzO;
    }

    protected int zzO(Object obj) {
        int iZzjG = zzob.zzjG(this.tag);
        switch (this.type) {
            case 10:
                return zznr.zzb(iZzjG, (zzny) obj);
            case 11:
                return zznr.zzc(iZzjG, (zzny) obj);
            default:
                throw new IllegalArgumentException("Unknown type " + this.type);
        }
    }

    void zza(Object obj, zznr zznrVar) throws IOException {
        if (this.zzaNK) {
            zzc(obj, zznrVar);
        } else {
            zzb(obj, zznrVar);
        }
    }

    protected void zzb(Object obj, zznr zznrVar) {
        try {
            zznrVar.zzjy(this.tag);
            switch (this.type) {
                case 10:
                    int iZzjG = zzob.zzjG(this.tag);
                    zznrVar.zzb((zzny) obj);
                    zznrVar.zzB(iZzjG, 4);
                    return;
                case 11:
                    zznrVar.zzc((zzny) obj);
                    return;
                default:
                    throw new IllegalArgumentException("Unknown type " + this.type);
            }
        } catch (IOException e) {
            throw new IllegalStateException(e);
        }
    }

    protected void zzc(Object obj, zznr zznrVar) {
        int length = Array.getLength(obj);
        for (int i = 0; i < length; i++) {
            Object obj2 = Array.get(obj, i);
            if (obj2 != null) {
                zzb(obj2, zznrVar);
            }
        }
    }
}