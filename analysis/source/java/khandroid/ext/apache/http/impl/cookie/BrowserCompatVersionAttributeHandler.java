package khandroid.ext.apache.http.impl.cookie;

import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.cookie.MalformedCookieException;
import khandroid.ext.apache.http.cookie.SetCookie;

/* JADX INFO: loaded from: classes.dex */
@Immutable
class BrowserCompatVersionAttributeHandler extends AbstractCookieAttributeHandler {
    @Override // khandroid.ext.apache.http.cookie.CookieAttributeHandler
    public void parse(SetCookie cookie, String value) throws MalformedCookieException {
        if (cookie == null) {
            throw new IllegalArgumentException("Cookie may not be null");
        }
        if (value == null) {
            throw new MalformedCookieException("Missing value for version attribute");
        }
        int version = 0;
        try {
            version = Integer.parseInt(value);
        } catch (NumberFormatException e) {
        }
        cookie.setVersion(version);
    }
}