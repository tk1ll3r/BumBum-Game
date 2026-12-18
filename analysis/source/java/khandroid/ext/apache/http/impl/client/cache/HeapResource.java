package khandroid.ext.apache.http.impl.client.cache;

import java.io.ByteArrayInputStream;
import java.io.InputStream;
import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.client.cache.Resource;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class HeapResource implements Resource {
    private static final long serialVersionUID = -2078599905620463394L;
    private final byte[] b;

    public HeapResource(byte[] b) {
        this.b = b;
    }

    byte[] getByteArray() {
        return this.b;
    }

    @Override // khandroid.ext.apache.http.client.cache.Resource
    public InputStream getInputStream() {
        return new ByteArrayInputStream(this.b);
    }

    @Override // khandroid.ext.apache.http.client.cache.Resource
    public long length() {
        return this.b.length;
    }

    @Override // khandroid.ext.apache.http.client.cache.Resource
    public void dispose() {
    }
}