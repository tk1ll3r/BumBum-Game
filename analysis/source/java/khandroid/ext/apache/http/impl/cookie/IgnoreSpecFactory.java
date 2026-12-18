package khandroid.ext.apache.http.impl.cookie;

import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.cookie.CookieSpec;
import khandroid.ext.apache.http.cookie.CookieSpecFactory;
import khandroid.ext.apache.http.params.HttpParams;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class IgnoreSpecFactory implements CookieSpecFactory {
    @Override // khandroid.ext.apache.http.cookie.CookieSpecFactory
    public CookieSpec newInstance(HttpParams params) {
        return new IgnoreSpec();
    }
}