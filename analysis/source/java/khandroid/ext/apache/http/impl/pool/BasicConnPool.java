package khandroid.ext.apache.http.impl.pool;

import java.util.concurrent.atomic.AtomicLong;
import khandroid.ext.apache.http.HttpClientConnection;
import khandroid.ext.apache.http.HttpHost;
import khandroid.ext.apache.http.annotation.ThreadSafe;
import khandroid.ext.apache.http.params.HttpParams;
import khandroid.ext.apache.http.pool.AbstractConnPool;
import khandroid.ext.apache.http.pool.ConnFactory;

/* JADX INFO: loaded from: classes.dex */
@ThreadSafe
public class BasicConnPool extends AbstractConnPool<HttpHost, HttpClientConnection, BasicPoolEntry> {
    private static AtomicLong COUNTER = new AtomicLong();

    public BasicConnPool(ConnFactory<HttpHost, HttpClientConnection> connFactory) {
        super(connFactory, 2, 20);
    }

    public BasicConnPool(HttpParams params) {
        super(new BasicConnFactory(params), 2, 20);
    }

    /* JADX INFO: Access modifiers changed from: protected */
    @Override // khandroid.ext.apache.http.pool.AbstractConnPool
    public BasicPoolEntry createEntry(HttpHost host, HttpClientConnection conn) {
        return new BasicPoolEntry(Long.toString(COUNTER.getAndIncrement()), host, conn);
    }
}