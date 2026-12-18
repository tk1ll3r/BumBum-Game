package khandroid.ext.apache.http.conn.ssl;

import khandroid.ext.apache.http.annotation.Immutable;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class AllowAllHostnameVerifier extends AbstractVerifier {
    @Override // khandroid.ext.apache.http.conn.ssl.X509HostnameVerifier
    public final void verify(String host, String[] cns, String[] subjectAlts) {
    }

    public final String toString() {
        return "ALLOW_ALL";
    }
}