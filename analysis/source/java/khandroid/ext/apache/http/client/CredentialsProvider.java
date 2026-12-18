package khandroid.ext.apache.http.client;

import khandroid.ext.apache.http.auth.AuthScope;
import khandroid.ext.apache.http.auth.Credentials;

/* JADX INFO: loaded from: classes.dex */
public interface CredentialsProvider {
    void clear();

    Credentials getCredentials(AuthScope authScope);

    void setCredentials(AuthScope authScope, Credentials credentials);
}