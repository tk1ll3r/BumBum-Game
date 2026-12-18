package khandroid.ext.apache.http.conn;

import javax.net.ssl.SSLSession;
import khandroid.ext.apache.http.HttpInetConnection;
import khandroid.ext.apache.http.conn.routing.HttpRoute;

/* JADX INFO: loaded from: classes.dex */
public interface HttpRoutedConnection extends HttpInetConnection {
    HttpRoute getRoute();

    SSLSession getSSLSession();

    boolean isSecure();
}