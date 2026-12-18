package khandroid.ext.apache.http.auth;

import khandroid.ext.apache.http.params.HttpParams;

/* JADX INFO: loaded from: classes.dex */
public interface AuthSchemeFactory {
    AuthScheme newInstance(HttpParams httpParams);
}