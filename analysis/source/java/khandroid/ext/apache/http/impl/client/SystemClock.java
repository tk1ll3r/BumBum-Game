package khandroid.ext.apache.http.impl.client;

/* JADX INFO: loaded from: classes.dex */
class SystemClock implements Clock {
    SystemClock() {
    }

    @Override // khandroid.ext.apache.http.impl.client.Clock
    public long getCurrentTime() {
        return System.currentTimeMillis();
    }
}