package khandroid.ext.apache.http.client.entity;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.PushbackInputStream;
import java.util.zip.DataFormatException;
import java.util.zip.Inflater;
import java.util.zip.InflaterInputStream;
import khandroid.ext.apache.http.Header;
import khandroid.ext.apache.http.HttpEntity;

/* JADX INFO: loaded from: classes.dex */
public class DeflateDecompressingEntity extends DecompressingEntity {
    @Override // khandroid.ext.apache.http.client.entity.DecompressingEntity, khandroid.ext.apache.http.entity.HttpEntityWrapper, khandroid.ext.apache.http.HttpEntity
    public /* bridge */ /* synthetic */ InputStream getContent() throws IOException {
        return super.getContent();
    }

    @Override // khandroid.ext.apache.http.client.entity.DecompressingEntity, khandroid.ext.apache.http.entity.HttpEntityWrapper, khandroid.ext.apache.http.HttpEntity
    public /* bridge */ /* synthetic */ void writeTo(OutputStream x0) throws IOException {
        super.writeTo(x0);
    }

    public DeflateDecompressingEntity(HttpEntity entity) {
        super(entity);
    }

    @Override // khandroid.ext.apache.http.client.entity.DecompressingEntity
    InputStream decorate(InputStream wrapped) throws IOException {
        int n;
        byte[] peeked = new byte[6];
        PushbackInputStream pushback = new PushbackInputStream(wrapped, peeked.length);
        int headerLength = pushback.read(peeked);
        if (headerLength == -1) {
            throw new IOException("Unable to read the response");
        }
        byte[] dummy = new byte[1];
        Inflater inf = new Inflater();
        while (true) {
            try {
                n = inf.inflate(dummy);
                if (n != 0) {
                    break;
                }
                if (inf.finished()) {
                    throw new IOException("Unable to read the response");
                }
                if (inf.needsDictionary()) {
                    break;
                }
                if (inf.needsInput()) {
                    inf.setInput(peeked);
                }
            } catch (DataFormatException e) {
                pushback.unread(peeked, 0, headerLength);
                return new InflaterInputStream(pushback, new Inflater(true));
            }
        }
        if (n == -1) {
            throw new IOException("Unable to read the response");
        }
        pushback.unread(peeked, 0, headerLength);
        return new InflaterInputStream(pushback);
    }

    @Override // khandroid.ext.apache.http.entity.HttpEntityWrapper, khandroid.ext.apache.http.HttpEntity
    public Header getContentEncoding() {
        return null;
    }

    @Override // khandroid.ext.apache.http.entity.HttpEntityWrapper, khandroid.ext.apache.http.HttpEntity
    public long getContentLength() {
        return -1L;
    }
}