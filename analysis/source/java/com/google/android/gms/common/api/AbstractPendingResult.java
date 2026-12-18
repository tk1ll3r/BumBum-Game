package com.google.android.gms.common.api;

import android.os.Handler;
import android.os.Looper;
import android.os.Message;
import android.os.RemoteException;
import android.util.Log;
import android.util.Pair;
import com.google.android.gms.common.api.Result;
import com.google.android.gms.common.internal.ICancelToken;
import com.google.android.gms.common.internal.zzv;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

/* JADX INFO: loaded from: classes.dex */
public abstract class AbstractPendingResult<R extends Result> implements PendingResult<R> {
    protected final CallbackHandler<R> mHandler;
    private ResultCallback<R> zzPf;
    private volatile R zzPg;
    private volatile boolean zzPh;
    private boolean zzPi;
    private boolean zzPj;
    private ICancelToken zzPk;
    private final Object zzPd = new Object();
    private final CountDownLatch zzns = new CountDownLatch(1);
    private final ArrayList<PendingResult.BatchCallback> zzPe = new ArrayList<>();

    public static class CallbackHandler<R extends Result> extends Handler {
        public static final int CALLBACK_ON_COMPLETE = 1;
        public static final int CALLBACK_ON_TIMEOUT = 2;

        public CallbackHandler() {
            this(Looper.getMainLooper());
        }

        public CallbackHandler(Looper looper) {
            super(looper);
        }

        protected void deliverResultCallback(ResultCallback<R> callback, R result) {
            try {
                callback.onResult(result);
            } catch (RuntimeException e) {
                AbstractPendingResult.zzb(result);
                throw e;
            }
        }

        @Override // android.os.Handler
        public void handleMessage(Message msg) {
            switch (msg.what) {
                case 1:
                    Pair pair = (Pair) msg.obj;
                    deliverResultCallback((ResultCallback) pair.first, (Result) pair.second);
                    break;
                case 2:
                    ((AbstractPendingResult) msg.obj).forceFailureUnlessReady(Status.zzQX);
                    break;
                default:
                    Log.wtf("AbstractPendingResult", "Don't know how to handle this message.");
                    break;
            }
        }

        public void removeTimeoutMessages() {
            removeMessages(2);
        }

        public void sendResultCallback(ResultCallback<R> callback, R result) {
            sendMessage(obtainMessage(1, new Pair(callback, result)));
        }

        public void sendTimeoutResultCallback(AbstractPendingResult<R> pendingResult, long millis) {
            sendMessageDelayed(obtainMessage(2, pendingResult), millis);
        }
    }

    protected AbstractPendingResult(Looper looper) {
        this.mHandler = new CallbackHandler<>(looper);
    }

    protected AbstractPendingResult(CallbackHandler<R> callbackHandler) {
        this.mHandler = callbackHandler;
    }

    private void zza(R r) {
        this.zzPg = r;
        this.zzPk = null;
        this.zzns.countDown();
        Status status = this.zzPg.getStatus();
        if (this.zzPf != null) {
            this.mHandler.removeTimeoutMessages();
            if (!this.zzPi) {
                this.mHandler.sendResultCallback(this.zzPf, zzkB());
            }
        }
        Iterator<PendingResult.BatchCallback> it = this.zzPe.iterator();
        while (it.hasNext()) {
            it.next().zzl(status);
        }
        this.zzPe.clear();
    }

    static void zzb(Result result) {
        if (result instanceof Releasable) {
            try {
                ((Releasable) result).release();
            } catch (RuntimeException e) {
                Log.w("AbstractPendingResult", "Unable to release " + result, e);
            }
        }
    }

    private R zzkB() {
        R r;
        synchronized (this.zzPd) {
            zzv.zza(this.zzPh ? false : true, "Result has already been consumed.");
            zzv.zza(isReady(), "Result is not ready.");
            r = this.zzPg;
            this.zzPg = null;
            this.zzPf = null;
            this.zzPh = true;
        }
        onResultConsumed();
        return r;
    }

    @Override // com.google.android.gms.common.api.PendingResult
    public final void addBatchCallback(PendingResult.BatchCallback callback) {
        zzv.zza(!this.zzPh, "Result has already been consumed.");
        synchronized (this.zzPd) {
            if (isReady()) {
                callback.zzl(this.zzPg.getStatus());
            } else {
                this.zzPe.add(callback);
            }
        }
    }

    @Override // com.google.android.gms.common.api.PendingResult
    public final R await() {
        zzv.zza(Looper.myLooper() != Looper.getMainLooper(), "await must not be called on the UI thread");
        zzv.zza(this.zzPh ? false : true, "Result has already been consumed");
        try {
            this.zzns.await();
        } catch (InterruptedException e) {
            forceFailureUnlessReady(Status.zzQV);
        }
        zzv.zza(isReady(), "Result is not ready.");
        return (R) zzkB();
    }

    @Override // com.google.android.gms.common.api.PendingResult
    public final R await(long j, TimeUnit timeUnit) {
        zzv.zza(j <= 0 || Looper.myLooper() != Looper.getMainLooper(), "await must not be called on the UI thread when time is greater than zero.");
        zzv.zza(this.zzPh ? false : true, "Result has already been consumed.");
        try {
            if (!this.zzns.await(j, timeUnit)) {
                forceFailureUnlessReady(Status.zzQX);
            }
        } catch (InterruptedException e) {
            forceFailureUnlessReady(Status.zzQV);
        }
        zzv.zza(isReady(), "Result is not ready.");
        return (R) zzkB();
    }

    @Override // com.google.android.gms.common.api.PendingResult
    public void cancel() {
        synchronized (this.zzPd) {
            if (this.zzPi || this.zzPh) {
                return;
            }
            if (this.zzPk != null) {
                try {
                    this.zzPk.cancel();
                } catch (RemoteException e) {
                }
            }
            zzb(this.zzPg);
            this.zzPf = null;
            this.zzPi = true;
            zza(createFailedResult(Status.zzQY));
        }
    }

    protected abstract R createFailedResult(Status status);

    public final void forceFailureUnlessReady(Status status) {
        synchronized (this.zzPd) {
            if (!isReady()) {
                setResult(createFailedResult(status));
                this.zzPj = true;
            }
        }
    }

    @Override // com.google.android.gms.common.api.PendingResult
    public boolean isCanceled() {
        boolean z;
        synchronized (this.zzPd) {
            z = this.zzPi;
        }
        return z;
    }

    public final boolean isReady() {
        return this.zzns.getCount() == 0;
    }

    protected void onResultConsumed() {
    }

    protected final void setCancelToken(ICancelToken cancelToken) {
        synchronized (this.zzPd) {
            this.zzPk = cancelToken;
        }
    }

    public final void setResult(R result) {
        synchronized (this.zzPd) {
            if (this.zzPj || this.zzPi) {
                zzb(result);
                return;
            }
            zzv.zza(!isReady(), "Results have already been set");
            zzv.zza(this.zzPh ? false : true, "Result has already been consumed");
            zza(result);
        }
    }

    @Override // com.google.android.gms.common.api.PendingResult
    public final void setResultCallback(ResultCallback<R> callback) {
        zzv.zza(!this.zzPh, "Result has already been consumed.");
        synchronized (this.zzPd) {
            if (isCanceled()) {
                return;
            }
            if (isReady()) {
                this.mHandler.sendResultCallback(callback, zzkB());
            } else {
                this.zzPf = callback;
            }
        }
    }

    @Override // com.google.android.gms.common.api.PendingResult
    public final void setResultCallback(ResultCallback<R> callback, long time, TimeUnit units) {
        zzv.zza(!this.zzPh, "Result has already been consumed.");
        zzv.zza(this.mHandler != null, "CallbackHandler has not been set before calling setResultCallback.");
        synchronized (this.zzPd) {
            if (isCanceled()) {
                return;
            }
            if (isReady()) {
                this.mHandler.sendResultCallback(callback, zzkB());
            } else {
                this.zzPf = callback;
                this.mHandler.sendTimeoutResultCallback(this, units.toMillis(time));
            }
        }
    }
}