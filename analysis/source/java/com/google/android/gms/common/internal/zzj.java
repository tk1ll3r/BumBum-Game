package com.google.android.gms.common.internal;

import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.Message;
import android.util.Log;
import com.google.android.gms.common.ConnectionResult;
import com.google.android.gms.common.api.GoogleApiClient;
import java.util.ArrayList;
import java.util.concurrent.atomic.AtomicInteger;

/* JADX INFO: loaded from: classes.dex */
public final class zzj implements Handler.Callback {
    private final Handler mHandler;
    private final zza zzTD;
    private final ArrayList<GoogleApiClient.ConnectionCallbacks> zzTE = new ArrayList<>();
    final ArrayList<GoogleApiClient.ConnectionCallbacks> zzTF = new ArrayList<>();
    private final ArrayList<GoogleApiClient.OnConnectionFailedListener> zzTG = new ArrayList<>();
    private volatile boolean zzTH = false;
    private final AtomicInteger zzTI = new AtomicInteger(0);
    private boolean zzTJ = false;
    private final Object zzoe = new Object();

    public interface zza {
        boolean isConnected();

        Bundle zzjZ();
    }

    public zzj(Looper looper, zza zzaVar) {
        this.zzTD = zzaVar;
        this.mHandler = new Handler(looper, this);
    }

    @Override // android.os.Handler.Callback
    public boolean handleMessage(Message msg) {
        if (msg.what != 1) {
            Log.wtf("GmsClientEvents", "Don't know how to handle this message.");
            return false;
        }
        GoogleApiClient.ConnectionCallbacks connectionCallbacks = (GoogleApiClient.ConnectionCallbacks) msg.obj;
        synchronized (this.zzoe) {
            if (this.zzTH && this.zzTD.isConnected() && this.zzTE.contains(connectionCallbacks)) {
                connectionCallbacks.onConnected(this.zzTD.zzjZ());
            }
        }
        return true;
    }

    public boolean isConnectionCallbacksRegistered(GoogleApiClient.ConnectionCallbacks listener) {
        boolean zContains;
        zzv.zzr(listener);
        synchronized (this.zzoe) {
            zContains = this.zzTE.contains(listener);
        }
        return zContains;
    }

    public boolean isConnectionFailedListenerRegistered(GoogleApiClient.OnConnectionFailedListener listener) {
        boolean zContains;
        zzv.zzr(listener);
        synchronized (this.zzoe) {
            zContains = this.zzTG.contains(listener);
        }
        return zContains;
    }

    public void registerConnectionCallbacks(GoogleApiClient.ConnectionCallbacks listener) {
        zzv.zzr(listener);
        synchronized (this.zzoe) {
            if (this.zzTE.contains(listener)) {
                Log.w("GmsClientEvents", "registerConnectionCallbacks(): listener " + listener + " is already registered");
            } else {
                this.zzTE.add(listener);
            }
        }
        if (this.zzTD.isConnected()) {
            this.mHandler.sendMessage(this.mHandler.obtainMessage(1, listener));
        }
    }

    public void registerConnectionFailedListener(GoogleApiClient.OnConnectionFailedListener listener) {
        zzv.zzr(listener);
        synchronized (this.zzoe) {
            if (this.zzTG.contains(listener)) {
                Log.w("GmsClientEvents", "registerConnectionFailedListener(): listener " + listener + " is already registered");
            } else {
                this.zzTG.add(listener);
            }
        }
    }

    public void unregisterConnectionCallbacks(GoogleApiClient.ConnectionCallbacks listener) {
        zzv.zzr(listener);
        synchronized (this.zzoe) {
            if (!this.zzTE.remove(listener)) {
                Log.w("GmsClientEvents", "unregisterConnectionCallbacks(): listener " + listener + " not found");
            } else if (this.zzTJ) {
                this.zzTF.add(listener);
            }
        }
    }

    public void unregisterConnectionFailedListener(GoogleApiClient.OnConnectionFailedListener listener) {
        zzv.zzr(listener);
        synchronized (this.zzoe) {
            if (!this.zzTG.remove(listener)) {
                Log.w("GmsClientEvents", "unregisterConnectionFailedListener(): listener " + listener + " not found");
            }
        }
    }

    public void zzaP(int i) {
        this.mHandler.removeMessages(1);
        synchronized (this.zzoe) {
            this.zzTJ = true;
            ArrayList<GoogleApiClient.ConnectionCallbacks> arrayList = new ArrayList(this.zzTE);
            int i2 = this.zzTI.get();
            for (GoogleApiClient.ConnectionCallbacks connectionCallbacks : arrayList) {
                if (!this.zzTH || this.zzTI.get() != i2) {
                    break;
                } else if (this.zzTE.contains(connectionCallbacks)) {
                    connectionCallbacks.onConnectionSuspended(i);
                }
            }
            this.zzTF.clear();
            this.zzTJ = false;
        }
    }

    public void zzg(Bundle bundle) {
        synchronized (this.zzoe) {
            zzv.zzP(!this.zzTJ);
            this.mHandler.removeMessages(1);
            this.zzTJ = true;
            zzv.zzP(this.zzTF.size() == 0);
            ArrayList<GoogleApiClient.ConnectionCallbacks> arrayList = new ArrayList(this.zzTE);
            int i = this.zzTI.get();
            for (GoogleApiClient.ConnectionCallbacks connectionCallbacks : arrayList) {
                if (!this.zzTH || !this.zzTD.isConnected() || this.zzTI.get() != i) {
                    break;
                } else if (!this.zzTF.contains(connectionCallbacks)) {
                    connectionCallbacks.onConnected(bundle);
                }
            }
            this.zzTF.clear();
            this.zzTJ = false;
        }
    }

    public void zzj(ConnectionResult connectionResult) {
        this.mHandler.removeMessages(1);
        synchronized (this.zzoe) {
            ArrayList<GoogleApiClient.OnConnectionFailedListener> arrayList = new ArrayList(this.zzTG);
            int i = this.zzTI.get();
            for (GoogleApiClient.OnConnectionFailedListener onConnectionFailedListener : arrayList) {
                if (!this.zzTH || this.zzTI.get() != i) {
                    return;
                }
                if (this.zzTG.contains(onConnectionFailedListener)) {
                    onConnectionFailedListener.onConnectionFailed(connectionResult);
                }
            }
        }
    }

    public void zzmf() {
        this.zzTH = false;
        this.zzTI.incrementAndGet();
    }

    public void zzmg() {
        this.zzTH = true;
    }

    protected void zzmh() {
        synchronized (this.zzoe) {
            zzg(this.zzTD.zzjZ());
        }
    }
}