package khandroid.ext.apache.http.impl.client.cache;

import java.util.Arrays;
import java.util.Date;
import java.util.HashSet;
import java.util.Set;
import khandroid.ext.apache.http.Header;
import khandroid.ext.apache.http.HeaderElement;
import khandroid.ext.apache.http.HttpMessage;
import khandroid.ext.apache.http.HttpRequest;
import khandroid.ext.apache.http.HttpResponse;
import khandroid.ext.apache.http.HttpVersion;
import khandroid.ext.apache.http.androidextra.HttpClientAndroidLog;
import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.impl.cookie.DateParseException;
import khandroid.ext.apache.http.impl.cookie.DateUtils;

/* JADX INFO: loaded from: classes.dex */
@Immutable
class ResponseCachingPolicy {
    private static final Set<Integer> cacheableStatuses = new HashSet(Arrays.asList(200, 203, 300, 301, 410));
    private static final Set<Integer> uncacheableStatuses = new HashSet(Arrays.asList(206, 303));
    public HttpClientAndroidLog log = new HttpClientAndroidLog(getClass());
    private final long maxObjectSizeBytes;
    private final boolean sharedCache;

    public ResponseCachingPolicy(long maxObjectSizeBytes, boolean sharedCache) {
        this.maxObjectSizeBytes = maxObjectSizeBytes;
        this.sharedCache = sharedCache;
    }

    public boolean isResponseCacheable(String httpMethod, HttpResponse response) {
        boolean cacheable = false;
        if (!"GET".equals(httpMethod)) {
            this.log.debug("Response was not cacheable.");
            return false;
        }
        int status = response.getStatusLine().getStatusCode();
        if (cacheableStatuses.contains(Integer.valueOf(status))) {
            cacheable = true;
        } else if (uncacheableStatuses.contains(Integer.valueOf(status)) || unknownStatusCode(status)) {
            return false;
        }
        Header contentLength = response.getFirstHeader("Content-Length");
        if (contentLength != null) {
            int contentLengthValue = Integer.parseInt(contentLength.getValue());
            if (contentLengthValue > this.maxObjectSizeBytes) {
                return false;
            }
        }
        Header[] ageHeaders = response.getHeaders("Age");
        if (ageHeaders.length > 1) {
            return false;
        }
        Header[] expiresHeaders = response.getHeaders("Expires");
        if (expiresHeaders.length > 1) {
            return false;
        }
        Header[] dateHeaders = response.getHeaders("Date");
        if (dateHeaders.length != 1) {
            return false;
        }
        try {
            DateUtils.parseDate(dateHeaders[0].getValue());
            Header[] arr$ = response.getHeaders("Vary");
            for (Header varyHdr : arr$) {
                HeaderElement[] arr$2 = varyHdr.getElements();
                for (HeaderElement elem : arr$2) {
                    if ("*".equals(elem.getName())) {
                        return false;
                    }
                }
            }
            if (isExplicitlyNonCacheable(response)) {
                return false;
            }
            return cacheable || isExplicitlyCacheable(response);
        } catch (DateParseException e) {
            return false;
        }
    }

    private boolean unknownStatusCode(int status) {
        if (status >= 100 && status <= 101) {
            return false;
        }
        if (status >= 200 && status <= 206) {
            return false;
        }
        if (status >= 300 && status <= 307) {
            return false;
        }
        if (status < 400 || status > 417) {
            return status < 500 || status > 505;
        }
        return false;
    }

    protected boolean isExplicitlyNonCacheable(HttpResponse response) {
        Header[] cacheControlHeaders = response.getHeaders("Cache-Control");
        for (Header header : cacheControlHeaders) {
            HeaderElement[] arr$ = header.getElements();
            for (HeaderElement elem : arr$) {
                if ("no-store".equals(elem.getName()) || "no-cache".equals(elem.getName()) || (this.sharedCache && "private".equals(elem.getName()))) {
                    return true;
                }
            }
        }
        return false;
    }

    protected boolean hasCacheControlParameterFrom(HttpMessage msg, String[] params) {
        Header[] cacheControlHeaders = msg.getHeaders("Cache-Control");
        for (Header header : cacheControlHeaders) {
            HeaderElement[] arr$ = header.getElements();
            for (HeaderElement elem : arr$) {
                for (String param : params) {
                    if (param.equalsIgnoreCase(elem.getName())) {
                        return true;
                    }
                }
            }
        }
        return false;
    }

    protected boolean isExplicitlyCacheable(HttpResponse response) {
        if (response.getFirstHeader("Expires") != null) {
            return true;
        }
        String[] cacheableParams = {"max-age", "s-maxage", "must-revalidate", "proxy-revalidate", "public"};
        return hasCacheControlParameterFrom(response, cacheableParams);
    }

    public boolean isResponseCacheable(HttpRequest request, HttpResponse response) {
        Header[] authNHeaders;
        if (requestProtocolGreaterThanAccepted(request)) {
            this.log.debug("Response was not cacheable.");
            return false;
        }
        String[] uncacheableRequestDirectives = {"no-store"};
        if (hasCacheControlParameterFrom(request, uncacheableRequestDirectives)) {
            return false;
        }
        if (request.getRequestLine().getUri().contains("?") && (!isExplicitlyCacheable(response) || from1_0Origin(response))) {
            this.log.debug("Response was not cacheable.");
            return false;
        }
        if (expiresHeaderLessOrEqualToDateHeaderAndNoCacheControl(response)) {
            return false;
        }
        if (this.sharedCache && (authNHeaders = request.getHeaders("Authorization")) != null && authNHeaders.length > 0) {
            String[] authCacheableParams = {"s-maxage", "must-revalidate", "public"};
            return hasCacheControlParameterFrom(response, authCacheableParams);
        }
        String method = request.getRequestLine().getMethod();
        return isResponseCacheable(method, response);
    }

    private boolean expiresHeaderLessOrEqualToDateHeaderAndNoCacheControl(HttpResponse response) {
        if (response.getFirstHeader("Cache-Control") != null) {
            return false;
        }
        Header expiresHdr = response.getFirstHeader("Expires");
        Header dateHdr = response.getFirstHeader("Date");
        if (expiresHdr == null || dateHdr == null) {
            return false;
        }
        try {
            Date expires = DateUtils.parseDate(expiresHdr.getValue());
            Date date = DateUtils.parseDate(dateHdr.getValue());
            return expires.equals(date) || expires.before(date);
        } catch (DateParseException e) {
            return false;
        }
    }

    private boolean from1_0Origin(HttpResponse response) {
        Header via = response.getFirstHeader("Via");
        if (via != null) {
            HeaderElement[] arr$ = via.getElements();
            int len$ = arr$.length;
            if (0 < len$) {
                HeaderElement elt = arr$[0];
                String proto = elt.toString().split("\\s")[0];
                if (proto.contains("/")) {
                    return proto.equals("HTTP/1.0");
                }
                return proto.equals("1.0");
            }
        }
        return HttpVersion.HTTP_1_0.equals(response.getProtocolVersion());
    }

    private boolean requestProtocolGreaterThanAccepted(HttpRequest req) {
        return req.getProtocolVersion().compareToVersion(HttpVersion.HTTP_1_1) > 0;
    }
}