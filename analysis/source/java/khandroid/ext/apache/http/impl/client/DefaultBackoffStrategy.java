package khandroid.ext.apache.http.impl.client;

import java.net.ConnectException;
import java.net.SocketTimeoutException;
import khandroid.ext.apache.http.HttpResponse;
import khandroid.ext.apache.http.client.ConnectionBackoffStrategy;

/* JADX INFO: loaded from: classes.dex */
public class DefaultBackoffStrategy implements ConnectionBackoffStrategy {
    @Override // khandroid.ext.apache.http.client.ConnectionBackoffStrategy
    public boolean shouldBackoff(Throwable t) {
        return (t instanceof SocketTimeoutException) || (t instanceof ConnectException);
    }

    @Override // khandroid.ext.apache.http.client.ConnectionBackoffStrategy
    public boolean shouldBackoff(HttpResponse resp) {
        return resp.getStatusLine().getStatusCode() == 503;
    }
}