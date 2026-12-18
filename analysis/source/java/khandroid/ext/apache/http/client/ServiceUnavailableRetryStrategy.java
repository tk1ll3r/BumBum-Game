package khandroid.ext.apache.http.client;

import khandroid.ext.apache.http.HttpResponse;
import khandroid.ext.apache.http.protocol.HttpContext;

/* JADX INFO: loaded from: classes.dex */
public interface ServiceUnavailableRetryStrategy {
    long getRetryInterval();

    boolean retryRequest(HttpResponse httpResponse, int i, HttpContext httpContext);
}