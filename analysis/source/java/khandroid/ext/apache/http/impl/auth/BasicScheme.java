package khandroid.ext.apache.http.impl.auth;

import khandroid.ext.apache.http.Header;
import khandroid.ext.apache.http.HttpRequest;
import khandroid.ext.apache.http.androidextra.Base64;
import khandroid.ext.apache.http.annotation.NotThreadSafe;
import khandroid.ext.apache.http.auth.AuthenticationException;
import khandroid.ext.apache.http.auth.ChallengeState;
import khandroid.ext.apache.http.auth.Credentials;
import khandroid.ext.apache.http.auth.MalformedChallengeException;
import khandroid.ext.apache.http.auth.params.AuthParams;
import khandroid.ext.apache.http.message.BufferedHeader;
import khandroid.ext.apache.http.protocol.BasicHttpContext;
import khandroid.ext.apache.http.protocol.HttpContext;
import khandroid.ext.apache.http.util.CharArrayBuffer;
import khandroid.ext.apache.http.util.EncodingUtils;

/* JADX INFO: loaded from: classes.dex */
@NotThreadSafe
public class BasicScheme extends RFC2617Scheme {
    private boolean complete;

    public BasicScheme(ChallengeState challengeState) {
        super(challengeState);
        this.complete = false;
    }

    public BasicScheme() {
        this(null);
    }

    @Override // khandroid.ext.apache.http.auth.AuthScheme
    public String getSchemeName() {
        return "basic";
    }

    @Override // khandroid.ext.apache.http.impl.auth.AuthSchemeBase, khandroid.ext.apache.http.auth.AuthScheme
    public void processChallenge(Header header) throws MalformedChallengeException {
        super.processChallenge(header);
        this.complete = true;
    }

    @Override // khandroid.ext.apache.http.auth.AuthScheme
    public boolean isComplete() {
        return this.complete;
    }

    @Override // khandroid.ext.apache.http.auth.AuthScheme
    public boolean isConnectionBased() {
        return false;
    }

    @Override // khandroid.ext.apache.http.auth.AuthScheme
    @Deprecated
    public Header authenticate(Credentials credentials, HttpRequest request) throws AuthenticationException {
        return authenticate(credentials, request, new BasicHttpContext());
    }

    @Override // khandroid.ext.apache.http.impl.auth.AuthSchemeBase, khandroid.ext.apache.http.auth.ContextAwareAuthScheme
    public Header authenticate(Credentials credentials, HttpRequest request, HttpContext context) throws AuthenticationException {
        if (credentials == null) {
            throw new IllegalArgumentException("Credentials may not be null");
        }
        if (request == null) {
            throw new IllegalArgumentException("HTTP request may not be null");
        }
        String charset = AuthParams.getCredentialCharset(request.getParams());
        return authenticate(credentials, charset, isProxy());
    }

    public static Header authenticate(Credentials credentials, String charset, boolean proxy) {
        if (credentials == null) {
            throw new IllegalArgumentException("Credentials may not be null");
        }
        if (charset == null) {
            throw new IllegalArgumentException("charset may not be null");
        }
        StringBuilder tmp = new StringBuilder();
        tmp.append(credentials.getUserPrincipal().getName());
        tmp.append(":");
        tmp.append(credentials.getPassword() == null ? "null" : credentials.getPassword());
        byte[] base64password = Base64.encode(EncodingUtils.getBytes(tmp.toString(), charset), 2);
        CharArrayBuffer buffer = new CharArrayBuffer(32);
        if (proxy) {
            buffer.append("Proxy-Authorization");
        } else {
            buffer.append("Authorization");
        }
        buffer.append(": Basic ");
        buffer.append(base64password, 0, base64password.length);
        return new BufferedHeader(buffer);
    }
}