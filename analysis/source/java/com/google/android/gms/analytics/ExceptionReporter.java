package com.google.android.gms.analytics;

import android.content.Context;
import com.google.android.gms.analytics.internal.zzad;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes.dex */
public class ExceptionReporter implements Thread.UncaughtExceptionHandler {
    private final Context mContext;
    private final Thread.UncaughtExceptionHandler zzEs;
    private final Tracker zzEt;
    private ExceptionParser zzEu;
    private GoogleAnalytics zzEv;

    public ExceptionReporter(Tracker tracker, Thread.UncaughtExceptionHandler originalHandler, Context context) {
        if (tracker == null) {
            throw new NullPointerException("tracker cannot be null");
        }
        if (context == null) {
            throw new NullPointerException("context cannot be null");
        }
        this.zzEs = originalHandler;
        this.zzEt = tracker;
        this.zzEu = new StandardExceptionParser(context, new ArrayList());
        this.mContext = context.getApplicationContext();
        zzad.zzam("ExceptionReporter created, original handler is " + (originalHandler == null ? "null" : originalHandler.getClass().getName()));
    }

    public ExceptionParser getExceptionParser() {
        return this.zzEu;
    }

    public void setExceptionParser(ExceptionParser exceptionParser) {
        this.zzEu = exceptionParser;
    }

    @Override // java.lang.Thread.UncaughtExceptionHandler
    public void uncaughtException(Thread t, Throwable e) {
        String description = "UncaughtException";
        if (this.zzEu != null) {
            description = this.zzEu.getDescription(t != null ? t.getName() : null, e);
        }
        zzad.zzam("Reporting uncaught exception: " + description);
        this.zzEt.send(new HitBuilders.ExceptionBuilder().setDescription(description).setFatal(true).build());
        GoogleAnalytics googleAnalyticsZzfT = zzfT();
        googleAnalyticsZzfT.dispatchLocalHits();
        googleAnalyticsZzfT.zzfY();
        if (this.zzEs != null) {
            zzad.zzam("Passing exception to the original handler");
            this.zzEs.uncaughtException(t, e);
        }
    }

    GoogleAnalytics zzfT() {
        if (this.zzEv == null) {
            this.zzEv = GoogleAnalytics.getInstance(this.mContext);
        }
        return this.zzEv;
    }

    Thread.UncaughtExceptionHandler zzfU() {
        return this.zzEs;
    }
}