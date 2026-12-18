package com.google.android.gms.internal;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
class zznv implements Cloneable {
    private zznt<?, ?> zzaNP;
    private Object zzaNQ;
    private List<zzoa> zzaNR = new ArrayList();

    zznv() {
    }

    private byte[] toByteArray() throws IOException {
        byte[] bArr = new byte[zzc()];
        zza(zznr.zzw(bArr));
        return bArr;
    }

    public boolean equals(Object o) {
        if (o == this) {
            return true;
        }
        if (!(o instanceof zznv)) {
            return false;
        }
        zznv zznvVar = (zznv) o;
        if (this.zzaNQ == null || zznvVar.zzaNQ == null) {
            if (this.zzaNR != null && zznvVar.zzaNR != null) {
                return this.zzaNR.equals(zznvVar.zzaNR);
            }
            try {
                return Arrays.equals(toByteArray(), zznvVar.toByteArray());
            } catch (IOException e) {
                throw new IllegalStateException(e);
            }
        }
        if (this.zzaNP != zznvVar.zzaNP) {
            return false;
        }
        if (!this.zzaNP.zzaNJ.isArray()) {
            return this.zzaNQ.equals(zznvVar.zzaNQ);
        }
        if (this.zzaNQ instanceof byte[]) {
            return Arrays.equals((byte[]) this.zzaNQ, (byte[]) zznvVar.zzaNQ);
        }
        if (this.zzaNQ instanceof int[]) {
            return Arrays.equals((int[]) this.zzaNQ, (int[]) zznvVar.zzaNQ);
        }
        if (this.zzaNQ instanceof long[]) {
            return Arrays.equals((long[]) this.zzaNQ, (long[]) zznvVar.zzaNQ);
        }
        if (this.zzaNQ instanceof float[]) {
            return Arrays.equals((float[]) this.zzaNQ, (float[]) zznvVar.zzaNQ);
        }
        if (this.zzaNQ instanceof double[]) {
            return Arrays.equals((double[]) this.zzaNQ, (double[]) zznvVar.zzaNQ);
        }
        return this.zzaNQ instanceof boolean[] ? Arrays.equals((boolean[]) this.zzaNQ, (boolean[]) zznvVar.zzaNQ) : Arrays.deepEquals((Object[]) this.zzaNQ, (Object[]) zznvVar.zzaNQ);
    }

    public int hashCode() {
        try {
            return Arrays.hashCode(toByteArray()) + 527;
        } catch (IOException e) {
            throw new IllegalStateException(e);
        }
    }

    void zza(zznr zznrVar) throws IOException {
        if (this.zzaNQ != null) {
            this.zzaNP.zza(this.zzaNQ, zznrVar);
            return;
        }
        Iterator<zzoa> it = this.zzaNR.iterator();
        while (it.hasNext()) {
            it.next().zza(zznrVar);
        }
    }

    int zzc() {
        int iZzc = 0;
        if (this.zzaNQ != null) {
            return this.zzaNP.zzM(this.zzaNQ);
        }
        Iterator<zzoa> it = this.zzaNR.iterator();
        while (true) {
            int i = iZzc;
            if (!it.hasNext()) {
                return i;
            }
            iZzc = it.next().zzc() + i;
        }
    }

    /* JADX INFO: renamed from: zzzT, reason: merged with bridge method [inline-methods] */
    public final zznv clone() {
        zznv zznvVar = new zznv();
        try {
            zznvVar.zzaNP = this.zzaNP;
            if (this.zzaNR == null) {
                zznvVar.zzaNR = null;
            } else {
                zznvVar.zzaNR.addAll(this.zzaNR);
            }
            if (this.zzaNQ != null) {
                if (this.zzaNQ instanceof zzny) {
                    zznvVar.zzaNQ = ((zzny) this.zzaNQ).clone();
                } else if (this.zzaNQ instanceof byte[]) {
                    zznvVar.zzaNQ = ((byte[]) this.zzaNQ).clone();
                } else if (this.zzaNQ instanceof byte[][]) {
                    byte[][] bArr = (byte[][]) this.zzaNQ;
                    byte[][] bArr2 = new byte[bArr.length][];
                    zznvVar.zzaNQ = bArr2;
                    for (int i = 0; i < bArr.length; i++) {
                        bArr2[i] = (byte[]) bArr[i].clone();
                    }
                } else if (this.zzaNQ instanceof boolean[]) {
                    zznvVar.zzaNQ = ((boolean[]) this.zzaNQ).clone();
                } else if (this.zzaNQ instanceof int[]) {
                    zznvVar.zzaNQ = ((int[]) this.zzaNQ).clone();
                } else if (this.zzaNQ instanceof long[]) {
                    zznvVar.zzaNQ = ((long[]) this.zzaNQ).clone();
                } else if (this.zzaNQ instanceof float[]) {
                    zznvVar.zzaNQ = ((float[]) this.zzaNQ).clone();
                } else if (this.zzaNQ instanceof double[]) {
                    zznvVar.zzaNQ = ((double[]) this.zzaNQ).clone();
                } else if (this.zzaNQ instanceof zzny[]) {
                    zzny[] zznyVarArr = (zzny[]) this.zzaNQ;
                    zzny[] zznyVarArr2 = new zzny[zznyVarArr.length];
                    zznvVar.zzaNQ = zznyVarArr2;
                    for (int i2 = 0; i2 < zznyVarArr.length; i2++) {
                        zznyVarArr2[i2] = zznyVarArr[i2].clone();
                    }
                }
            }
            return zznvVar;
        } catch (CloneNotSupportedException e) {
            throw new AssertionError(e);
        }
    }
}