package khandroid.ext.apache.http.impl.auth;

import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.auth.AuthScheme;
import khandroid.ext.apache.http.auth.AuthSchemeFactory;
import khandroid.ext.apache.http.params.HttpParams;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class DigestSchemeFactory implements AuthSchemeFactory {
    @Override // khandroid.ext.apache.http.auth.AuthSchemeFactory
    public AuthScheme newInstance(HttpParams params) {
        return new DigestScheme();
    }
}