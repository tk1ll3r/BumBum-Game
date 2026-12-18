package com.android.volley.toolbox;

import com.android.volley.Cache;
import com.android.volley.NetworkResponse;
import com.wsg.dnd.sdk.AbstractSdk;
import java.util.Map;
import khandroid.ext.apache.http.client.cache.HeaderConstants;
import org.apache.http.impl.cookie.DateParseException;
import org.apache.http.impl.cookie.DateUtils;

/* JADX INFO: loaded from: classes.dex */
public class HttpHeaderParser {
    public static Cache.Entry parseCacheHeaders(NetworkResponse networkResponse) {
        boolean z;
        boolean z2;
        long dateAsEpoch;
        long dateAsEpoch2;
        long j;
        long j2;
        long jCurrentTimeMillis = System.currentTimeMillis();
        Map map = networkResponse.headers;
        long dateAsEpoch3 = 0;
        long j3 = 0;
        long j4 = 0;
        String str = (String) map.get("Date");
        if (str != null) {
            dateAsEpoch3 = parseDateAsEpoch(str);
        }
        String str2 = (String) map.get("Cache-Control");
        if (str2 == null) {
            z = false;
            z2 = false;
        } else {
            String[] strArrSplit = str2.split(AbstractSdk.SPLIT_CHAR2);
            z = false;
            long j5 = 0;
            long j6 = 0;
            for (String str3 : strArrSplit) {
                String strTrim = str3.trim();
                if (strTrim.equals(HeaderConstants.CACHE_CONTROL_NO_CACHE) || strTrim.equals(HeaderConstants.CACHE_CONTROL_NO_STORE)) {
                    return null;
                }
                if (strTrim.startsWith("max-age=")) {
                    try {
                        j6 = Long.parseLong(strTrim.substring(8));
                    } catch (Exception e) {
                    }
                } else if (strTrim.startsWith("stale-while-revalidate=")) {
                    try {
                        j5 = Long.parseLong(strTrim.substring(23));
                    } catch (Exception e2) {
                    }
                } else if (strTrim.equals(HeaderConstants.CACHE_CONTROL_MUST_REVALIDATE) || strTrim.equals(HeaderConstants.CACHE_CONTROL_PROXY_REVALIDATE)) {
                    z = true;
                }
            }
            j3 = j6;
            j4 = j5;
            z2 = true;
        }
        String str4 = (String) map.get("Expires");
        if (str4 == null) {
            dateAsEpoch = 0;
        } else {
            dateAsEpoch = parseDateAsEpoch(str4);
        }
        String str5 = (String) map.get("Last-Modified");
        if (str5 == null) {
            dateAsEpoch2 = 0;
        } else {
            dateAsEpoch2 = parseDateAsEpoch(str5);
        }
        String str6 = (String) map.get("ETag");
        if (z2) {
            j2 = jCurrentTimeMillis + (1000 * j3);
            j = z ? j2 : (1000 * j4) + j2;
        } else if (dateAsEpoch3 <= 0 || dateAsEpoch < dateAsEpoch3) {
            j = 0;
            j2 = 0;
        } else {
            j = (dateAsEpoch - dateAsEpoch3) + jCurrentTimeMillis;
            j2 = j;
        }
        Cache.Entry entry = new Cache.Entry();
        entry.data = networkResponse.data;
        entry.etag = str6;
        entry.softTtl = j2;
        entry.ttl = j;
        entry.serverDate = dateAsEpoch3;
        entry.lastModified = dateAsEpoch2;
        entry.responseHeaders = map;
        return entry;
    }

    public static long parseDateAsEpoch(String str) {
        try {
            return DateUtils.parseDate(str).getTime();
        } catch (DateParseException e) {
            return 0L;
        }
    }

    public static String parseCharset(Map map, String str) {
        String str2 = (String) map.get("Content-Type");
        if (str2 != null) {
            String[] strArrSplit = str2.split(";");
            for (int i = 1; i < strArrSplit.length; i++) {
                String[] strArrSplit2 = strArrSplit[i].trim().split("=");
                if (strArrSplit2.length == 2 && strArrSplit2[0].equals("charset")) {
                    return strArrSplit2[1];
                }
            }
            return str;
        }
        return str;
    }

    public static String parseCharset(Map map) {
        return parseCharset(map, "ISO-8859-1");
    }
}