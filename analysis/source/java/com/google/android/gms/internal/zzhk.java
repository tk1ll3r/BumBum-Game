package com.google.android.gms.internal;

import android.os.RemoteException;
import com.google.android.gms.common.api.GoogleApiClient;
import com.google.android.gms.common.api.PendingResult;
import com.google.android.gms.common.api.Status;

/* JADX INFO: loaded from: classes.dex */
public final class zzhk implements zzhj {

    private static class zza extends zzhh {
        private final com.google.android.gms.common.api.zza.zzb<Status> zzKq;

        public zza(com.google.android.gms.common.api.zza.zzb<Status> zzbVar) {
            this.zzKq = zzbVar;
        }

        @Override // com.google.android.gms.internal.zzhh, com.google.android.gms.internal.zzhn
        public void zzaW(int i) throws RemoteException {
            this.zzKq.zzj(new Status(i));
        }
    }

    @Override // com.google.android.gms.internal.zzhj
    public PendingResult<Status> zzc(GoogleApiClient googleApiClient) {
        return googleApiClient.zzb(new zzhl.zza(googleApiClient) { // from class: com.google.android.gms.internal.zzhk.1
            /* JADX INFO: Access modifiers changed from: protected */
            @Override // com.google.android.gms.common.api.zza.AbstractC0006zza
            public void zza(zzhm zzhmVar) throws RemoteException {
                zzhmVar.zzlX().zza(new zza(this));
            }
        });
    }
}