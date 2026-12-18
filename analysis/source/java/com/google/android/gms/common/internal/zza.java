package com.google.android.gms.common.internal;

import android.accounts.Account;
import android.content.Context;
import android.os.Binder;
import android.os.RemoteException;
import android.util.Log;
import com.google.android.gms.common.GooglePlayServicesUtil;

/* JADX INFO: loaded from: classes.dex */
public class zza extends zzo.zza {
    private Context mContext;
    private Account zzJc;
    int zzSR;

    public static Account zzb(zzo zzoVar) {
        Account account = null;
        if (zzoVar != null) {
            long jClearCallingIdentity = Binder.clearCallingIdentity();
            try {
                account = zzoVar.getAccount();
            } catch (RemoteException e) {
                Log.w("AccountAccessor", "Remote account accessor probably died");
            } finally {
                Binder.restoreCallingIdentity(jClearCallingIdentity);
            }
        }
        return account;
    }

    public boolean equals(Object o) {
        if (this == o) {
            return true;
        }
        if (o instanceof zza) {
            return this.zzJc.equals(((zza) o).zzJc);
        }
        return false;
    }

    @Override // com.google.android.gms.common.internal.zzo
    public Account getAccount() {
        int callingUid = Binder.getCallingUid();
        if (callingUid == this.zzSR) {
            return this.zzJc;
        }
        if (!GooglePlayServicesUtil.zzd(this.mContext, callingUid)) {
            throw new SecurityException("Caller is not GooglePlayServices");
        }
        this.zzSR = callingUid;
        return this.zzJc;
    }
}