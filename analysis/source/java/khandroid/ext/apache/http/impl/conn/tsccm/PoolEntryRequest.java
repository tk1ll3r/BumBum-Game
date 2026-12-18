package khandroid.ext.apache.http.impl.conn.tsccm;

import java.util.concurrent.TimeUnit;
import khandroid.ext.apache.http.conn.ConnectionPoolTimeoutException;

/* JADX INFO: loaded from: classes.dex */
@Deprecated
public interface PoolEntryRequest {
    void abortRequest();

    BasicPoolEntry getPoolEntry(long j, TimeUnit timeUnit) throws InterruptedException, ConnectionPoolTimeoutException;
}