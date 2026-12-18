package khandroid.ext.apache.http.impl;

import khandroid.ext.apache.http.ConnectionReuseStrategy;
import khandroid.ext.apache.http.HttpResponse;
import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.protocol.HttpContext;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class NoConnectionReuseStrategy implements ConnectionReuseStrategy {
    @Override // khandroid.ext.apache.http.ConnectionReuseStrategy
    public boolean keepAlive(HttpResponse response, HttpContext context) {
        if (response == null) {
            throw new IllegalArgumentException("HTTP response may not be null");
        }
        if (context == null) {
            throw new IllegalArgumentException("HTTP context may not be null");
        }
        return false;
    }
}