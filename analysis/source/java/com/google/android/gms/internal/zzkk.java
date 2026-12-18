package com.google.android.gms.internal;

import android.content.Context;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Process;
import android.text.TextUtils;
import android.util.DisplayMetrics;
import android.util.Log;
import com.google.android.gms.analytics.internal.zzal;
import com.google.android.gms.common.internal.zzv;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.concurrent.Callable;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.Future;
import java.util.concurrent.FutureTask;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.RunnableFuture;
import java.util.concurrent.ThreadFactory;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;

/* JADX INFO: loaded from: classes.dex */
public final class zzkk {
    private static volatile zzkk zzawk;
    private final Context mContext;
    private volatile zzkp zzGq;
    private final List<zzkl> zzawl;
    private final zzkf zzawm;
    private final zza zzawn;
    private Thread.UncaughtExceptionHandler zzawo;

    private class zza extends ThreadPoolExecutor {
        public zza() {
            super(1, 1, 0L, TimeUnit.MILLISECONDS, new LinkedBlockingQueue());
            setThreadFactory(new zzb());
        }

        @Override // java.util.concurrent.AbstractExecutorService
        protected <T> RunnableFuture<T> newTaskFor(Runnable runnable, T value) {
            return new FutureTask<T>(runnable, value) { // from class: com.google.android.gms.internal.zzkk.zza.1
                @Override // java.util.concurrent.FutureTask
                protected void setException(Throwable error) {
                    Thread.UncaughtExceptionHandler uncaughtExceptionHandler = zzkk.this.zzawo;
                    if (uncaughtExceptionHandler != null) {
                        uncaughtExceptionHandler.uncaughtException(Thread.currentThread(), error);
                    } else if (Log.isLoggable("GAv4", 6)) {
                        Log.e("GAv4", "MeasurementExecutor: job failed with " + error);
                    }
                    super.setException(error);
                }
            };
        }
    }

    private static class zzb implements ThreadFactory {
        private static final AtomicInteger zzaws = new AtomicInteger();

        private zzb() {
        }

        @Override // java.util.concurrent.ThreadFactory
        public Thread newThread(Runnable target) {
            return new zzc(target, "measurement-" + zzaws.incrementAndGet());
        }
    }

    private static class zzc extends Thread {
        zzc(Runnable runnable, String str) {
            super(runnable, str);
        }

        @Override // java.lang.Thread, java.lang.Runnable
        public void run() {
            Process.setThreadPriority(10);
            super.run();
        }
    }

    zzkk(Context context) {
        Context applicationContext = context.getApplicationContext();
        zzv.zzr(applicationContext);
        this.mContext = applicationContext;
        this.zzawn = new zza();
        this.zzawl = new CopyOnWriteArrayList();
        this.zzawm = new zzkf();
    }

    public static zzkk zzak(Context context) {
        zzv.zzr(context);
        if (zzawk == null) {
            synchronized (zzkk.class) {
                if (zzawk == null) {
                    zzawk = new zzkk(context);
                }
            }
        }
        return zzawk;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void zzb(zzkg zzkgVar) {
        zzv.zzbJ("deliver should be called from worker thread");
        zzv.zzb(zzkgVar.zzue(), "Measurement must be submitted");
        List<zzkm> listZzub = zzkgVar.zzub();
        if (listZzub.isEmpty()) {
            return;
        }
        HashSet hashSet = new HashSet();
        for (zzkm zzkmVar : listZzub) {
            Uri uriZzfR = zzkmVar.zzfR();
            if (!hashSet.contains(uriZzfR)) {
                hashSet.add(uriZzfR);
                zzkmVar.zzb(zzkgVar);
            }
        }
    }

    public static void zzgF() {
        if (!(Thread.currentThread() instanceof zzc)) {
            throw new IllegalStateException("Call expected from worker thread");
        }
    }

    public Context getContext() {
        return this.mContext;
    }

    public void zza(Thread.UncaughtExceptionHandler uncaughtExceptionHandler) {
        this.zzawo = uncaughtExceptionHandler;
    }

    public <V> Future<V> zzb(Callable<V> callable) {
        zzv.zzr(callable);
        if (!(Thread.currentThread() instanceof zzc)) {
            return this.zzawn.submit(callable);
        }
        FutureTask futureTask = new FutureTask(callable);
        futureTask.run();
        return futureTask;
    }

    void zze(zzkg zzkgVar) {
        if (zzkgVar.zzui()) {
            throw new IllegalStateException("Measurement prototype can't be submitted");
        }
        if (zzkgVar.zzue()) {
            throw new IllegalStateException("Measurement can only be submitted once");
        }
        final zzkg zzkgVarZztZ = zzkgVar.zztZ();
        zzkgVarZztZ.zzuf();
        this.zzawn.execute(new Runnable() { // from class: com.google.android.gms.internal.zzkk.1
            @Override // java.lang.Runnable
            public void run() {
                zzkgVarZztZ.zzug().zza(zzkgVarZztZ);
                Iterator it = zzkk.this.zzawl.iterator();
                while (it.hasNext()) {
                    ((zzkl) it.next()).zza(zzkgVarZztZ);
                }
                zzkk.this.zzb(zzkgVarZztZ);
            }
        });
    }

    public void zze(Runnable runnable) {
        zzv.zzr(runnable);
        this.zzawn.submit(runnable);
    }

    public zzkp zzum() {
        if (this.zzGq == null) {
            synchronized (this) {
                if (this.zzGq == null) {
                    zzkp zzkpVar = new zzkp();
                    PackageManager packageManager = this.mContext.getPackageManager();
                    String packageName = this.mContext.getPackageName();
                    zzkpVar.setAppId(packageName);
                    zzkpVar.setAppInstallerId(packageManager.getInstallerPackageName(packageName));
                    String str = null;
                    try {
                        PackageInfo packageInfo = packageManager.getPackageInfo(this.mContext.getPackageName(), 0);
                        if (packageInfo != null) {
                            CharSequence applicationLabel = packageManager.getApplicationLabel(packageInfo.applicationInfo);
                            if (!TextUtils.isEmpty(applicationLabel)) {
                                packageName = applicationLabel.toString();
                            }
                            str = packageInfo.versionName;
                        }
                    } catch (PackageManager.NameNotFoundException e) {
                        Log.e("GAv4", "Error retrieving package info: appName set to " + packageName);
                    }
                    zzkpVar.setAppName(packageName);
                    zzkpVar.setAppVersion(str);
                    this.zzGq = zzkpVar;
                }
            }
        }
        return this.zzGq;
    }

    public zzkr zzun() {
        DisplayMetrics displayMetrics = this.mContext.getResources().getDisplayMetrics();
        zzkr zzkrVar = new zzkr();
        zzkrVar.setLanguage(zzal.zza(Locale.getDefault()));
        zzkrVar.zzgE(displayMetrics.widthPixels);
        zzkrVar.zzgF(displayMetrics.heightPixels);
        return zzkrVar;
    }
}