package khandroid.ext.apache.http.impl.client.cache;

import java.util.LinkedHashMap;
import java.util.Map;
import khandroid.ext.apache.http.client.cache.HttpCacheEntry;

/* JADX INFO: loaded from: classes.dex */
final class CacheMap extends LinkedHashMap<String, HttpCacheEntry> {
    private static final long serialVersionUID = -7750025207539768511L;
    private final int maxEntries;

    CacheMap(int maxEntries) {
        super(20, 0.75f, true);
        this.maxEntries = maxEntries;
    }

    @Override // java.util.LinkedHashMap
    protected boolean removeEldestEntry(Map.Entry<String, HttpCacheEntry> eldest) {
        return size() > this.maxEntries;
    }
}