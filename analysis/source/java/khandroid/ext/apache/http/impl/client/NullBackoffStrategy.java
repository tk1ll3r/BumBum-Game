package khandroid.ext.apache.http.impl.client;

import khandroid.ext.apache.http.HttpResponse;
import khandroid.ext.apache.http.client.ConnectionBackoffStrategy;

/* JADX INFO: loaded from: classes.dex */
public class NullBackoffStrategy implements ConnectionBackoffStrategy {
    @Override // khandroid.ext.apache.http.client.ConnectionBackoffStrategy
    public boolean shouldBackoff(Throwable t) {
        return false;
    }

    @Override // khandroid.ext.apache.http.client.ConnectionBackoffStrategy
    public boolean shouldBackoff(HttpResponse resp) {
        return false;
    }
}