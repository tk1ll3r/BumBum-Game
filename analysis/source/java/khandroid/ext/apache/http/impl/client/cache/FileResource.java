package khandroid.ext.apache.http.impl.client.cache;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import khandroid.ext.apache.http.annotation.ThreadSafe;
import khandroid.ext.apache.http.client.cache.Resource;

/* JADX INFO: loaded from: classes.dex */
@ThreadSafe
public class FileResource implements Resource {
    private static final long serialVersionUID = 4132244415919043397L;
    private volatile boolean disposed = false;
    private final File file;

    public FileResource(File file) {
        this.file = file;
    }

    synchronized File getFile() {
        return this.file;
    }

    @Override // khandroid.ext.apache.http.client.cache.Resource
    public synchronized InputStream getInputStream() throws IOException {
        return new FileInputStream(this.file);
    }

    @Override // khandroid.ext.apache.http.client.cache.Resource
    public synchronized long length() {
        return this.file.length();
    }

    @Override // khandroid.ext.apache.http.client.cache.Resource
    public synchronized void dispose() {
        if (!this.disposed) {
            this.disposed = true;
            this.file.delete();
        }
    }
}