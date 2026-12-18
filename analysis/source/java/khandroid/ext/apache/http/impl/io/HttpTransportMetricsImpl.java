package khandroid.ext.apache.http.impl.io;

import khandroid.ext.apache.http.annotation.NotThreadSafe;
import khandroid.ext.apache.http.io.HttpTransportMetrics;

/* JADX INFO: loaded from: classes.dex */
@NotThreadSafe
public class HttpTransportMetricsImpl implements HttpTransportMetrics {
    private long bytesTransferred = 0;

    @Override // khandroid.ext.apache.http.io.HttpTransportMetrics
    public long getBytesTransferred() {
        return this.bytesTransferred;
    }

    public void setBytesTransferred(long count) {
        this.bytesTransferred = count;
    }

    public void incrementBytesTransferred(long count) {
        this.bytesTransferred += count;
    }

    @Override // khandroid.ext.apache.http.io.HttpTransportMetrics
    public void reset() {
        this.bytesTransferred = 0L;
    }
}