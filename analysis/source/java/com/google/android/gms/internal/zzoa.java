package com.google.android.gms.internal;

import java.io.IOException;
import java.util.Arrays;

/* JADX INFO: loaded from: classes.dex */
final class zzoa {
    final int tag;
    final byte[] zzaNU;

    public boolean equals(Object o) {
        if (o == this) {
            return true;
        }
        if (!(o instanceof zzoa)) {
            return false;
        }
        zzoa zzoaVar = (zzoa) o;
        return this.tag == zzoaVar.tag && Arrays.equals(this.zzaNU, zzoaVar.zzaNU);
    }

    public int hashCode() {
        return ((this.tag + 527) * 31) + Arrays.hashCode(this.zzaNU);
    }

    void zza(zznr zznrVar) throws IOException {
        zznrVar.zzjy(this.tag);
        zznrVar.zzz(this.zzaNU);
    }

    int zzc() {
        return 0 + zznr.zzjz(this.tag) + this.zzaNU.length;
    }
}