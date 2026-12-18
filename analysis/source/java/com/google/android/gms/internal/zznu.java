package com.google.android.gms.internal;

/* JADX INFO: loaded from: classes.dex */
class zznu implements Cloneable {
    private static final zznv zzaNL = new zznv();
    private int mSize;
    private boolean zzaNM;
    private int[] zzaNN;
    private zznv[] zzaNO;

    public zznu() {
        this(10);
    }

    public zznu(int i) {
        this.zzaNM = false;
        int iIdealIntArraySize = idealIntArraySize(i);
        this.zzaNN = new int[iIdealIntArraySize];
        this.zzaNO = new zznv[iIdealIntArraySize];
        this.mSize = 0;
    }

    private void gc() {
        int i = this.mSize;
        int[] iArr = this.zzaNN;
        zznv[] zznvVarArr = this.zzaNO;
        int i2 = 0;
        for (int i3 = 0; i3 < i; i3++) {
            zznv zznvVar = zznvVarArr[i3];
            if (zznvVar != zzaNL) {
                if (i3 != i2) {
                    iArr[i2] = iArr[i3];
                    zznvVarArr[i2] = zznvVar;
                    zznvVarArr[i3] = null;
                }
                i2++;
            }
        }
        this.zzaNM = false;
        this.mSize = i2;
    }

    private int idealByteArraySize(int need) {
        for (int i = 4; i < 32; i++) {
            if (need <= (1 << i) - 12) {
                return (1 << i) - 12;
            }
        }
        return need;
    }

    private int idealIntArraySize(int need) {
        return idealByteArraySize(need * 4) / 4;
    }

    private boolean zza(int[] iArr, int[] iArr2, int i) {
        for (int i2 = 0; i2 < i; i2++) {
            if (iArr[i2] != iArr2[i2]) {
                return false;
            }
        }
        return true;
    }

    private boolean zza(zznv[] zznvVarArr, zznv[] zznvVarArr2, int i) {
        for (int i2 = 0; i2 < i; i2++) {
            if (!zznvVarArr[i2].equals(zznvVarArr2[i2])) {
                return false;
            }
        }
        return true;
    }

    public boolean equals(Object o) {
        if (o == this) {
            return true;
        }
        if (!(o instanceof zznu)) {
            return false;
        }
        zznu zznuVar = (zznu) o;
        if (size() != zznuVar.size()) {
            return false;
        }
        return zza(this.zzaNN, zznuVar.zzaNN, this.mSize) && zza(this.zzaNO, zznuVar.zzaNO, this.mSize);
    }

    public int hashCode() {
        if (this.zzaNM) {
            gc();
        }
        int iHashCode = 17;
        for (int i = 0; i < this.mSize; i++) {
            iHashCode = (((iHashCode * 31) + this.zzaNN[i]) * 31) + this.zzaNO[i].hashCode();
        }
        return iHashCode;
    }

    public boolean isEmpty() {
        return size() == 0;
    }

    public int size() {
        if (this.zzaNM) {
            gc();
        }
        return this.mSize;
    }

    public zznv zzjD(int i) {
        if (this.zzaNM) {
            gc();
        }
        return this.zzaNO[i];
    }

    /* JADX INFO: renamed from: zzzS, reason: merged with bridge method [inline-methods] */
    public final zznu clone() {
        int size = size();
        zznu zznuVar = new zznu(size);
        System.arraycopy(this.zzaNN, 0, zznuVar.zzaNN, 0, size);
        for (int i = 0; i < size; i++) {
            if (this.zzaNO[i] != null) {
                zznuVar.zzaNO[i] = this.zzaNO[i].clone();
            }
        }
        zznuVar.mSize = size;
        return zznuVar;
    }
}