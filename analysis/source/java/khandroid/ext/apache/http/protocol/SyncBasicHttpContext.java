package khandroid.ext.apache.http.protocol;

/* JADX INFO: loaded from: classes.dex */
@Deprecated
public class SyncBasicHttpContext extends BasicHttpContext {
    public SyncBasicHttpContext(HttpContext parentContext) {
        super(parentContext);
    }

    public SyncBasicHttpContext() {
    }

    @Override // khandroid.ext.apache.http.protocol.BasicHttpContext, khandroid.ext.apache.http.protocol.HttpContext
    public synchronized Object getAttribute(String id) {
        return super.getAttribute(id);
    }

    @Override // khandroid.ext.apache.http.protocol.BasicHttpContext, khandroid.ext.apache.http.protocol.HttpContext
    public synchronized void setAttribute(String id, Object obj) {
        super.setAttribute(id, obj);
    }

    @Override // khandroid.ext.apache.http.protocol.BasicHttpContext, khandroid.ext.apache.http.protocol.HttpContext
    public synchronized Object removeAttribute(String id) {
        return super.removeAttribute(id);
    }

    @Override // khandroid.ext.apache.http.protocol.BasicHttpContext
    public synchronized void clear() {
        super.clear();
    }
}