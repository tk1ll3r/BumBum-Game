package khandroid.ext.apache.http.client.protocol;

import java.io.IOException;
import java.util.Collection;
import khandroid.ext.apache.http.Header;
import khandroid.ext.apache.http.HttpException;
import khandroid.ext.apache.http.HttpRequest;
import khandroid.ext.apache.http.HttpRequestInterceptor;
import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.protocol.HttpContext;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class RequestDefaultHeaders implements HttpRequestInterceptor {
    @Override // khandroid.ext.apache.http.HttpRequestInterceptor
    public void process(HttpRequest request, HttpContext context) throws HttpException, IOException {
        Collection<Header> defHeaders;
        if (request == null) {
            throw new IllegalArgumentException("HTTP request may not be null");
        }
        String method = request.getRequestLine().getMethod();
        if (!method.equalsIgnoreCase("CONNECT") && (defHeaders = (Collection) request.getParams().getParameter("http.default-headers")) != null) {
            for (Header defHeader : defHeaders) {
                request.addHeader(defHeader);
            }
        }
    }
}