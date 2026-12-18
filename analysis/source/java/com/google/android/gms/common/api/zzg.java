package com.google.android.gms.common.api;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.net.Uri;
import android.os.Bundle;
import android.os.DeadObjectException;
import android.os.Handler;
import android.os.Looper;
import android.os.Message;
import android.support.v4.app.FragmentActivity;
import android.util.Log;
import com.google.android.gms.common.ConnectionResult;
import com.google.android.gms.common.internal.zzaa;
import com.google.android.gms.common.internal.zzv;
import com.google.android.gms.internal.zzhi;
import com.google.android.gms.internal.zzmd;
import com.google.android.gms.internal.zzme;
import java.io.FileDescriptor;
import java.io.PrintWriter;
import java.lang.ref.WeakReference;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.LinkedList;
import java.util.Map;
import java.util.Queue;
import java.util.Set;
import java.util.WeakHashMap;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicReference;
import java.util.concurrent.locks.Condition;
import java.util.concurrent.locks.Lock;
import java.util.concurrent.locks.ReentrantLock;

/* JADX INFO: loaded from: classes.dex */
final class zzg implements GoogleApiClient {
    private final Context mContext;
    private final int zzPH;
    private final int zzPI;
    final Api.zzb<? extends zzmd, zzme> zzPK;
    private final Looper zzPx;
    final com.google.android.gms.common.internal.zze zzQg;
    final com.google.android.gms.common.internal.zzj zzQs;
    private volatile boolean zzQu;
    final zza zzQx;
    BroadcastReceiver zzQy;
    private final Lock zzPR = new ReentrantLock();
    final Queue<zze<?>> zzQt = new LinkedList();
    private long zzQv = 120000;
    private long zzQw = 5000;
    final Map<Api.zzc<?>, Api.zza> zzQz = new HashMap();
    final Map<Api.zzc<?>, ConnectionResult> zzQA = new HashMap();
    Set<Scope> zzQB = new HashSet();
    private ConnectionResult zzQD = null;
    private final Set<zzi<?>> zzQE = Collections.newSetFromMap(new WeakHashMap());
    final Set<zze<?>> zzQF = Collections.newSetFromMap(new ConcurrentHashMap(16, 0.75f, 2));
    private final zzc zzQG = new zzc() { // from class: com.google.android.gms.common.api.zzg.1
        @Override // com.google.android.gms.common.api.zzg.zzc
        public void zzc(zze<?> zzeVar) {
            zzg.this.zzQF.remove(zzeVar);
        }
    };
    private final GoogleApiClient.ConnectionCallbacks zzQH = new zzd() { // from class: com.google.android.gms.common.api.zzg.2
        @Override // com.google.android.gms.common.api.GoogleApiClient.ConnectionCallbacks
        public void onConnected(Bundle connectionHint) {
            zzg.this.zzQC.onConnected(connectionHint);
        }
    };
    private final com.google.android.gms.common.internal.zzj.zza zzQI = new com.google.android.gms.common.internal.zzj.zza() { // from class: com.google.android.gms.common.api.zzg.3
        @Override // com.google.android.gms.common.internal.zzj.zza
        public boolean isConnected() {
            return zzg.this.isConnected();
        }

        @Override // com.google.android.gms.common.internal.zzj.zza
        public Bundle zzjZ() {
            return null;
        }
    };
    final Map<Api<?>, Integer> zzQh = new HashMap();
    private final Condition zzQr = this.zzPR.newCondition();
    private volatile zzh zzQC = new zzf(this);

    final class zza extends Handler {
        zza(Looper looper) {
            super(looper);
        }

        @Override // android.os.Handler
        public void handleMessage(Message msg) {
            switch (msg.what) {
                case 1:
                    zzg.this.zzlc();
                    break;
                case 2:
                    zzg.this.resume();
                    break;
                default:
                    Log.w("GoogleApiClientImpl", "Unknown message id: " + msg.what);
                    break;
            }
        }
    }

    private static class zzb extends BroadcastReceiver {
        private WeakReference<zzg> zzQP;

        zzb(zzg zzgVar) {
            this.zzQP = new WeakReference<>(zzgVar);
        }

        @Override // android.content.BroadcastReceiver
        public void onReceive(Context context, Intent intent) {
            zzg zzgVar;
            Uri data = intent.getData();
            String schemeSpecificPart = data != null ? data.getSchemeSpecificPart() : null;
            if (schemeSpecificPart == null || !schemeSpecificPart.equals("com.google.android.gms") || (zzgVar = this.zzQP.get()) == null) {
                return;
            }
            zzgVar.resume();
        }
    }

    interface zzc {
        void zzc(zze<?> zzeVar);
    }

    public abstract class zzd implements GoogleApiClient.ConnectionCallbacks {
        public zzd() {
        }

        @Override // com.google.android.gms.common.api.GoogleApiClient.ConnectionCallbacks
        public void onConnectionSuspended(int cause) {
            zzg.this.zzPR.lock();
            try {
                if (zzg.this.zzQC instanceof zzf) {
                    return;
                }
                switch (cause) {
                    case 1:
                        if (zzg.this.zzlb()) {
                            return;
                        }
                        zzg.this.zzQu = true;
                        if (zzg.this.zzQy == null) {
                            zzg.this.zzQy = new zzb(zzg.this);
                            IntentFilter intentFilter = new IntentFilter("android.intent.action.PACKAGE_ADDED");
                            intentFilter.addDataScheme("package");
                            zzg.this.mContext.getApplicationContext().registerReceiver(zzg.this.zzQy, intentFilter);
                        }
                        zzg.this.zzQx.sendMessageDelayed(zzg.this.zzQx.obtainMessage(1), zzg.this.zzQv);
                        zzg.this.zzQx.sendMessageDelayed(zzg.this.zzQx.obtainMessage(2), zzg.this.zzQw);
                        zzg.this.zzav(cause);
                        break;
                    case 2:
                        zzg.this.zzav(cause);
                        zzg.this.connect();
                        break;
                }
            } finally {
                zzg.this.zzPR.unlock();
            }
        }
    }

    interface zze<A extends Api.zza> {
        void cancel();

        void forceFailureUnlessReady(Status status);

        void zza(zzc zzcVar);

        void zzb(A a) throws DeadObjectException;

        void zzk(Status status);

        Api.zzc<A> zzkF();

        int zzkI();
    }

    public zzg(Context context, Looper looper, com.google.android.gms.common.internal.zze zzeVar, Api.zzb<? extends zzmd, zzme> zzbVar, Map<Api<?>, Api.ApiOptions> map, Set<GoogleApiClient.ConnectionCallbacks> set, Set<GoogleApiClient.OnConnectionFailedListener> set2, int i, int i2) {
        this.mContext = context;
        this.zzQs = new com.google.android.gms.common.internal.zzj(looper, this.zzQI);
        this.zzPx = looper;
        this.zzQx = new zza(looper);
        this.zzPH = i;
        this.zzPI = i2;
        Iterator<GoogleApiClient.ConnectionCallbacks> it = set.iterator();
        while (it.hasNext()) {
            this.zzQs.registerConnectionCallbacks(it.next());
        }
        Iterator<GoogleApiClient.OnConnectionFailedListener> it2 = set2.iterator();
        while (it2.hasNext()) {
            this.zzQs.registerConnectionFailedListener(it2.next());
        }
        Map<Api<?>, com.google.android.gms.common.internal.zze.zza> mapZzlI = zzeVar.zzlI();
        for (Api<?> api : map.keySet()) {
            Api.ApiOptions apiOptions = map.get(api);
            int i3 = mapZzlI.get(api) != null ? mapZzlI.get(api).zzTa ? 1 : 2 : 0;
            this.zzQh.put(api, Integer.valueOf(i3));
            this.zzQz.put(api.zzkF(), api.zzkG() ? zza(api.zzkD(), apiOptions, context, looper, zzeVar, this.zzQH, zza(api, i3)) : zza(api.zzkC(), apiOptions, context, looper, zzeVar, this.zzQH, zza(api, i3)));
        }
        this.zzQg = zzeVar;
        this.zzPK = zzbVar;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void resume() {
        this.zzPR.lock();
        try {
            if (zzlb()) {
                connect();
            }
        } finally {
            this.zzPR.unlock();
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    private static <C extends Api.zza, O> C zza(Api.zzb<C, O> zzbVar, Object obj, Context context, Looper looper, com.google.android.gms.common.internal.zze zzeVar, GoogleApiClient.ConnectionCallbacks connectionCallbacks, GoogleApiClient.OnConnectionFailedListener onConnectionFailedListener) {
        return (C) zzbVar.zza(context, looper, zzeVar, obj, connectionCallbacks, onConnectionFailedListener);
    }

    private final GoogleApiClient.OnConnectionFailedListener zza(final Api<?> api, final int i) {
        return new GoogleApiClient.OnConnectionFailedListener() { // from class: com.google.android.gms.common.api.zzg.4
            @Override // com.google.android.gms.common.api.GoogleApiClient.OnConnectionFailedListener
            public void onConnectionFailed(ConnectionResult result) {
                zzg.this.zzQC.zza(result, api, i);
            }
        };
    }

    /* JADX WARN: Multi-variable type inference failed */
    private static <C extends Api.zzd, O> zzaa zza(Api.zze<C, O> zzeVar, Object obj, Context context, Looper looper, com.google.android.gms.common.internal.zze zzeVar2, GoogleApiClient.ConnectionCallbacks connectionCallbacks, GoogleApiClient.OnConnectionFailedListener onConnectionFailedListener) {
        return new zzaa(context, looper, zzeVar.zzkH(), connectionCallbacks, onConnectionFailedListener, zzeVar2, zzeVar.zzi(obj));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void zza(final GoogleApiClient googleApiClient, final zzk zzkVar, final boolean z) {
        zzhi.zzUh.zzc(googleApiClient).setResultCallback(new ResultCallback<Status>() { // from class: com.google.android.gms.common.api.zzg.7
            @Override // com.google.android.gms.common.api.ResultCallback
            /* JADX INFO: renamed from: zzi, reason: merged with bridge method [inline-methods] */
            public void onResult(Status status) {
                if (status.isSuccess() && zzg.this.isConnected()) {
                    zzg.this.reconnect();
                }
                zzkVar.setResult(status);
                if (z) {
                    googleApiClient.disconnect();
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void zzav(int i) {
        this.zzPR.lock();
        try {
            this.zzQC.zzas(i);
        } finally {
            this.zzPR.unlock();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void zzlc() {
        this.zzPR.lock();
        try {
            if (zzld()) {
                connect();
            }
        } finally {
            this.zzPR.unlock();
        }
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public ConnectionResult blockingConnect() {
        ConnectionResult connectionResult;
        zzv.zza(Looper.myLooper() != Looper.getMainLooper(), "blockingConnect must not be called on the UI thread");
        this.zzPR.lock();
        try {
            connect();
            while (isConnecting()) {
                try {
                    this.zzQr.await();
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                    connectionResult = new ConnectionResult(15, null);
                    this.zzPR.unlock();
                }
            }
            if (isConnected()) {
                connectionResult = ConnectionResult.zzOI;
                this.zzPR.unlock();
            } else if (this.zzQD != null) {
                connectionResult = this.zzQD;
                this.zzPR.unlock();
            } else {
                connectionResult = new ConnectionResult(13, null);
                this.zzPR.unlock();
            }
            return connectionResult;
        } catch (Throwable th) {
            this.zzPR.unlock();
            throw th;
        }
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public ConnectionResult blockingConnect(long timeout, TimeUnit unit) {
        ConnectionResult connectionResult;
        zzv.zza(Looper.myLooper() != Looper.getMainLooper(), "blockingConnect must not be called on the UI thread");
        this.zzPR.lock();
        try {
            connect();
            long nanos = unit.toNanos(timeout);
            while (isConnecting()) {
                try {
                    nanos = this.zzQr.awaitNanos(nanos);
                    if (nanos <= 0) {
                        connectionResult = new ConnectionResult(14, null);
                        this.zzPR.unlock();
                        return connectionResult;
                    }
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                    connectionResult = new ConnectionResult(15, null);
                    this.zzPR.unlock();
                }
            }
            if (isConnected()) {
                connectionResult = ConnectionResult.zzOI;
                this.zzPR.unlock();
            } else if (this.zzQD != null) {
                connectionResult = this.zzQD;
                this.zzPR.unlock();
            } else {
                connectionResult = new ConnectionResult(13, null);
                this.zzPR.unlock();
            }
            return connectionResult;
        } catch (Throwable th) {
            this.zzPR.unlock();
            throw th;
        }
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public PendingResult<Status> clearDefaultAccountAndReconnect() {
        zzv.zza(isConnected(), "GoogleApiClient is not connected yet.");
        final zzk zzkVar = new zzk(this.zzPx);
        if (this.zzQz.containsKey(zzhi.zzKh)) {
            zza(this, zzkVar, false);
        } else {
            final AtomicReference atomicReference = new AtomicReference();
            GoogleApiClient.ConnectionCallbacks connectionCallbacks = new GoogleApiClient.ConnectionCallbacks() { // from class: com.google.android.gms.common.api.zzg.5
                @Override // com.google.android.gms.common.api.GoogleApiClient.ConnectionCallbacks
                public void onConnected(Bundle connectionHint) {
                    zzg.this.zza((GoogleApiClient) atomicReference.get(), zzkVar, true);
                }

                @Override // com.google.android.gms.common.api.GoogleApiClient.ConnectionCallbacks
                public void onConnectionSuspended(int cause) {
                }
            };
            GoogleApiClient googleApiClientBuild = new GoogleApiClient.Builder(this.mContext).addApi(zzhi.API).addConnectionCallbacks(connectionCallbacks).addOnConnectionFailedListener(new GoogleApiClient.OnConnectionFailedListener() { // from class: com.google.android.gms.common.api.zzg.6
                @Override // com.google.android.gms.common.api.GoogleApiClient.OnConnectionFailedListener
                public void onConnectionFailed(ConnectionResult result) {
                    zzkVar.setResult(new Status(8));
                }
            }).setHandler(this.zzQx).build();
            atomicReference.set(googleApiClientBuild);
            googleApiClientBuild.connect();
        }
        return zzkVar;
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public void connect() {
        this.zzPR.lock();
        try {
            this.zzQC.connect();
        } finally {
            this.zzPR.unlock();
        }
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public void disconnect() {
        zzld();
        zzav(-1);
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public void dump(String prefix, FileDescriptor fd, PrintWriter writer, String[] args) {
        writer.append((CharSequence) prefix).println("GoogleApiClient:");
        String str = prefix + "  ";
        writer.append((CharSequence) str).append((CharSequence) "mState=").append((CharSequence) this.zzQC.getName());
        writer.append(" mResuming=").print(this.zzQu);
        writer.append(" mWorkQueue.size()=").print(this.zzQt.size());
        writer.append(" mUnconsumedRunners.size()=").println(this.zzQF.size());
        Iterator<Api.zza> it = this.zzQz.values().iterator();
        while (it.hasNext()) {
            it.next().dump(str, fd, writer, args);
        }
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public ConnectionResult getConnectionResult(Api<?> api) {
        ConnectionResult connectionResult;
        Api.zzc<?> zzcVarZzkF = api.zzkF();
        this.zzPR.lock();
        try {
            if (!isConnected() && !zzlb()) {
                throw new IllegalStateException("Cannot invoke getConnectionResult unless GoogleApiClient is connected");
            }
            if (!this.zzQz.containsKey(zzcVarZzkF)) {
                this.zzPR.unlock();
                throw new IllegalArgumentException(api.getName() + " was never registered with GoogleApiClient");
            }
            if (this.zzQz.get(zzcVarZzkF).isConnected()) {
                connectionResult = ConnectionResult.zzOI;
                this.zzPR.unlock();
            } else if (this.zzQA.containsKey(zzcVarZzkF)) {
                connectionResult = this.zzQA.get(zzcVarZzkF);
                this.zzPR.unlock();
            } else {
                Log.wtf("GoogleApiClientImpl", api.getName() + " requested in getConnectionResult is not connected but is not present in the failed connections map");
                connectionResult = new ConnectionResult(8, null);
                this.zzPR.unlock();
            }
            return connectionResult;
        } catch (Throwable th) {
            this.zzPR.unlock();
            throw th;
        }
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public Context getContext() {
        return this.mContext;
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public Looper getLooper() {
        return this.zzPx;
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public int getSessionId() {
        return System.identityHashCode(this);
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public boolean hasConnectedApi(Api<?> api) {
        Api.zza zzaVar = this.zzQz.get(api.zzkF());
        if (zzaVar == null) {
            return false;
        }
        return zzaVar.isConnected();
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public boolean isConnected() {
        return this.zzQC instanceof com.google.android.gms.common.api.zzd;
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public boolean isConnecting() {
        return this.zzQC instanceof com.google.android.gms.common.api.zze;
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public boolean isConnectionCallbacksRegistered(GoogleApiClient.ConnectionCallbacks listener) {
        return this.zzQs.isConnectionCallbacksRegistered(listener);
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public boolean isConnectionFailedListenerRegistered(GoogleApiClient.OnConnectionFailedListener listener) {
        return this.zzQs.isConnectionFailedListenerRegistered(listener);
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public void reconnect() {
        disconnect();
        connect();
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public void registerConnectionCallbacks(GoogleApiClient.ConnectionCallbacks listener) {
        this.zzQs.registerConnectionCallbacks(listener);
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public void registerConnectionFailedListener(GoogleApiClient.OnConnectionFailedListener listener) {
        this.zzQs.registerConnectionFailedListener(listener);
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public void stopAutoManage(FragmentActivity lifecycleActivity) {
        if (this.zzPH >= 0) {
            zzl.zza(lifecycleActivity).zzax(this.zzPH);
        } else {
            if (this.zzPI < 0) {
                throw new IllegalStateException("Called stopAutoManage but automatic lifecycle management is not enabled.");
            }
            zzm.zzb(lifecycleActivity).zzax(this.zzPI);
        }
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public void unregisterConnectionCallbacks(GoogleApiClient.ConnectionCallbacks listener) {
        this.zzQs.unregisterConnectionCallbacks(listener);
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public void unregisterConnectionFailedListener(GoogleApiClient.OnConnectionFailedListener listener) {
        this.zzQs.unregisterConnectionFailedListener(listener);
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public <C extends Api.zza> C zza(Api.zzc<C> zzcVar) {
        C c = (C) this.zzQz.get(zzcVar);
        zzv.zzb(c, "Appropriate Api was not requested.");
        return c;
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public <A extends Api.zza, R extends Result, T extends com.google.android.gms.common.api.zza.AbstractC0006zza<R, A>> T zza(T t) {
        zzv.zzb(t.zzkF() != null, "This task can not be enqueued (it's probably a Batch or malformed)");
        zzv.zzb(this.zzQz.containsKey(t.zzkF()), "GoogleApiClient is not configured to use the API required for this call.");
        this.zzPR.lock();
        try {
            return (T) this.zzQC.zza(t);
        } finally {
            this.zzPR.unlock();
        }
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public boolean zza(Api<?> api) {
        return this.zzQz.containsKey(api.zzkF());
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public boolean zza(Scope scope) {
        this.zzPR.lock();
        try {
            return isConnected() && this.zzQB.contains(scope);
        } finally {
            this.zzPR.unlock();
        }
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public <A extends Api.zza, T extends com.google.android.gms.common.api.zza.AbstractC0006zza<? extends Result, A>> T zzb(T t) {
        zzv.zzb(t.zzkF() != null, "This task can not be executed (it's probably a Batch or malformed)");
        this.zzPR.lock();
        try {
            if (zzlb()) {
                this.zzQt.add(t);
                while (!this.zzQt.isEmpty()) {
                    zze<A> zzeVar = (zze) this.zzQt.remove();
                    zzb(zzeVar);
                    zzeVar.zzk(Status.zzQW);
                }
            } else {
                t = (T) this.zzQC.zzb(t);
            }
            return t;
        } finally {
            this.zzPR.unlock();
        }
    }

    <A extends Api.zza> void zzb(zze<A> zzeVar) {
        this.zzQF.add(zzeVar);
        zzeVar.zza(this.zzQG);
    }

    void zzg(ConnectionResult connectionResult) {
        this.zzPR.lock();
        try {
            this.zzQD = connectionResult;
            this.zzQC = new zzf(this);
            this.zzQC.begin();
            this.zzQr.signalAll();
        } finally {
            this.zzPR.unlock();
        }
    }

    void zzkX() {
        for (zze<?> zzeVar : this.zzQF) {
            zzeVar.zza(null);
            zzeVar.cancel();
        }
        this.zzQF.clear();
        Iterator<zzi<?>> it = this.zzQE.iterator();
        while (it.hasNext()) {
            it.next().clear();
        }
        this.zzQE.clear();
        this.zzQB.clear();
    }

    void zzkY() {
        Iterator<Api.zza> it = this.zzQz.values().iterator();
        while (it.hasNext()) {
            it.next().disconnect();
        }
    }

    void zzkZ() {
        this.zzPR.lock();
        try {
            this.zzQC = new com.google.android.gms.common.api.zze(this, this.zzQg, this.zzQh, this.zzPK, this.zzPR, this.mContext);
            this.zzQC.begin();
            this.zzQr.signalAll();
        } finally {
            this.zzPR.unlock();
        }
    }

    @Override // com.google.android.gms.common.api.GoogleApiClient
    public <L> zzi<L> zzl(L l) {
        zzv.zzb(l, "Listener must not be null");
        this.zzPR.lock();
        try {
            zzi<L> zziVar = new zzi<>(this.zzPx, l);
            this.zzQE.add(zziVar);
            return zziVar;
        } finally {
            this.zzPR.unlock();
        }
    }

    void zzla() {
        this.zzPR.lock();
        try {
            zzld();
            this.zzQC = new com.google.android.gms.common.api.zzd(this);
            this.zzQC.begin();
            this.zzQr.signalAll();
        } finally {
            this.zzPR.unlock();
        }
    }

    boolean zzlb() {
        return this.zzQu;
    }

    boolean zzld() {
        this.zzPR.lock();
        try {
            if (!zzlb()) {
                return false;
            }
            this.zzQu = false;
            this.zzQx.removeMessages(2);
            this.zzQx.removeMessages(1);
            if (this.zzQy != null) {
                this.mContext.getApplicationContext().unregisterReceiver(this.zzQy);
                this.zzQy = null;
            }
            return true;
        } finally {
            this.zzPR.unlock();
        }
    }
}