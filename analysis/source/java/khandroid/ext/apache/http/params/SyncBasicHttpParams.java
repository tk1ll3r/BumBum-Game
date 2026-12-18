package khandroid.ext.apache.http.params;

import khandroid.ext.apache.http.annotation.ThreadSafe;

/* JADX INFO: loaded from: classes.dex */
@ThreadSafe
public class SyncBasicHttpParams extends BasicHttpParams {
    private static final long serialVersionUID = 5387834869062660642L;

    @Override // khandroid.ext.apache.http.params.BasicHttpParams, khandroid.ext.apache.http.params.HttpParams
    public synchronized boolean removeParameter(String name) {
        return super.removeParameter(name);
    }

    @Override // khandroid.ext.apache.http.params.BasicHttpParams, khandroid.ext.apache.http.params.HttpParams
    public synchronized HttpParams setParameter(String name, Object value) {
        return super.setParameter(name, value);
    }

    @Override // khandroid.ext.apache.http.params.BasicHttpParams, khandroid.ext.apache.http.params.HttpParams
    public synchronized Object getParameter(String name) {
        return super.getParameter(name);
    }

    @Override // khandroid.ext.apache.http.params.BasicHttpParams
    public synchronized boolean isParameterSet(String name) {
        return super.isParameterSet(name);
    }

    @Override // khandroid.ext.apache.http.params.BasicHttpParams
    public synchronized boolean isParameterSetLocally(String name) {
        return super.isParameterSetLocally(name);
    }

    @Override // khandroid.ext.apache.http.params.BasicHttpParams
    public synchronized void setParameters(String[] names, Object value) {
        super.setParameters(names, value);
    }

    @Override // khandroid.ext.apache.http.params.BasicHttpParams
    public synchronized void clear() {
        super.clear();
    }

    @Override // khandroid.ext.apache.http.params.BasicHttpParams
    public synchronized Object clone() throws CloneNotSupportedException {
        return super.clone();
    }
}