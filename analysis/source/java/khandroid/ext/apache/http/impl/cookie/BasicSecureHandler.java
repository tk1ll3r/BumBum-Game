package khandroid.ext.apache.http.impl.cookie;

import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.cookie.Cookie;
import khandroid.ext.apache.http.cookie.CookieOrigin;
import khandroid.ext.apache.http.cookie.MalformedCookieException;
import khandroid.ext.apache.http.cookie.SetCookie;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class BasicSecureHandler extends AbstractCookieAttributeHandler {
    @Override // khandroid.ext.apache.http.cookie.CookieAttributeHandler
    public void parse(SetCookie cookie, String value) throws MalformedCookieException {
        if (cookie == null) {
            throw new IllegalArgumentException("Cookie may not be null");
        }
        cookie.setSecure(true);
    }

    @Override // khandroid.ext.apache.http.impl.cookie.AbstractCookieAttributeHandler, khandroid.ext.apache.http.cookie.CookieAttributeHandler
    public boolean match(Cookie cookie, CookieOrigin origin) {
        if (cookie == null) {
            throw new IllegalArgumentException("Cookie may not be null");
        }
        if (origin == null) {
            throw new IllegalArgumentException("Cookie origin may not be null");
        }
        return !cookie.isSecure() || origin.isSecure();
    }
}