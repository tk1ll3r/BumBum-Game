package khandroid.ext.apache.http.impl.pool;

import java.io.IOException;
import khandroid.ext.apache.http.HttpClientConnection;
import khandroid.ext.apache.http.HttpHost;
import khandroid.ext.apache.http.annotation.ThreadSafe;
import khandroid.ext.apache.http.pool.PoolEntry;

/* JADX INFO: loaded from: classes.dex */
@ThreadSafe
public class BasicPoolEntry extends PoolEntry<HttpHost, HttpClientConnection> {
    public BasicPoolEntry(String id, HttpHost route, HttpClientConnection conn) {
        super(id, route, conn);
    }

    @Override // khandroid.ext.apache.http.pool.PoolEntry
    public void close() {
        try {
            getConnection().close();
        } catch (IOException e) {
        }
    }

    @Override // khandroid.ext.apache.http.pool.PoolEntry
    public boolean isClosed() {
        return !getConnection().isOpen();
    }
}