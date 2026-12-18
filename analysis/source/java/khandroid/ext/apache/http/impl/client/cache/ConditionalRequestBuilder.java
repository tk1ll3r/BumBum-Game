package khandroid.ext.apache.http.impl.client.cache;

import java.util.Map;
import khandroid.ext.apache.http.Header;
import khandroid.ext.apache.http.HeaderElement;
import khandroid.ext.apache.http.HttpRequest;
import khandroid.ext.apache.http.ProtocolException;
import khandroid.ext.apache.http.androidextra.HttpClientAndroidLog;
import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.client.cache.HttpCacheEntry;
import khandroid.ext.apache.http.impl.client.RequestWrapper;

/* JADX INFO: loaded from: classes.dex */
@Immutable
class ConditionalRequestBuilder {
    private static final HttpClientAndroidLog log = new HttpClientAndroidLog(ConditionalRequestBuilder.class);

    ConditionalRequestBuilder() {
    }

    public HttpRequest buildConditionalRequest(HttpRequest request, HttpCacheEntry cacheEntry) throws ProtocolException {
        RequestWrapper wrapperRequest = new RequestWrapper(request);
        wrapperRequest.resetHeaders();
        Header eTag = cacheEntry.getFirstHeader("ETag");
        if (eTag != null) {
            wrapperRequest.setHeader("If-None-Match", eTag.getValue());
        }
        Header lastModified = cacheEntry.getFirstHeader("Last-Modified");
        if (lastModified != null) {
            wrapperRequest.setHeader("If-Modified-Since", lastModified.getValue());
        }
        boolean mustRevalidate = false;
        Header[] arr$ = cacheEntry.getHeaders("Cache-Control");
        for (Header h : arr$) {
            HeaderElement[] arr$2 = h.getElements();
            for (HeaderElement elt : arr$2) {
                if ("must-revalidate".equalsIgnoreCase(elt.getName()) || "proxy-revalidate".equalsIgnoreCase(elt.getName())) {
                    mustRevalidate = true;
                    break;
                }
            }
        }
        if (mustRevalidate) {
            wrapperRequest.addHeader("Cache-Control", "max-age=0");
        }
        return wrapperRequest;
    }

    public HttpRequest buildConditionalRequestFromVariants(HttpRequest request, Map<String, Variant> variants) {
        try {
            RequestWrapper wrapperRequest = new RequestWrapper(request);
            wrapperRequest.resetHeaders();
            StringBuilder etags = new StringBuilder();
            boolean first = true;
            for (String etag : variants.keySet()) {
                if (!first) {
                    etags.append(",");
                }
                first = false;
                etags.append(etag);
            }
            wrapperRequest.setHeader("If-None-Match", etags.toString());
            return wrapperRequest;
        } catch (ProtocolException pe) {
            log.warn("unable to build conditional request", pe);
            return request;
        }
    }

    public HttpRequest buildUnconditionalRequest(HttpRequest request, HttpCacheEntry entry) {
        try {
            RequestWrapper wrapped = new RequestWrapper(request);
            wrapped.resetHeaders();
            wrapped.addHeader("Cache-Control", "no-cache");
            wrapped.addHeader("Pragma", "no-cache");
            wrapped.removeHeaders("If-Range");
            wrapped.removeHeaders("If-Match");
            wrapped.removeHeaders("If-None-Match");
            wrapped.removeHeaders("If-Unmodified-Since");
            wrapped.removeHeaders("If-Modified-Since");
            return wrapped;
        } catch (ProtocolException e) {
            log.warn("unable to build proper unconditional request", e);
            return request;
        }
    }
}