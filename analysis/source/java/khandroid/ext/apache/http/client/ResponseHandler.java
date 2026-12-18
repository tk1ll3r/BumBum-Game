package khandroid.ext.apache.http.client;

import java.io.IOException;
import khandroid.ext.apache.http.HttpResponse;

/* JADX INFO: loaded from: classes.dex */
public interface ResponseHandler<T> {
    T handleResponse(HttpResponse httpResponse) throws IOException;
}