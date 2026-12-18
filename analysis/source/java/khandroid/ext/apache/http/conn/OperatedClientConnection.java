package khandroid.ext.apache.http.conn;

import java.io.IOException;
import java.net.Socket;
import khandroid.ext.apache.http.HttpClientConnection;
import khandroid.ext.apache.http.HttpHost;
import khandroid.ext.apache.http.HttpInetConnection;
import khandroid.ext.apache.http.params.HttpParams;

/* JADX INFO: loaded from: classes.dex */
public interface OperatedClientConnection extends HttpClientConnection, HttpInetConnection {
    Socket getSocket();

    HttpHost getTargetHost();

    boolean isSecure();

    void openCompleted(boolean z, HttpParams httpParams) throws IOException;

    void opening(Socket socket, HttpHost httpHost) throws IOException;

    void update(Socket socket, HttpHost httpHost, boolean z, HttpParams httpParams) throws IOException;
}