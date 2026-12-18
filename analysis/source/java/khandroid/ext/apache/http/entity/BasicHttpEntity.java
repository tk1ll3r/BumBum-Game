package khandroid.ext.apache.http.entity;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import khandroid.ext.apache.http.annotation.NotThreadSafe;

/* JADX INFO: loaded from: classes.dex */
@NotThreadSafe
public class BasicHttpEntity extends AbstractHttpEntity {
    private InputStream content;
    private long length = -1;

    @Override // khandroid.ext.apache.http.HttpEntity
    public long getContentLength() {
        return this.length;
    }

    @Override // khandroid.ext.apache.http.HttpEntity
    public InputStream getContent() throws IllegalStateException {
        if (this.content == null) {
            throw new IllegalStateException("Content has not been provided");
        }
        return this.content;
    }

    @Override // khandroid.ext.apache.http.HttpEntity
    public boolean isRepeatable() {
        return false;
    }

    public void setContentLength(long len) {
        this.length = len;
    }

    public void setContent(InputStream instream) {
        this.content = instream;
    }

    @Override // khandroid.ext.apache.http.HttpEntity
    public void writeTo(OutputStream outstream) throws IOException {
        if (outstream == null) {
            throw new IllegalArgumentException("Output stream may not be null");
        }
        InputStream instream = getContent();
        try {
            byte[] tmp = new byte[2048];
            while (true) {
                int l = instream.read(tmp);
                if (l != -1) {
                    outstream.write(tmp, 0, l);
                } else {
                    instream.close();
                    return;
                }
            }
        } catch (Throwable th) {
            instream.close();
            throw th;
        }
    }

    @Override // khandroid.ext.apache.http.HttpEntity
    public boolean isStreaming() {
        return this.content != null;
    }

    @Override // khandroid.ext.apache.http.entity.AbstractHttpEntity, khandroid.ext.apache.http.HttpEntity
    @Deprecated
    public void consumeContent() throws IOException {
        if (this.content != null) {
            this.content.close();
        }
    }
}