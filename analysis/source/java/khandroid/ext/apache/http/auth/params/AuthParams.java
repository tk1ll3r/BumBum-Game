package khandroid.ext.apache.http.auth.params;

import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.params.HttpParams;
import khandroid.ext.apache.http.protocol.HTTP;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public final class AuthParams {
    private AuthParams() {
    }

    public static String getCredentialCharset(HttpParams params) {
        if (params == null) {
            throw new IllegalArgumentException("HTTP parameters may not be null");
        }
        String charset = (String) params.getParameter("http.auth.credential-charset");
        if (charset == null) {
            return HTTP.DEF_PROTOCOL_CHARSET.name();
        }
        return charset;
    }

    public static void setCredentialCharset(HttpParams params, String charset) {
        if (params == null) {
            throw new IllegalArgumentException("HTTP parameters may not be null");
        }
        params.setParameter("http.auth.credential-charset", charset);
    }
}