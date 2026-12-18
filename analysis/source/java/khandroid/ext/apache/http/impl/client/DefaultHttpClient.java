package khandroid.ext.apache.http.impl.client;

import khandroid.ext.apache.http.HttpVersion;
import khandroid.ext.apache.http.annotation.ThreadSafe;
import khandroid.ext.apache.http.client.protocol.RequestAddCookies;
import khandroid.ext.apache.http.client.protocol.RequestAuthCache;
import khandroid.ext.apache.http.client.protocol.RequestClientConnControl;
import khandroid.ext.apache.http.client.protocol.RequestDefaultHeaders;
import khandroid.ext.apache.http.client.protocol.RequestProxyAuthentication;
import khandroid.ext.apache.http.client.protocol.RequestTargetAuthentication;
import khandroid.ext.apache.http.client.protocol.ResponseProcessCookies;
import khandroid.ext.apache.http.conn.ClientConnectionManager;
import khandroid.ext.apache.http.params.HttpConnectionParams;
import khandroid.ext.apache.http.params.HttpParams;
import khandroid.ext.apache.http.params.HttpProtocolParams;
import khandroid.ext.apache.http.params.SyncBasicHttpParams;
import khandroid.ext.apache.http.protocol.BasicHttpProcessor;
import khandroid.ext.apache.http.protocol.HTTP;
import khandroid.ext.apache.http.protocol.RequestContent;
import khandroid.ext.apache.http.protocol.RequestExpectContinue;
import khandroid.ext.apache.http.protocol.RequestTargetHost;
import khandroid.ext.apache.http.protocol.RequestUserAgent;
import khandroid.ext.apache.http.util.VersionInfo;

/* JADX INFO: loaded from: classes.dex */
@ThreadSafe
public class DefaultHttpClient extends AbstractHttpClient {
    public DefaultHttpClient(ClientConnectionManager conman, HttpParams params) {
        super(conman, params);
    }

    public DefaultHttpClient(ClientConnectionManager conman) {
        super(conman, null);
    }

    public DefaultHttpClient(HttpParams params) {
        super(null, params);
    }

    public DefaultHttpClient() {
        super(null, null);
    }

    @Override // khandroid.ext.apache.http.impl.client.AbstractHttpClient
    protected HttpParams createHttpParams() {
        HttpParams params = new SyncBasicHttpParams();
        setDefaultHttpParams(params);
        return params;
    }

    public static void setDefaultHttpParams(HttpParams params) {
        HttpProtocolParams.setVersion(params, HttpVersion.HTTP_1_1);
        HttpProtocolParams.setContentCharset(params, HTTP.DEF_CONTENT_CHARSET.name());
        HttpConnectionParams.setTcpNoDelay(params, true);
        HttpConnectionParams.setSocketBufferSize(params, 8192);
        VersionInfo vi = VersionInfo.loadVersionInfo("khandroid.ext.apache.http.client", DefaultHttpClient.class.getClassLoader());
        String release = vi != null ? vi.getRelease() : "UNAVAILABLE";
        HttpProtocolParams.setUserAgent(params, "Apache-HttpClient/" + release + " (java 1.5)");
    }

    @Override // khandroid.ext.apache.http.impl.client.AbstractHttpClient
    protected BasicHttpProcessor createHttpProcessor() {
        BasicHttpProcessor httpproc = new BasicHttpProcessor();
        httpproc.addInterceptor(new RequestDefaultHeaders());
        httpproc.addInterceptor(new RequestContent());
        httpproc.addInterceptor(new RequestTargetHost());
        httpproc.addInterceptor(new RequestClientConnControl());
        httpproc.addInterceptor(new RequestUserAgent());
        httpproc.addInterceptor(new RequestExpectContinue());
        httpproc.addInterceptor(new RequestAddCookies());
        httpproc.addInterceptor(new ResponseProcessCookies());
        httpproc.addInterceptor(new RequestAuthCache());
        httpproc.addInterceptor(new RequestTargetAuthentication());
        httpproc.addInterceptor(new RequestProxyAuthentication());
        return httpproc;
    }
}