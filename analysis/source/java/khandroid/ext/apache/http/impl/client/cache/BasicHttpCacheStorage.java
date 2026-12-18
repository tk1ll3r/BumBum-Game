package khandroid.ext.apache.http.impl.client.cache;

import java.io.IOException;
import khandroid.ext.apache.http.annotation.ThreadSafe;
import khandroid.ext.apache.http.client.cache.HttpCacheEntry;
import khandroid.ext.apache.http.client.cache.HttpCacheStorage;
import khandroid.ext.apache.http.client.cache.HttpCacheUpdateCallback;

/* JADX INFO: loaded from: classes.dex */
@ThreadSafe
public class BasicHttpCacheStorage implements HttpCacheStorage {
    private final CacheMap entries;

    public BasicHttpCacheStorage(CacheConfig config) {
        this.entries = new CacheMap(config.getMaxCacheEntries());
    }

    @Override // khandroid.ext.apache.http.client.cache.HttpCacheStorage
    public synchronized void putEntry(String url, HttpCacheEntry entry) throws IOException {
        this.entries.put(url, entry);
    }

    @Override // khandroid.ext.apache.http.client.cache.HttpCacheStorage
    public synchronized HttpCacheEntry getEntry(String url) throws IOException {
        return this.entries.get(url);
    }

    @Override // khandroid.ext.apache.http.client.cache.HttpCacheStorage
    public synchronized void removeEntry(String url) throws IOException {
        this.entries.remove(url);
    }

    @Override // khandroid.ext.apache.http.client.cache.HttpCacheStorage
    public synchronized void updateEntry(String url, HttpCacheUpdateCallback callback) throws IOException {
        HttpCacheEntry existingEntry = this.entries.get(url);
        this.entries.put(url, callback.update(existingEntry));
    }
}