package khandroid.ext.apache.http.client;

import khandroid.ext.apache.http.HttpResponse;

/* JADX INFO: loaded from: classes.dex */
public interface ConnectionBackoffStrategy {
    boolean shouldBackoff(Throwable th);

    boolean shouldBackoff(HttpResponse httpResponse);
}