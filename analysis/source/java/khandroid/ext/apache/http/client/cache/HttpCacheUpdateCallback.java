package khandroid.ext.apache.http.client.cache;

import java.io.IOException;

/* JADX INFO: loaded from: classes.dex */
public interface HttpCacheUpdateCallback {
    HttpCacheEntry update(HttpCacheEntry httpCacheEntry) throws IOException;
}