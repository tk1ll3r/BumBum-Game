package khandroid.ext.apache.http.conn.ssl;

import javax.net.ssl.SSLException;
import khandroid.ext.apache.http.annotation.Immutable;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class BrowserCompatHostnameVerifier extends AbstractVerifier {
    @Override // khandroid.ext.apache.http.conn.ssl.X509HostnameVerifier
    public final void verify(String host, String[] cns, String[] subjectAlts) throws SSLException {
        verify(host, cns, subjectAlts, false);
    }

    public final String toString() {
        return "BROWSER_COMPATIBLE";
    }
}