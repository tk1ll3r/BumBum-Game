package khandroid.ext.apache.http.impl.client.cache;

import java.io.IOException;
import java.io.InputStream;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.io.OutputStream;
import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.client.cache.HttpCacheEntry;
import khandroid.ext.apache.http.client.cache.HttpCacheEntrySerializationException;
import khandroid.ext.apache.http.client.cache.HttpCacheEntrySerializer;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class DefaultHttpCacheEntrySerializer implements HttpCacheEntrySerializer {
    @Override // khandroid.ext.apache.http.client.cache.HttpCacheEntrySerializer
    public void writeTo(HttpCacheEntry cacheEntry, OutputStream os) throws IOException {
        ObjectOutputStream oos = new ObjectOutputStream(os);
        try {
            oos.writeObject(cacheEntry);
        } finally {
            oos.close();
        }
    }

    @Override // khandroid.ext.apache.http.client.cache.HttpCacheEntrySerializer
    public HttpCacheEntry readFrom(InputStream is) throws IOException {
        ObjectInputStream ois = new ObjectInputStream(is);
        try {
            try {
                HttpCacheEntry httpCacheEntry = (HttpCacheEntry) ois.readObject();
                ois.close();
                return httpCacheEntry;
            } catch (ClassNotFoundException ex) {
                throw new HttpCacheEntrySerializationException("Class not found: " + ex.getMessage(), ex);
            }
        } catch (Throwable th) {
            ois.close();
            throw th;
        }
    }
}