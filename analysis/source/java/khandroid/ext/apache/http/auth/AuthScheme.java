package khandroid.ext.apache.http.auth;

import khandroid.ext.apache.http.Header;
import khandroid.ext.apache.http.HttpRequest;

/* JADX INFO: loaded from: classes.dex */
public interface AuthScheme {
    @Deprecated
    Header authenticate(Credentials credentials, HttpRequest httpRequest) throws AuthenticationException;

    String getParameter(String str);

    String getRealm();

    String getSchemeName();

    boolean isComplete();

    boolean isConnectionBased();

    void processChallenge(Header header) throws MalformedChallengeException;
}