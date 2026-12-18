package com.google.android.gms.internal;

import android.text.TextUtils;
import android.util.Log;
import com.google.android.gms.common.internal.zzv;
import java.util.HashMap;
import java.util.UUID;

/* JADX INFO: loaded from: classes.dex */
public final class zzkv extends zzki<zzkv> {
    private String zzawM;
    private int zzawN;
    private int zzawO;
    private String zzawP;
    private String zzawQ;
    private boolean zzawR;
    private boolean zzawS;
    private boolean zzawT;

    public zzkv() {
        this(false);
    }

    public zzkv(boolean z) {
        this(z, zzuK());
    }

    public zzkv(boolean z, int i) {
        zzv.zzaR(i);
        this.zzawN = i;
        this.zzawS = z;
    }

    static int zzuK() {
        UUID uuidRandomUUID = UUID.randomUUID();
        int leastSignificantBits = (int) (uuidRandomUUID.getLeastSignificantBits() & 2147483647L);
        if (leastSignificantBits != 0) {
            return leastSignificantBits;
        }
        int mostSignificantBits = (int) (uuidRandomUUID.getMostSignificantBits() & 2147483647L);
        if (mostSignificantBits != 0) {
            return mostSignificantBits;
        }
        Log.e("GAv4", "UUID.randomUUID() returned 0.");
        return Integer.MAX_VALUE;
    }

    private void zzuR() {
        if (this.zzawT) {
            throw new IllegalStateException("ScreenViewInfo is immutable");
        }
    }

    public void setScreenName(String screenName) {
        zzuR();
        this.zzawM = screenName;
    }

    public String toString() {
        HashMap map = new HashMap();
        map.put("screenName", this.zzawM);
        map.put("interstitial", Boolean.valueOf(this.zzawR));
        map.put("automatic", Boolean.valueOf(this.zzawS));
        map.put("screenId", Integer.valueOf(this.zzawN));
        map.put("referrerScreenId", Integer.valueOf(this.zzawO));
        map.put("referrerScreenName", this.zzawP);
        map.put("referrerUri", this.zzawQ);
        return zzu(map);
    }

    public int zzaJ() {
        return this.zzawN;
    }

    public void zzac(boolean z) {
        zzuR();
        this.zzawS = z;
    }

    public void zzad(boolean z) {
        zzuR();
        this.zzawR = z;
    }

    @Override // com.google.android.gms.internal.zzki
    /* JADX INFO: renamed from: zzc, reason: merged with bridge method [inline-methods] */
    public void zza(zzkv zzkvVar) {
        if (!TextUtils.isEmpty(this.zzawM)) {
            zzkvVar.setScreenName(this.zzawM);
        }
        if (this.zzawN != 0) {
            zzkvVar.zzgI(this.zzawN);
        }
        if (this.zzawO != 0) {
            zzkvVar.zzgJ(this.zzawO);
        }
        if (!TextUtils.isEmpty(this.zzawP)) {
            zzkvVar.zzdd(this.zzawP);
        }
        if (!TextUtils.isEmpty(this.zzawQ)) {
            zzkvVar.zzde(this.zzawQ);
        }
        if (this.zzawR) {
            zzkvVar.zzad(this.zzawR);
        }
        if (this.zzawS) {
            zzkvVar.zzac(this.zzawS);
        }
    }

    public void zzdd(String str) {
        zzuR();
        this.zzawP = str;
    }

    public void zzde(String str) {
        zzuR();
        if (TextUtils.isEmpty(str)) {
            this.zzawQ = null;
        } else {
            this.zzawQ = str;
        }
    }

    public void zzgI(int i) {
        zzuR();
        this.zzawN = i;
    }

    public void zzgJ(int i) {
        zzuR();
        this.zzawO = i;
    }

    public String zzuL() {
        return this.zzawM;
    }

    public String zzuO() {
        return this.zzawQ;
    }
}