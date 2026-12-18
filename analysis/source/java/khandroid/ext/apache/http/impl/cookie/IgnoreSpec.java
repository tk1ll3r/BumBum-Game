package khandroid.ext.apache.http.impl.cookie;

import java.util.Collections;
import java.util.List;
import khandroid.ext.apache.http.Header;
import khandroid.ext.apache.http.annotation.NotThreadSafe;
import khandroid.ext.apache.http.cookie.Cookie;
import khandroid.ext.apache.http.cookie.CookieOrigin;
import khandroid.ext.apache.http.cookie.MalformedCookieException;

/* JADX INFO: loaded from: classes.dex */
@NotThreadSafe
public class IgnoreSpec extends CookieSpecBase {
    @Override // khandroid.ext.apache.http.cookie.CookieSpec
    public int getVersion() {
        return 0;
    }

    @Override // khandroid.ext.apache.http.cookie.CookieSpec
    public List<Cookie> parse(Header header, CookieOrigin origin) throws MalformedCookieException {
        return Collections.emptyList();
    }

    @Override // khandroid.ext.apache.http.cookie.CookieSpec
    public List<Header> formatCookies(List<Cookie> cookies) {
        return Collections.emptyList();
    }

    @Override // khandroid.ext.apache.http.cookie.CookieSpec
    public Header getVersionHeader() {
        return null;
    }
}