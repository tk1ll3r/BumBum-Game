package com.google.android.gms.ads.identifier;

import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.RemoteException;
import android.util.Log;
import com.google.android.gms.common.GooglePlayServicesNotAvailableException;
import com.google.android.gms.common.GooglePlayServicesRepairableException;
import com.google.android.gms.common.GooglePlayServicesUtil;
import com.google.android.gms.common.internal.zzv;
import com.google.android.gms.common.stats.zzb;
import com.google.android.gms.internal.zzs;
import java.io.IOException;
import java.lang.ref.WeakReference;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

/* JADX INFO: loaded from: classes.dex */
public class AdvertisingIdClient {
    private final Context mContext;
    com.google.android.gms.common.zza zzmf;
    zzs zzmg;
    boolean zzmh;
    Object zzmi;
    zza zzmj;
    final long zzmk;

    public static final class Info {
        private final String zzmp;
        private final boolean zzmq;

        public Info(String advertisingId, boolean limitAdTrackingEnabled) {
            this.zzmp = advertisingId;
            this.zzmq = limitAdTrackingEnabled;
        }

        public String getId() {
            return this.zzmp;
        }

        public boolean isLimitAdTrackingEnabled() {
            return this.zzmq;
        }

        public String toString() {
            return "{" + this.zzmp + "}" + this.zzmq;
        }
    }

    static class zza extends Thread {
        private WeakReference<AdvertisingIdClient> zzml;
        private long zzmm;
        CountDownLatch zzmn = new CountDownLatch(1);
        boolean zzmo = false;

        public zza(AdvertisingIdClient advertisingIdClient, long j) {
            this.zzml = new WeakReference<>(advertisingIdClient);
            this.zzmm = j;
            start();
        }

        private void disconnect() {
            AdvertisingIdClient advertisingIdClient = this.zzml.get();
            if (advertisingIdClient != null) {
                advertisingIdClient.finish();
                this.zzmo = true;
            }
        }

        public void cancel() {
            this.zzmn.countDown();
        }

        @Override // java.lang.Thread, java.lang.Runnable
        public void run() {
            try {
                if (this.zzmn.await(this.zzmm, TimeUnit.MILLISECONDS)) {
                    return;
                }
                disconnect();
            } catch (InterruptedException e) {
                disconnect();
            }
        }

        public boolean zzae() {
            return this.zzmo;
        }
    }

    public AdvertisingIdClient(Context context) {
        this(context, 30000L);
    }

    public AdvertisingIdClient(Context context, long timeoutInMillis) {
        this.zzmi = new Object();
        zzv.zzr(context);
        this.mContext = context;
        this.zzmh = false;
        this.zzmk = timeoutInMillis;
    }

    public static Info getAdvertisingIdInfo(Context context) throws GooglePlayServicesRepairableException, IllegalStateException, GooglePlayServicesNotAvailableException, IOException {
        AdvertisingIdClient advertisingIdClient = new AdvertisingIdClient(context, -1L);
        try {
            advertisingIdClient.zzb(false);
            return advertisingIdClient.getInfo();
        } finally {
            advertisingIdClient.finish();
        }
    }

    static zzs zza(Context context, com.google.android.gms.common.zza zzaVar) throws IOException {
        try {
            return zzs.zza.zzb(zzaVar.zzku());
        } catch (InterruptedException e) {
            throw new IOException("Interrupted exception");
        }
    }

    private void zzad() {
        synchronized (this.zzmi) {
            if (this.zzmj != null) {
                this.zzmj.cancel();
                try {
                    this.zzmj.join();
                } catch (InterruptedException e) {
                }
            }
            if (this.zzmk > 0) {
                this.zzmj = new zza(this, this.zzmk);
            }
        }
    }

    static com.google.android.gms.common.zza zzj(Context context) throws GooglePlayServicesRepairableException, GooglePlayServicesNotAvailableException, IOException {
        try {
            context.getPackageManager().getPackageInfo(GooglePlayServicesUtil.GOOGLE_PLAY_STORE_PACKAGE, 0);
            try {
                GooglePlayServicesUtil.zzM(context);
                com.google.android.gms.common.zza zzaVar = new com.google.android.gms.common.zza();
                Intent intent = new Intent("com.google.android.gms.ads.identifier.service.START");
                intent.setPackage("com.google.android.gms");
                if (zzb.zznb().zza(context, intent, zzaVar, 1)) {
                    return zzaVar;
                }
                throw new IOException("Connection failure");
            } catch (GooglePlayServicesNotAvailableException e) {
                throw new IOException(e);
            }
        } catch (PackageManager.NameNotFoundException e2) {
            throw new GooglePlayServicesNotAvailableException(9);
        }
    }

    protected void finalize() throws Throwable {
        finish();
        super.finalize();
    }

    public void finish() {
        zzv.zzbJ("Calling this from your main thread can lead to deadlock");
        synchronized (this) {
            if (this.mContext == null || this.zzmf == null) {
                return;
            }
            try {
                if (this.zzmh) {
                    zzb.zznb().zza(this.mContext, this.zzmf);
                }
            } catch (IllegalArgumentException e) {
                Log.i("AdvertisingIdClient", "AdvertisingIdClient unbindService failed.", e);
            }
            this.zzmh = false;
            this.zzmg = null;
            this.zzmf = null;
        }
    }

    public Info getInfo() throws IOException {
        Info info;
        zzv.zzbJ("Calling this from your main thread can lead to deadlock");
        synchronized (this) {
            if (this.zzmh) {
                zzv.zzr(this.zzmf);
                zzv.zzr(this.zzmg);
                info = new Info(this.zzmg.getId(), this.zzmg.zzc(true));
            } else {
                synchronized (this.zzmi) {
                    if (this.zzmj == null || !this.zzmj.zzae()) {
                        throw new IOException("AdvertisingIdClient is not connected.");
                    }
                }
                try {
                    zzb(false);
                    if (!this.zzmh) {
                        throw new IOException("AdvertisingIdClient cannot reconnect.");
                    }
                    zzv.zzr(this.zzmf);
                    zzv.zzr(this.zzmg);
                    try {
                        info = new Info(this.zzmg.getId(), this.zzmg.zzc(true));
                    } catch (RemoteException e) {
                        Log.i("AdvertisingIdClient", "GMS remote exception ", e);
                        throw new IOException("Remote exception");
                    }
                } catch (Exception e2) {
                    throw new IOException("AdvertisingIdClient cannot reconnect.", e2);
                }
            }
            throw th;
        }
        zzad();
        return info;
    }

    public void start() throws GooglePlayServicesRepairableException, IllegalStateException, GooglePlayServicesNotAvailableException, IOException {
        zzb(true);
    }

    protected void zzb(boolean z) throws GooglePlayServicesRepairableException, IllegalStateException, GooglePlayServicesNotAvailableException, IOException {
        zzv.zzbJ("Calling this from your main thread can lead to deadlock");
        synchronized (this) {
            if (this.zzmh) {
                finish();
            }
            this.zzmf = zzj(this.mContext);
            this.zzmg = zza(this.mContext, this.zzmf);
            this.zzmh = true;
            if (z) {
                zzad();
            }
        }
    }
}