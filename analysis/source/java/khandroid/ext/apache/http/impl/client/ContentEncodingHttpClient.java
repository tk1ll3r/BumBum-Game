package khandroid.ext.apache.http.impl.client;

import khandroid.ext.apache.http.annotation.ThreadSafe;
import khandroid.ext.apache.http.client.protocol.RequestAcceptEncoding;
import khandroid.ext.apache.http.client.protocol.ResponseContentEncoding;
import khandroid.ext.apache.http.conn.ClientConnectionManager;
import khandroid.ext.apache.http.params.HttpParams;
import khandroid.ext.apache.http.protocol.BasicHttpProcessor;

/* JADX INFO: loaded from: classes.dex */
@ThreadSafe
@Deprecated
public class ContentEncodingHttpClient extends DefaultHttpClient {
    public ContentEncodingHttpClient(ClientConnectionManager conman, HttpParams params) {
        super(conman, params);
    }

    public ContentEncodingHttpClient(HttpParams params) {
        this(null, params);
    }

    public ContentEncodingHttpClient() {
        this(null);
    }

    @Override // khandroid.ext.apache.http.impl.client.DefaultHttpClient, khandroid.ext.apache.http.impl.client.AbstractHttpClient
    protected BasicHttpProcessor createHttpProcessor() {
        BasicHttpProcessor result = super.createHttpProcessor();
        result.addRequestInterceptor(new RequestAcceptEncoding());
        result.addResponseInterceptor(new ResponseContentEncoding());
        return result;
    }
}