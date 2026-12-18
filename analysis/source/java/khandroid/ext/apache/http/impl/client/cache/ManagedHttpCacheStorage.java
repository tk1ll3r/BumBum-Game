package khandroid.ext.apache.http.impl.client.cache;

import java.io.IOException;
import java.lang.ref.ReferenceQueue;
import java.util.HashSet;
import java.util.Set;
import khandroid.ext.apache.http.annotation.ThreadSafe;
import khandroid.ext.apache.http.client.cache.HttpCacheEntry;
import khandroid.ext.apache.http.client.cache.HttpCacheStorage;
import khandroid.ext.apache.http.client.cache.HttpCacheUpdateCallback;
import khandroid.ext.apache.http.client.cache.Resource;

/* JADX INFO: loaded from: classes.dex */
@ThreadSafe
public class ManagedHttpCacheStorage implements HttpCacheStorage {
    private final CacheMap entries;
    private final ReferenceQueue<HttpCacheEntry> morque = new ReferenceQueue<>();
    private final Set<ResourceReference> resources = new HashSet();
    private volatile boolean shutdown;

    public ManagedHttpCacheStorage(CacheConfig config) {
        this.entries = new CacheMap(config.getMaxCacheEntries());
    }

    private void ensureValidState() throws IllegalStateException {
        if (this.shutdown) {
            throw new IllegalStateException("Cache has been shut down");
        }
    }

    private void keepResourceReference(HttpCacheEntry entry) {
        Resource resource = entry.getResource();
        if (resource != null) {
            ResourceReference ref = new ResourceReference(entry, this.morque);
            this.resources.add(ref);
        }
    }

    @Override // khandroid.ext.apache.http.client.cache.HttpCacheStorage
    public void putEntry(String url, HttpCacheEntry entry) throws IOException {
        if (url == null) {
            throw new IllegalArgumentException("URL may not be null");
        }
        if (entry == null) {
            throw new IllegalArgumentException("Cache entry may not be null");
        }
        ensureValidState();
        synchronized (this) {
            this.entries.put(url, entry);
            keepResourceReference(entry);
        }
    }

    @Override // khandroid.ext.apache.http.client.cache.HttpCacheStorage
    public HttpCacheEntry getEntry(String url) throws IOException {
        HttpCacheEntry httpCacheEntry;
        if (url == null) {
            throw new IllegalArgumentException("URL may not be null");
        }
        ensureValidState();
        synchronized (this) {
            httpCacheEntry = this.entries.get(url);
        }
        return httpCacheEntry;
    }

    @Override // khandroid.ext.apache.http.client.cache.HttpCacheStorage
    public void removeEntry(String url) throws IOException {
        if (url == null) {
            throw new IllegalArgumentException("URL may not be null");
        }
        ensureValidState();
        synchronized (this) {
            this.entries.remove(url);
        }
    }

    @Override // khandroid.ext.apache.http.client.cache.HttpCacheStorage
    public void updateEntry(String url, HttpCacheUpdateCallback callback) throws IOException {
        if (url == null) {
            throw new IllegalArgumentException("URL may not be null");
        }
        if (callback == null) {
            throw new IllegalArgumentException("Callback may not be null");
        }
        ensureValidState();
        synchronized (this) {
            HttpCacheEntry existing = this.entries.get(url);
            HttpCacheEntry updated = callback.update(existing);
            this.entries.put(url, updated);
            if (existing != updated) {
                keepResourceReference(updated);
            }
        }
    }

    public void cleanResources() {
        if (this.shutdown) {
            return;
        }
        while (true) {
            ResourceReference ref = (ResourceReference) this.morque.poll();
            if (ref != null) {
                synchronized (this) {
                    this.resources.remove(ref);
                }
                ref.getResource().dispose();
            } else {
                return;
            }
        }
    }

    public void shutdown() {
        if (!this.shutdown) {
            this.shutdown = true;
            synchronized (this) {
                this.entries.clear();
                for (ResourceReference ref : this.resources) {
                    ref.getResource().dispose();
                }
                this.resources.clear();
                while (this.morque.poll() != null) {
                }
            }
        }
    }
}