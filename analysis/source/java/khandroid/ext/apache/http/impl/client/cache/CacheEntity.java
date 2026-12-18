package khandroid.ext.apache.http.impl.client.cache;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.Serializable;
import khandroid.ext.apache.http.Header;
import khandroid.ext.apache.http.HttpEntity;
import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.client.cache.HttpCacheEntry;

/* JADX INFO: loaded from: classes.dex */
@Immutable
class CacheEntity implements HttpEntity, Serializable {
    private static final long serialVersionUID = -3467082284120936233L;
    private final HttpCacheEntry cacheEntry;

    public CacheEntity(HttpCacheEntry cacheEntry) {
        this.cacheEntry = cacheEntry;
    }

    @Override // khandroid.ext.apache.http.HttpEntity
    public Header getContentType() {
        return this.cacheEntry.getFirstHeader("Content-Type");
    }

    @Override // khandroid.ext.apache.http.HttpEntity
    public Header getContentEncoding() {
        return this.cacheEntry.getFirstHeader("Content-Encoding");
    }

    @Override // khandroid.ext.apache.http.HttpEntity
    public boolean isChunked() {
        return false;
    }

    @Override // khandroid.ext.apache.http.HttpEntity
    public boolean isRepeatable() {
        return true;
    }

    @Override // khandroid.ext.apache.http.HttpEntity
    public long getContentLength() {
        return this.cacheEntry.getResource().length();
    }

    @Override // khandroid.ext.apache.http.HttpEntity
    public InputStream getContent() throws IOException {
        return this.cacheEntry.getResource().getInputStream();
    }

    @Override // khandroid.ext.apache.http.HttpEntity
    public void writeTo(OutputStream outstream) throws IOException {
        if (outstream == null) {
            throw new IllegalArgumentException("Output stream may not be null");
        }
        InputStream instream = this.cacheEntry.getResource().getInputStream();
        try {
            IOUtils.copy(instream, outstream);
        } finally {
            instream.close();
        }
    }

    @Override // khandroid.ext.apache.http.HttpEntity
    public boolean isStreaming() {
        return false;
    }

    @Override // khandroid.ext.apache.http.HttpEntity
    public void consumeContent() throws IOException {
    }

    public Object clone() throws CloneNotSupportedException {
        return super.clone();
    }
}