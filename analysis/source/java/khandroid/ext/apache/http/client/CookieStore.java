package khandroid.ext.apache.http.client;

import java.util.Date;
import java.util.List;
import khandroid.ext.apache.http.cookie.Cookie;

/* JADX INFO: loaded from: classes.dex */
public interface CookieStore {
    void addCookie(Cookie cookie);

    void clear();

    boolean clearExpired(Date date);

    List<Cookie> getCookies();
}