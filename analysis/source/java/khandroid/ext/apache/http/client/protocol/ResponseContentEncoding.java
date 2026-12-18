package khandroid.ext.apache.http.client.protocol;

import java.io.IOException;
import java.util.Locale;
import khandroid.ext.apache.http.Header;
import khandroid.ext.apache.http.HeaderElement;
import khandroid.ext.apache.http.HttpEntity;
import khandroid.ext.apache.http.HttpException;
import khandroid.ext.apache.http.HttpResponse;
import khandroid.ext.apache.http.HttpResponseInterceptor;
import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.client.entity.DeflateDecompressingEntity;
import khandroid.ext.apache.http.client.entity.GzipDecompressingEntity;
import khandroid.ext.apache.http.protocol.HttpContext;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class ResponseContentEncoding implements HttpResponseInterceptor {
    public static final String UNCOMPRESSED = "http.client.response.uncompressed";

    @Override // khandroid.ext.apache.http.HttpResponseInterceptor
    public void process(HttpResponse response, HttpContext context) throws HttpException, IOException {
        Header ceheader;
        HttpEntity entity = response.getEntity();
        if (entity != null && (ceheader = entity.getContentEncoding()) != null) {
            HeaderElement[] codecs = ceheader.getElements();
            int len$ = codecs.length;
            if (0 < len$) {
                HeaderElement codec = codecs[0];
                String codecname = codec.getName().toLowerCase(Locale.US);
                if ("gzip".equals(codecname) || "x-gzip".equals(codecname)) {
                    response.setEntity(new GzipDecompressingEntity(response.getEntity()));
                    if (context != null) {
                        context.setAttribute(UNCOMPRESSED, true);
                        return;
                    }
                    return;
                }
                if ("deflate".equals(codecname)) {
                    response.setEntity(new DeflateDecompressingEntity(response.getEntity()));
                    if (context != null) {
                        context.setAttribute(UNCOMPRESSED, true);
                        return;
                    }
                    return;
                }
                if (!"identity".equals(codecname)) {
                    throw new HttpException("Unsupported Content-Coding: " + codec.getName());
                }
            }
        }
    }
}