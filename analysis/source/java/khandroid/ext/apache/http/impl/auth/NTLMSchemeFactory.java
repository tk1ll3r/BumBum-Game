package khandroid.ext.apache.http.impl.auth;

import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.auth.AuthScheme;
import khandroid.ext.apache.http.auth.AuthSchemeFactory;
import khandroid.ext.apache.http.params.HttpParams;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class NTLMSchemeFactory implements AuthSchemeFactory {
    @Override // khandroid.ext.apache.http.auth.AuthSchemeFactory
    public AuthScheme newInstance(HttpParams params) {
        return new NTLMScheme(new NTLMEngineImpl());
    }
}