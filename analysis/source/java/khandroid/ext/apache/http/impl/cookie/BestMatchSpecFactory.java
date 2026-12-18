package khandroid.ext.apache.http.impl.cookie;

import java.util.Collection;
import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.cookie.CookieSpec;
import khandroid.ext.apache.http.cookie.CookieSpecFactory;
import khandroid.ext.apache.http.params.HttpParams;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class BestMatchSpecFactory implements CookieSpecFactory {
    @Override // khandroid.ext.apache.http.cookie.CookieSpecFactory
    public CookieSpec newInstance(HttpParams params) {
        if (params == null) {
            return new BestMatchSpec();
        }
        String[] patterns = null;
        Collection<?> param = (Collection) params.getParameter("http.protocol.cookie-datepatterns");
        if (param != null) {
            String[] patterns2 = new String[param.size()];
            patterns = (String[]) param.toArray(patterns2);
        }
        boolean singleHeader = params.getBooleanParameter("http.protocol.single-cookie-header", false);
        return new BestMatchSpec(patterns, singleHeader);
    }
}