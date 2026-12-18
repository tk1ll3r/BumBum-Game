package com.google.android.gms.analytics.internal;

import android.content.Context;
import android.database.sqlite.SQLiteException;
import android.text.TextUtils;
import android.util.Pair;
import com.facebook.share.internal.ShareConstants;
import com.google.android.gms.analytics.AnalyticsReceiver;
import com.google.android.gms.analytics.AnalyticsService;
import com.google.android.gms.analytics.CampaignTrackingReceiver;
import com.google.android.gms.analytics.CampaignTrackingService;
import com.google.android.gms.internal.zzgo;
import com.google.android.gms.internal.zzgp;
import com.google.android.gms.internal.zzkg;
import com.google.android.gms.internal.zzkk;
import com.google.android.gms.internal.zzkp;
import com.google.android.gms.internal.zzkq;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
class zzk extends zzd {
    private boolean mStarted;
    private boolean zzGA;
    private final zzi zzGr;
    private final zzag zzGs;
    private final zzaf zzGt;
    private final zzh zzGu;
    private long zzGv;
    private final zzs zzGw;
    private final zzs zzGx;
    private final zzai zzGy;
    private long zzGz;

    protected zzk(zze zzeVar, zzf zzfVar) {
        super(zzeVar);
        com.google.android.gms.common.internal.zzv.zzr(zzfVar);
        this.zzGv = Long.MIN_VALUE;
        this.zzGt = zzfVar.zzk(zzeVar);
        this.zzGr = zzfVar.zzm(zzeVar);
        this.zzGs = zzfVar.zzn(zzeVar);
        this.zzGu = zzfVar.zzo(zzeVar);
        this.zzGy = new zzai(zzgG());
        this.zzGw = new zzs(zzeVar) { // from class: com.google.android.gms.analytics.internal.zzk.1
            @Override // com.google.android.gms.analytics.internal.zzs
            public void run() {
                zzk.this.zzht();
            }
        };
        this.zzGx = new zzs(zzeVar) { // from class: com.google.android.gms.analytics.internal.zzk.2
            @Override // com.google.android.gms.analytics.internal.zzs
            public void run() {
                zzk.this.zzhu();
            }
        };
    }

    private void zza(zzg zzgVar, zzkq zzkqVar) {
        com.google.android.gms.common.internal.zzv.zzr(zzgVar);
        com.google.android.gms.common.internal.zzv.zzr(zzkqVar);
        com.google.android.gms.analytics.zza zzaVar = new com.google.android.gms.analytics.zza(zzgD());
        zzaVar.zzat(zzgVar.zzhb());
        zzaVar.enableAdvertisingIdCollection(zzgVar.zzhc());
        zzkg zzkgVarZzfP = zzaVar.zzfP();
        zzgp zzgpVar = (zzgp) zzkgVarZzfP.zze(zzgp.class);
        zzgpVar.zzay(ShareConstants.WEB_DIALOG_PARAM_DATA);
        zzgpVar.zzF(true);
        zzkgVarZzfP.zzb(zzkqVar);
        zzgo zzgoVar = (zzgo) zzkgVarZzfP.zze(zzgo.class);
        zzkp zzkpVar = (zzkp) zzkgVarZzfP.zze(zzkp.class);
        for (Map.Entry<String, String> entry : zzgVar.zzhe().entrySet()) {
            String key = entry.getKey();
            String value = entry.getValue();
            if ("an".equals(key)) {
                zzkpVar.setAppName(value);
            } else if ("av".equals(key)) {
                zzkpVar.setAppVersion(value);
            } else if ("aid".equals(key)) {
                zzkpVar.setAppId(value);
            } else if ("aiid".equals(key)) {
                zzkpVar.setAppInstallerId(value);
            } else if ("uid".equals(key)) {
                zzgpVar.zzaz(value);
            } else {
                zzgoVar.set(key, value);
            }
        }
        zzb("Sending installation campaign to", zzgVar.zzhb(), zzkqVar);
        zzkgVarZzfP.zzK(zzgL().zzjd());
        zzkgVarZzfP.zzud();
    }

    private boolean zzaM(String str) {
        return getContext().checkCallingOrSelfPermission(str) == 0;
    }

    private boolean zzhA() {
        if (this.zzGA) {
            return false;
        }
        return (!zzgI().zzhP() || zzgI().zzhQ()) && zzhG() > 0;
    }

    private void zzhB() {
        zzu zzuVarZzgK = zzgK();
        if (zzuVarZzgK.zziz() && !zzuVarZzgK.zzaK()) {
            long jZzhm = zzhm();
            if (jZzhm == 0 || Math.abs(zzgG().currentTimeMillis() - jZzhm) > zzgI().zzhZ()) {
                return;
            }
            zza("Dispatch alarm scheduled (ms)", Long.valueOf(zzgI().zzhY()));
            zzuVarZzgK.zziA();
        }
    }

    private void zzhC() {
        long jMin;
        zzhB();
        long jZzhG = zzhG();
        long jZzjf = zzgL().zzjf();
        if (jZzjf != 0) {
            jMin = jZzhG - Math.abs(zzgG().currentTimeMillis() - jZzjf);
            if (jMin <= 0) {
                jMin = Math.min(zzgI().zzhW(), jZzhG);
            }
        } else {
            jMin = Math.min(zzgI().zzhW(), jZzhG);
        }
        zza("Dispatch scheduled (ms)", Long.valueOf(jMin));
        if (!this.zzGw.zzaK()) {
            this.zzGw.zzr(jMin);
        } else {
            this.zzGw.zzs(Math.max(1L, jMin + this.zzGw.zziw()));
        }
    }

    private void zzhD() {
        zzhE();
        zzhF();
    }

    private void zzhE() {
        if (this.zzGw.zzaK()) {
            zzaF("All hits dispatched or no network/service. Going to power save mode");
        }
        this.zzGw.cancel();
    }

    private void zzhF() {
        zzu zzuVarZzgK = zzgK();
        if (zzuVarZzgK.zzaK()) {
            zzuVarZzgK.cancel();
        }
    }

    private void zzhr() {
        Context context = zzgD().getContext();
        if (!AnalyticsReceiver.zzH(context)) {
            zzaI("AnalyticsReceiver is not registered or is disabled. Register the receiver for reliable dispatching on non-Google Play devices. See http://goo.gl/8Rd3yj for instructions.");
        } else if (!AnalyticsService.zzI(context)) {
            zzaJ("AnalyticsService is not registered or is disabled. Analytics service at risk of not starting. See http://goo.gl/8Rd3yj for instructions.");
        }
        if (!CampaignTrackingReceiver.zzH(context)) {
            zzaI("CampaignTrackingReceiver is not registered, not exported or is disabled. Installation campaign tracking is not possible. See http://goo.gl/8Rd3yj for instructions.");
        } else {
            if (CampaignTrackingService.zzI(context)) {
                return;
            }
            zzaI("CampaignTrackingService is not registered or is disabled. Installation campaign tracking is not possible. See http://goo.gl/8Rd3yj for instructions.");
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void zzht() {
        zzb(new zzv() { // from class: com.google.android.gms.analytics.internal.zzk.4
            @Override // com.google.android.gms.analytics.internal.zzv
            public void zzc(Throwable th) {
                zzk.this.zzhz();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void zzhu() {
        try {
            this.zzGr.zzhl();
            zzhz();
        } catch (SQLiteException e) {
            zzd("Failed to delete stale hits", e);
        }
        this.zzGx.zzr(zzgI().zzir());
    }

    protected void onServiceConnected() {
        zzgF();
        if (zzgI().zzhP()) {
            return;
        }
        zzhw();
    }

    void start() {
        zzgR();
        com.google.android.gms.common.internal.zzv.zza(!this.mStarted, "Analytics backend already started");
        this.mStarted = true;
        if (!zzgI().zzhP()) {
            zzhr();
        }
        zzgJ().zze(new Runnable() { // from class: com.google.android.gms.analytics.internal.zzk.3
            @Override // java.lang.Runnable
            public void run() {
                zzk.this.zzhs();
            }
        });
    }

    public void zzG(boolean z) {
        zzhz();
    }

    public long zza(zzg zzgVar, boolean z) {
        long jZza;
        com.google.android.gms.common.internal.zzv.zzr(zzgVar);
        zzgR();
        zzgF();
        try {
            this.zzGr.beginTransaction();
            this.zzGr.zza(zzgVar.zzha(), zzgVar.getClientId());
            jZza = this.zzGr.zza(zzgVar.zzha(), zzgVar.getClientId(), zzgVar.zzhb());
            if (z) {
                zzgVar.zzl(1 + jZza);
            } else {
                zzgVar.zzl(jZza);
            }
            this.zzGr.zzb(zzgVar);
            this.zzGr.setTransactionSuccessful();
        } catch (SQLiteException e) {
            zze("Failed to update Analytics property", e);
            jZza = -1;
        } finally {
            try {
                this.zzGr.endTransaction();
            } catch (SQLiteException e2) {
                zze("Failed to end transaction", e2);
            }
        }
        return jZza;
    }

    public void zza(zzaa zzaaVar) {
        com.google.android.gms.common.internal.zzv.zzr(zzaaVar);
        zzkk.zzgF();
        zzgR();
        if (this.zzGA) {
            zzaG("Hit delivery not possible. Missing network permissions. See http://goo.gl/8Rd3yj for instructions");
        } else {
            zza("Delivering hit", zzaaVar);
        }
        zzaa zzaaVarZzf = zzf(zzaaVar);
        zzhv();
        if (this.zzGu.zzb(zzaaVarZzf)) {
            zzaG("Hit sent to the device AnalyticsService for delivery");
            return;
        }
        if (zzgI().zzhP()) {
            zzgH().zza(zzaaVarZzf, "Service unavailable on package side");
            return;
        }
        try {
            this.zzGr.zzc(zzaaVarZzf);
            zzhz();
        } catch (SQLiteException e) {
            zze("Delivery failed to save hit to a database", e);
            zzgH().zza(zzaaVarZzf, "deliver: failed to insert hit to database");
        }
    }

    public void zza(final zzv zzvVar, final long j) {
        zzkk.zzgF();
        zzgR();
        long jZzjf = zzgL().zzjf();
        zzb("Dispatching local hits. Elapsed time since last dispatch (ms)", Long.valueOf(jZzjf != 0 ? Math.abs(zzgG().currentTimeMillis() - jZzjf) : -1L));
        if (!zzgI().zzhP()) {
            zzhv();
        }
        try {
            if (zzhx()) {
                zzgJ().zze(new Runnable() { // from class: com.google.android.gms.analytics.internal.zzk.5
                    @Override // java.lang.Runnable
                    public void run() {
                        zzk.this.zza(zzvVar, j);
                    }
                });
                return;
            }
            zzgL().zzjg();
            zzhz();
            if (zzvVar != null) {
                zzvVar.zzc(null);
            }
            if (this.zzGz != j) {
                this.zzGt.zziY();
            }
        } catch (Throwable th) {
            zze("Local dispatch failed", th);
            zzgL().zzjg();
            zzhz();
            if (zzvVar != null) {
                zzvVar.zzc(th);
            }
        }
    }

    public void zzaN(String str) {
        com.google.android.gms.common.internal.zzv.zzbS(str);
        zzgF();
        zzgE();
        zzkq zzkqVarZza = zzal.zza(zzgH(), str);
        if (zzkqVarZza == null) {
            zzd("Parsing failed. Ignoring invalid campaign data", str);
            return;
        }
        String strZzjh = zzgL().zzjh();
        if (str.equals(strZzjh)) {
            zzaI("Ignoring duplicate install campaign");
            return;
        }
        if (!TextUtils.isEmpty(strZzjh)) {
            zzd("Ignoring multiple install campaigns. original, new", strZzjh, str);
            return;
        }
        zzgL().zzaR(str);
        if (zzgL().zzje().zzt(zzgI().zziu())) {
            zzd("Campaign received too late, ignoring", zzkqVarZza);
            return;
        }
        zzb("Received installation campaign", zzkqVarZza);
        Iterator<zzg> it = this.zzGr.zzp(0L).iterator();
        while (it.hasNext()) {
            zza(it.next(), zzkqVarZza);
        }
    }

    public void zzb(zzv zzvVar) {
        zza(zzvVar, this.zzGz);
    }

    protected void zzc(zzg zzgVar) {
        zzgF();
        zzb("Sending first hit to property", zzgVar.zzhb());
        if (zzgL().zzje().zzt(zzgI().zziu())) {
            return;
        }
        String strZzjh = zzgL().zzjh();
        if (TextUtils.isEmpty(strZzjh)) {
            return;
        }
        zzkq zzkqVarZza = zzal.zza(zzgH(), strZzjh);
        zzb("Found relevant installation campaign", zzkqVarZza);
        zza(zzgVar, zzkqVarZza);
    }

    zzaa zzf(zzaa zzaaVar) {
        Pair<String, Long> pairZzjl;
        if (!TextUtils.isEmpty(zzaaVar.zziT()) || (pairZzjl = zzgL().zzji().zzjl()) == null) {
            return zzaaVar;
        }
        String str = ((Long) pairZzjl.second) + ":" + ((String) pairZzjl.first);
        HashMap map = new HashMap(zzaaVar.zzhe());
        map.put("_m", str);
        return zzaa.zza(this, zzaaVar, map);
    }

    void zzgB() {
        zzgF();
        this.zzGz = zzgG().currentTimeMillis();
    }

    @Override // com.google.android.gms.analytics.internal.zzd
    protected void zzgb() {
        this.zzGr.zzfV();
        this.zzGs.zzfV();
        this.zzGu.zzfV();
    }

    public void zzgv() {
        zzkk.zzgF();
        zzgR();
        if (!zzgI().zzhP()) {
            zzaF("Delete all hits from local store");
            try {
                this.zzGr.zzhj();
                this.zzGr.zzhk();
                zzhz();
            } catch (SQLiteException e) {
                zzd("Failed to delete hits from store", e);
            }
        }
        zzhv();
        if (this.zzGu.zzhf()) {
            zzaF("Device service unavailable. Can't clear hits stored on the device service.");
        }
    }

    public void zzgz() {
        zzkk.zzgF();
        zzgR();
        zzaF("Service disconnected");
    }

    public long zzhG() {
        if (this.zzGv != Long.MIN_VALUE) {
            return this.zzGv;
        }
        return zzga().zziJ() ? ((long) zzga().zzjB()) * 1000 : zzgI().zzhX();
    }

    public void zzhH() {
        zzgR();
        zzgF();
        this.zzGA = true;
        this.zzGu.disconnect();
        zzhz();
    }

    public long zzhm() {
        zzkk.zzgF();
        zzgR();
        try {
            return this.zzGr.zzhm();
        } catch (SQLiteException e) {
            zze("Failed to get min/max hit times from local store", e);
            return 0L;
        }
    }

    protected void zzhs() {
        zzgR();
        zzgL().zzjd();
        if (!zzaM("android.permission.ACCESS_NETWORK_STATE")) {
            zzaJ("Missing required android.permission.ACCESS_NETWORK_STATE. Google Analytics disabled. See http://goo.gl/8Rd3yj for instructions");
            zzhH();
        }
        if (!zzaM("android.permission.INTERNET")) {
            zzaJ("Missing required android.permission.INTERNET. Google Analytics disabled. See http://goo.gl/8Rd3yj for instructions");
            zzhH();
        }
        if (AnalyticsService.zzI(getContext())) {
            zzaF("AnalyticsService registered in the app manifest and enabled");
        } else if (zzgI().zzhP()) {
            zzaJ("Device AnalyticsService not registered! Hits will not be delivered reliably.");
        } else {
            zzaI("AnalyticsService not registered in the app manifest. Hits might not be delivered reliably. See http://goo.gl/8Rd3yj for instructions.");
        }
        if (!this.zzGA && !zzgI().zzhP() && !this.zzGr.isEmpty()) {
            zzhv();
        }
        zzhz();
    }

    protected void zzhv() {
        if (this.zzGA || !zzgI().zzhR() || this.zzGu.isConnected()) {
            return;
        }
        if (this.zzGy.zzt(zzgI().zzim())) {
            this.zzGy.start();
            zzaF("Connecting to service");
            if (this.zzGu.connect()) {
                zzaF("Connected to service");
                this.zzGy.clear();
                onServiceConnected();
            }
        }
    }

    public void zzhw() {
        zzkk.zzgF();
        zzgR();
        zzgE();
        if (!zzgI().zzhR()) {
            zzaI("Service client disabled. Can't dispatch local hits to device AnalyticsService");
        }
        if (!this.zzGu.isConnected()) {
            zzaF("Service not connected");
            return;
        }
        if (this.zzGr.isEmpty()) {
            return;
        }
        zzaF("Dispatching local hits to device AnalyticsService");
        while (true) {
            try {
                List<zzaa> listZzn = this.zzGr.zzn(zzgI().zzia());
                if (listZzn.isEmpty()) {
                    zzhz();
                    return;
                }
                while (!listZzn.isEmpty()) {
                    zzaa zzaaVar = listZzn.get(0);
                    if (!this.zzGu.zzb(zzaaVar)) {
                        zzhz();
                        return;
                    }
                    listZzn.remove(zzaaVar);
                    try {
                        this.zzGr.zzo(zzaaVar.zziO());
                    } catch (SQLiteException e) {
                        zze("Failed to remove hit that was send for delivery", e);
                        zzhD();
                        return;
                    }
                }
            } catch (SQLiteException e2) {
                zze("Failed to read hits from store", e2);
                zzhD();
                return;
            }
        }
    }

    /* JADX WARN: Code duplicated, block: B:107:0x019f A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Code duplicated, block: B:53:0x0128 A[Catch: all -> 0x01ee, TryCatch #10 {all -> 0x01ee, blocks: (B:16:0x0052, B:17:0x005a, B:19:0x0066, B:24:0x0083, B:25:0x0090, B:26:0x0094, B:28:0x009a, B:30:0x00a8, B:41:0x00f3, B:43:0x00fb, B:45:0x0105, B:46:0x010a, B:48:0x0110, B:51:0x0120, B:53:0x0128, B:54:0x0133, B:56:0x0139, B:66:0x018d, B:67:0x0190, B:76:0x01b7, B:69:0x0199, B:57:0x0148, B:58:0x0158, B:61:0x016e, B:36:0x00d4), top: B:111:0x0052, inners: #5, #6, #11 }] */
    /* JADX WARN: Code duplicated, block: B:56:0x0139 A[Catch: all -> 0x01ee, LOOP:3: B:54:0x0133->B:56:0x0139, LOOP_END, TryCatch #10 {all -> 0x01ee, blocks: (B:16:0x0052, B:17:0x005a, B:19:0x0066, B:24:0x0083, B:25:0x0090, B:26:0x0094, B:28:0x009a, B:30:0x00a8, B:41:0x00f3, B:43:0x00fb, B:45:0x0105, B:46:0x010a, B:48:0x0110, B:51:0x0120, B:53:0x0128, B:54:0x0133, B:56:0x0139, B:66:0x018d, B:67:0x0190, B:76:0x01b7, B:69:0x0199, B:57:0x0148, B:58:0x0158, B:61:0x016e, B:36:0x00d4), top: B:111:0x0052, inners: #5, #6, #11 }] */
    /* JADX WARN: Code duplicated, block: B:69:0x0199 A[Catch: all -> 0x01ee, PHI: r0
      0x0199: PHI (r0v27 long) = (r0v26 long), (r0v38 long) binds: [B:52:0x0126, B:68:0x0198] A[DONT_GENERATE, DONT_INLINE], TRY_ENTER, TRY_LEAVE, TryCatch #10 {all -> 0x01ee, blocks: (B:16:0x0052, B:17:0x005a, B:19:0x0066, B:24:0x0083, B:25:0x0090, B:26:0x0094, B:28:0x009a, B:30:0x00a8, B:41:0x00f3, B:43:0x00fb, B:45:0x0105, B:46:0x010a, B:48:0x0110, B:51:0x0120, B:53:0x0128, B:54:0x0133, B:56:0x0139, B:66:0x018d, B:67:0x0190, B:76:0x01b7, B:69:0x0199, B:57:0x0148, B:58:0x0158, B:61:0x016e, B:36:0x00d4), top: B:111:0x0052, inners: #5, #6, #11 }] */
    /* JADX WARN: Code duplicated, block: B:99:0x01d6 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    protected boolean zzhx() {
        long j;
        Iterator<Long> it;
        long jMax;
        zzkk.zzgF();
        zzgR();
        zzaF("Dispatching a batch of local hits");
        boolean z = (this.zzGu.isConnected() || zzgI().zzhP()) ? false : true;
        boolean z2 = this.zzGs.zziZ() ? false : true;
        if (z && z2) {
            zzaF("No network or service available. Will retry later");
        } else {
            long jMax2 = Math.max(zzgI().zzia(), zzgI().zzib());
            ArrayList arrayList = new ArrayList();
            long jMax3 = 0;
            loop0: while (true) {
                try {
                    this.zzGr.beginTransaction();
                    arrayList.clear();
                    try {
                        List<zzaa> listZzn = this.zzGr.zzn(jMax2);
                        if (listZzn.isEmpty()) {
                            zzaF("Store is empty, nothing to dispatch");
                            zzhD();
                            try {
                                this.zzGr.setTransactionSuccessful();
                                this.zzGr.endTransaction();
                                break;
                            } catch (SQLiteException e) {
                                zze("Failed to commit local dispatch transaction", e);
                                zzhD();
                                break;
                            }
                        }
                        zza("Hits loaded from store. count", Integer.valueOf(listZzn.size()));
                        Iterator<zzaa> it2 = listZzn.iterator();
                        while (it2.hasNext()) {
                            if (it2.next().zziO() == jMax3) {
                                zzd("Database contains successfully uploaded hit", Long.valueOf(jMax3), Integer.valueOf(listZzn.size()));
                                zzhD();
                                try {
                                    this.zzGr.setTransactionSuccessful();
                                    this.zzGr.endTransaction();
                                    break loop0;
                                } catch (SQLiteException e2) {
                                    zze("Failed to commit local dispatch transaction", e2);
                                    zzhD();
                                    break loop0;
                                }
                            }
                        }
                        if (!this.zzGu.isConnected() || zzgI().zzhP()) {
                            j = jMax3;
                            if (this.zzGs.zziZ()) {
                                List<Long> listZzg = this.zzGs.zzg(listZzn);
                                it = listZzg.iterator();
                                jMax = j;
                                while (it.hasNext()) {
                                    jMax = Math.max(jMax, it.next().longValue());
                                }
                                listZzn.removeAll(listZzg);
                                try {
                                    this.zzGr.zze(listZzg);
                                    arrayList.addAll(listZzg);
                                    j = jMax;
                                    if (arrayList.isEmpty()) {
                                        try {
                                            this.zzGr.setTransactionSuccessful();
                                            this.zzGr.endTransaction();
                                            break;
                                        } catch (SQLiteException e3) {
                                            zze("Failed to commit local dispatch transaction", e3);
                                            zzhD();
                                        }
                                    } else {
                                        try {
                                            this.zzGr.setTransactionSuccessful();
                                            this.zzGr.endTransaction();
                                            jMax3 = j;
                                        } catch (SQLiteException e4) {
                                            zze("Failed to commit local dispatch transaction", e4);
                                            zzhD();
                                        }
                                    }
                                } catch (SQLiteException e5) {
                                    zze("Failed to remove successfully uploaded hits", e5);
                                    zzhD();
                                    try {
                                        this.zzGr.setTransactionSuccessful();
                                        this.zzGr.endTransaction();
                                    } catch (SQLiteException e6) {
                                        zze("Failed to commit local dispatch transaction", e6);
                                        zzhD();
                                    }
                                }
                            } else {
                                if (arrayList.isEmpty()) {
                                    this.zzGr.setTransactionSuccessful();
                                    this.zzGr.endTransaction();
                                    break;
                                }
                                this.zzGr.setTransactionSuccessful();
                                this.zzGr.endTransaction();
                                jMax3 = j;
                            }
                        } else {
                            zzaF("Service connected, sending hits to the service");
                            while (true) {
                                if (listZzn.isEmpty()) {
                                    j = jMax3;
                                    break;
                                }
                                zzaa zzaaVar = listZzn.get(0);
                                if (!this.zzGu.zzb(zzaaVar)) {
                                    j = jMax3;
                                    break;
                                }
                                jMax3 = Math.max(jMax3, zzaaVar.zziO());
                                listZzn.remove(zzaaVar);
                                zzb("Hit sent do device AnalyticsService for delivery", zzaaVar);
                                try {
                                    this.zzGr.zzo(zzaaVar.zziO());
                                    arrayList.add(Long.valueOf(zzaaVar.zziO()));
                                } catch (SQLiteException e7) {
                                    zze("Failed to remove hit that was send for delivery", e7);
                                    zzhD();
                                    try {
                                        this.zzGr.setTransactionSuccessful();
                                        this.zzGr.endTransaction();
                                    } catch (SQLiteException e8) {
                                        zze("Failed to commit local dispatch transaction", e8);
                                        zzhD();
                                    }
                                }
                            }
                            if (this.zzGs.zziZ()) {
                                List<Long> listZzg2 = this.zzGs.zzg(listZzn);
                                it = listZzg2.iterator();
                                jMax = j;
                                while (it.hasNext()) {
                                    jMax = Math.max(jMax, it.next().longValue());
                                }
                                listZzn.removeAll(listZzg2);
                                this.zzGr.zze(listZzg2);
                                arrayList.addAll(listZzg2);
                                j = jMax;
                                if (arrayList.isEmpty()) {
                                    this.zzGr.setTransactionSuccessful();
                                    this.zzGr.endTransaction();
                                    break;
                                }
                                this.zzGr.setTransactionSuccessful();
                                this.zzGr.endTransaction();
                                jMax3 = j;
                            } else {
                                if (arrayList.isEmpty()) {
                                    this.zzGr.setTransactionSuccessful();
                                    this.zzGr.endTransaction();
                                    break;
                                }
                                this.zzGr.setTransactionSuccessful();
                                this.zzGr.endTransaction();
                                jMax3 = j;
                            }
                        }
                    } catch (SQLiteException e9) {
                        zzd("Failed to read hits from persisted store", e9);
                        zzhD();
                        try {
                            this.zzGr.setTransactionSuccessful();
                            this.zzGr.endTransaction();
                        } catch (SQLiteException e10) {
                            zze("Failed to commit local dispatch transaction", e10);
                            zzhD();
                        }
                    }
                } catch (Throwable th) {
                    try {
                        this.zzGr.setTransactionSuccessful();
                        this.zzGr.endTransaction();
                        throw th;
                    } catch (SQLiteException e11) {
                        zze("Failed to commit local dispatch transaction", e11);
                        zzhD();
                    }
                }
            }
        }
        return false;
    }

    public void zzhy() {
        zzkk.zzgF();
        zzgR();
        zzaG("Sync dispatching local hits");
        long j = this.zzGz;
        if (!zzgI().zzhP()) {
            zzhv();
        }
        do {
            try {
            } catch (Throwable th) {
                zze("Sync local dispatch failed", th);
                zzhz();
                return;
            }
        } while (zzhx());
        zzgL().zzjg();
        zzhz();
        if (this.zzGz != j) {
            this.zzGt.zziY();
        }
    }

    public void zzhz() {
        boolean zIsConnected;
        zzgD().zzgF();
        zzgR();
        if (!zzhA()) {
            this.zzGt.unregister();
            zzhD();
            return;
        }
        if (this.zzGr.isEmpty()) {
            this.zzGt.unregister();
            zzhD();
            return;
        }
        if (zzx.zzHM.get().booleanValue()) {
            zIsConnected = true;
        } else {
            this.zzGt.zziW();
            zIsConnected = this.zzGt.isConnected();
        }
        if (zIsConnected) {
            zzhC();
        } else {
            zzhD();
            zzhB();
        }
    }

    public void zzq(long j) {
        zzkk.zzgF();
        zzgR();
        if (j < 0) {
            j = 0;
        }
        this.zzGv = j;
        zzhz();
    }
}