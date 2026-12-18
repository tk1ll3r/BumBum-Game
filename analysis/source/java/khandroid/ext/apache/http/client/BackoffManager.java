package khandroid.ext.apache.http.client;

import khandroid.ext.apache.http.conn.routing.HttpRoute;

/* JADX INFO: loaded from: classes.dex */
public interface BackoffManager {
    void backOff(HttpRoute httpRoute);

    void probe(HttpRoute httpRoute);
}