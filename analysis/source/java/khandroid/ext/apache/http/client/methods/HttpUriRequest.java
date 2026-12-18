package khandroid.ext.apache.http.client.methods;

import java.net.URI;
import khandroid.ext.apache.http.HttpRequest;

/* JADX INFO: loaded from: classes.dex */
public interface HttpUriRequest extends HttpRequest {
    void abort() throws UnsupportedOperationException;

    String getMethod();

    URI getURI();

    boolean isAborted();
}