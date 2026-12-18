package khandroid.ext.apache.http.client.methods;

import java.net.URI;
import khandroid.ext.apache.http.annotation.NotThreadSafe;

/* JADX INFO: loaded from: classes.dex */
@NotThreadSafe
public class HttpGet extends HttpRequestBase {
    public static final String METHOD_NAME = "GET";

    public HttpGet() {
    }

    public HttpGet(URI uri) {
        setURI(uri);
    }

    public HttpGet(String uri) {
        setURI(URI.create(uri));
    }

    @Override // khandroid.ext.apache.http.client.methods.HttpRequestBase, khandroid.ext.apache.http.client.methods.HttpUriRequest
    public String getMethod() {
        return "GET";
    }
}