package khandroid.ext.apache.http.client.entity;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.zip.GZIPInputStream;
import khandroid.ext.apache.http.Header;
import khandroid.ext.apache.http.HttpEntity;

/* JADX INFO: loaded from: classes.dex */
public class GzipDecompressingEntity extends DecompressingEntity {
    @Override // khandroid.ext.apache.http.client.entity.DecompressingEntity, khandroid.ext.apache.http.entity.HttpEntityWrapper, khandroid.ext.apache.http.HttpEntity
    public /* bridge */ /* synthetic */ InputStream getContent() throws IOException {
        return super.getContent();
    }

    @Override // khandroid.ext.apache.http.client.entity.DecompressingEntity, khandroid.ext.apache.http.entity.HttpEntityWrapper, khandroid.ext.apache.http.HttpEntity
    public /* bridge */ /* synthetic */ void writeTo(OutputStream x0) throws IOException {
        super.writeTo(x0);
    }

    public GzipDecompressingEntity(HttpEntity entity) {
        super(entity);
    }

    @Override // khandroid.ext.apache.http.client.entity.DecompressingEntity
    InputStream decorate(InputStream wrapped) throws IOException {
        return new GZIPInputStream(wrapped);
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