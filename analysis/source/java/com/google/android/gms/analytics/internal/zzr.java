package com.google.android.gms.analytics.internal;

import android.util.Log;
import com.google.android.gms.analytics.Logger;

/* JADX INFO: loaded from: classes.dex */
class zzr implements Logger {
    private boolean zzEC;
    private int zzGV = 2;

    zzr() {
    }

    @Override // com.google.android.gms.analytics.Logger
    public void error(Exception exception) {
    }

    @Override // com.google.android.gms.analytics.Logger
    public void error(String msg) {
    }

    @Override // com.google.android.gms.analytics.Logger
    public int getLogLevel() {
        return this.zzGV;
    }

    @Override // com.google.android.gms.analytics.Logger
    public void info(String msg) {
    }

    @Override // com.google.android.gms.analytics.Logger
    public void setLogLevel(int level) {
        this.zzGV = level;
        if (this.zzEC) {
            return;
        }
        Log.i(zzx.zzHf.get(), "Logger is deprecated. To enable debug logging, please run:\nadb shell setprop log.tag." + zzx.zzHf.get() + " DEBUG");
        this.zzEC = true;
    }

    @Override // com.google.android.gms.analytics.Logger
    public void verbose(String msg) {
    }

    @Override // com.google.android.gms.analytics.Logger
    public void warn(String msg) {
    }
}