package khandroid.ext.apache.http.impl.client;

import khandroid.ext.apache.http.HeaderElement;
import khandroid.ext.apache.http.HeaderElementIterator;
import khandroid.ext.apache.http.HttpResponse;
import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.conn.ConnectionKeepAliveStrategy;
import khandroid.ext.apache.http.message.BasicHeaderElementIterator;
import khandroid.ext.apache.http.protocol.HttpContext;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class DefaultConnectionKeepAliveStrategy implements ConnectionKeepAliveStrategy {
    @Override // khandroid.ext.apache.http.conn.ConnectionKeepAliveStrategy
    public long getKeepAliveDuration(HttpResponse response, HttpContext context) {
        if (response == null) {
            throw new IllegalArgumentException("HTTP response may not be null");
        }
        HeaderElementIterator it = new BasicHeaderElementIterator(response.headerIterator("Keep-Alive"));
        while (it.hasNext()) {
            HeaderElement he = it.nextElement();
            String param = he.getName();
            String value = he.getValue();
            if (value != null && param.equalsIgnoreCase("timeout")) {
                try {
                    return Long.parseLong(value) * 1000;
                } catch (NumberFormatException e) {
                }
            }
        }
        return -1L;
    }
}