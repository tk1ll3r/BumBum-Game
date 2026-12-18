package khandroid.ext.apache.http.client;

import khandroid.ext.apache.http.HttpHost;
import khandroid.ext.apache.http.auth.AuthScheme;

/* JADX INFO: loaded from: classes.dex */
public interface AuthCache {
    void clear();

    AuthScheme get(HttpHost httpHost);

    void put(HttpHost httpHost, AuthScheme authScheme);

    void remove(HttpHost httpHost);
}