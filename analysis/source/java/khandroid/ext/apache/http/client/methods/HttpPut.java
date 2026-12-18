package khandroid.ext.apache.http.client.methods;

import java.net.URI;
import khandroid.ext.apache.http.annotation.NotThreadSafe;

/* JADX INFO: loaded from: classes.dex */
@NotThreadSafe
public class HttpPut extends HttpEntityEnclosingRequestBase {
    public static final String METHOD_NAME = "PUT";

    public HttpPut() {
    }

    public HttpPut(URI uri) {
        setURI(uri);
    }

    public HttpPut(String uri) {
        setURI(URI.create(uri));
    }

    @Override // khandroid.ext.apache.http.client.methods.HttpRequestBase, khandroid.ext.apache.http.client.methods.HttpUriRequest
    public String getMethod() {
        return "PUT";
    }
}