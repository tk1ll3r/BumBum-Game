package khandroid.ext.apache.http.impl.client.cache;

import java.util.Locale;
import khandroid.ext.apache.http.Header;
import khandroid.ext.apache.http.HeaderIterator;
import khandroid.ext.apache.http.HttpEntity;
import khandroid.ext.apache.http.HttpResponse;
import khandroid.ext.apache.http.HttpVersion;
import khandroid.ext.apache.http.ProtocolVersion;
import khandroid.ext.apache.http.StatusLine;
import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.message.AbstractHttpMessage;
import khandroid.ext.apache.http.message.BasicStatusLine;
import khandroid.ext.apache.http.params.BasicHttpParams;
import khandroid.ext.apache.http.params.HttpParams;

/* JADX INFO: loaded from: classes.dex */
@Immutable
final class OptionsHttp11Response extends AbstractHttpMessage implements HttpResponse {
    private final StatusLine statusLine = new BasicStatusLine(HttpVersion.HTTP_1_1, 501, "");
    private final ProtocolVersion version = HttpVersion.HTTP_1_1;

    OptionsHttp11Response() {
    }

    @Override // khandroid.ext.apache.http.HttpResponse
    public StatusLine getStatusLine() {
        return this.statusLine;
    }

    @Override // khandroid.ext.apache.http.HttpResponse
    public void setStatusLine(StatusLine statusline) {
    }

    @Override // khandroid.ext.apache.http.HttpResponse
    public void setStatusLine(ProtocolVersion ver, int code) {
    }

    @Override // khandroid.ext.apache.http.HttpResponse
    public void setStatusLine(ProtocolVersion ver, int code, String reason) {
    }

    @Override // khandroid.ext.apache.http.HttpResponse
    public void setStatusCode(int code) throws IllegalStateException {
    }

    @Override // khandroid.ext.apache.http.HttpResponse
    public void setReasonPhrase(String reason) throws IllegalStateException {
    }

    @Override // khandroid.ext.apache.http.HttpResponse
    public HttpEntity getEntity() {
        return null;
    }

    @Override // khandroid.ext.apache.http.HttpResponse
    public void setEntity(HttpEntity entity) {
    }

    @Override // khandroid.ext.apache.http.HttpResponse
    public Locale getLocale() {
        return null;
    }

    @Override // khandroid.ext.apache.http.HttpResponse
    public void setLocale(Locale loc) {
    }

    @Override // khandroid.ext.apache.http.HttpMessage
    public ProtocolVersion getProtocolVersion() {
        return this.version;
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public boolean containsHeader(String name) {
        return this.headergroup.containsHeader(name);
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public Header[] getHeaders(String name) {
        return this.headergroup.getHeaders(name);
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public Header getFirstHeader(String name) {
        return this.headergroup.getFirstHeader(name);
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public Header getLastHeader(String name) {
        return this.headergroup.getLastHeader(name);
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public Header[] getAllHeaders() {
        return this.headergroup.getAllHeaders();
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public void addHeader(Header header) {
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public void addHeader(String name, String value) {
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public void setHeader(Header header) {
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public void setHeader(String name, String value) {
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public void setHeaders(Header[] headers) {
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public void removeHeader(Header header) {
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public void removeHeaders(String name) {
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public HeaderIterator headerIterator() {
        return this.headergroup.iterator();
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public HeaderIterator headerIterator(String name) {
        return this.headergroup.iterator(name);
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public HttpParams getParams() {
        if (this.params == null) {
            this.params = new BasicHttpParams();
        }
        return this.params;
    }

    @Override // khandroid.ext.apache.http.message.AbstractHttpMessage, khandroid.ext.apache.http.HttpMessage
    public void setParams(HttpParams params) {
    }
}