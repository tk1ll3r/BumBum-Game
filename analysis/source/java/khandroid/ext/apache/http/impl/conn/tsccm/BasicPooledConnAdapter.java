package khandroid.ext.apache.http.impl.conn.tsccm;

import khandroid.ext.apache.http.conn.ClientConnectionManager;
import khandroid.ext.apache.http.impl.conn.AbstractPoolEntry;
import khandroid.ext.apache.http.impl.conn.AbstractPooledConnAdapter;

/* JADX INFO: loaded from: classes.dex */
@Deprecated
public class BasicPooledConnAdapter extends AbstractPooledConnAdapter {
    protected BasicPooledConnAdapter(ThreadSafeClientConnManager tsccm, AbstractPoolEntry entry) {
        super(tsccm, entry);
        markReusable();
    }

    @Override // khandroid.ext.apache.http.impl.conn.AbstractClientConnAdapter
    protected ClientConnectionManager getManager() {
        return super.getManager();
    }

    @Override // khandroid.ext.apache.http.impl.conn.AbstractPooledConnAdapter
    protected AbstractPoolEntry getPoolEntry() {
        return super.getPoolEntry();
    }

    @Override // khandroid.ext.apache.http.impl.conn.AbstractPooledConnAdapter, khandroid.ext.apache.http.impl.conn.AbstractClientConnAdapter
    protected void detach() {
        super.detach();
    }
}