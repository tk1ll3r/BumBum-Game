package khandroid.ext.apache.http;

import java.net.InetAddress;

/* JADX INFO: loaded from: classes.dex */
public interface HttpInetConnection extends HttpConnection {
    InetAddress getLocalAddress();

    int getLocalPort();

    InetAddress getRemoteAddress();

    int getRemotePort();
}