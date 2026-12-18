package khandroid.ext.apache.http.impl.client;

import java.util.Locale;
import java.util.Map;
import java.util.Queue;
import khandroid.ext.apache.http.Header;
import khandroid.ext.apache.http.HttpHost;
import khandroid.ext.apache.http.HttpResponse;
import khandroid.ext.apache.http.androidextra.HttpClientAndroidLog;
import khandroid.ext.apache.http.auth.AuthOption;
import khandroid.ext.apache.http.auth.AuthProtocolState;
import khandroid.ext.apache.http.auth.AuthScheme;
import khandroid.ext.apache.http.auth.AuthState;
import khandroid.ext.apache.http.auth.MalformedChallengeException;
import khandroid.ext.apache.http.client.AuthenticationStrategy;
import khandroid.ext.apache.http.protocol.HttpContext;

/* JADX INFO: loaded from: classes.dex */
public class HttpAuthenticator {
    public HttpClientAndroidLog log;

    public HttpAuthenticator(HttpClientAndroidLog log) {
        this.log = log == null ? new HttpClientAndroidLog(getClass()) : log;
    }

    public HttpAuthenticator() {
        this(null);
    }

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    public boolean isAuthenticationRequested(HttpHost host, HttpResponse response, AuthenticationStrategy authStrategy, AuthState authState, HttpContext context) {
        if (authStrategy.isAuthenticationRequested(host, response, context)) {
            this.log.debug("Authentication required");
            return true;
        }
        switch (authState.getState()) {
            case CHALLENGED:
            case HANDSHAKE:
                this.log.debug("Authentication succeeded");
                authState.setState(AuthProtocolState.SUCCESS);
                authStrategy.authSucceeded(host, authState.getAuthScheme(), context);
                return false;
            case SUCCESS:
                return false;
            default:
                authState.setState(AuthProtocolState.UNCHALLENGED);
                return false;
        }
    }

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    /* JADX WARN: Code duplicated, block: B:13:0x0050 A[Catch: MalformedChallengeException -> 0x0086, TryCatch #0 {MalformedChallengeException -> 0x0086, blocks: (B:2:0x0000, B:4:0x0008, B:5:0x0024, B:7:0x002e, B:9:0x0037, B:10:0x0047, B:11:0x004a, B:13:0x0050, B:15:0x0056, B:17:0x005e, B:18:0x0076, B:20:0x0082, B:28:0x00b2, B:30:0x00ca, B:32:0x00dc, B:34:0x00ec, B:35:0x0105, B:36:0x010d), top: B:39:0x0000 }] */
    /* JADX WARN: Code duplicated, block: B:30:0x00ca A[Catch: MalformedChallengeException -> 0x0086, TryCatch #0 {MalformedChallengeException -> 0x0086, blocks: (B:2:0x0000, B:4:0x0008, B:5:0x0024, B:7:0x002e, B:9:0x0037, B:10:0x0047, B:11:0x004a, B:13:0x0050, B:15:0x0056, B:17:0x005e, B:18:0x0076, B:20:0x0082, B:28:0x00b2, B:30:0x00ca, B:32:0x00dc, B:34:0x00ec, B:35:0x0105, B:36:0x010d), top: B:39:0x0000 }] */
    /* JADX WARN: Code duplicated, block: B:32:0x00dc A[Catch: MalformedChallengeException -> 0x0086, TryCatch #0 {MalformedChallengeException -> 0x0086, blocks: (B:2:0x0000, B:4:0x0008, B:5:0x0024, B:7:0x002e, B:9:0x0037, B:10:0x0047, B:11:0x004a, B:13:0x0050, B:15:0x0056, B:17:0x005e, B:18:0x0076, B:20:0x0082, B:28:0x00b2, B:30:0x00ca, B:32:0x00dc, B:34:0x00ec, B:35:0x0105, B:36:0x010d), top: B:39:0x0000 }] */
    /* JADX WARN: Code duplicated, block: B:34:0x00ec A[Catch: MalformedChallengeException -> 0x0086, TryCatch #0 {MalformedChallengeException -> 0x0086, blocks: (B:2:0x0000, B:4:0x0008, B:5:0x0024, B:7:0x002e, B:9:0x0037, B:10:0x0047, B:11:0x004a, B:13:0x0050, B:15:0x0056, B:17:0x005e, B:18:0x0076, B:20:0x0082, B:28:0x00b2, B:30:0x00ca, B:32:0x00dc, B:34:0x00ec, B:35:0x0105, B:36:0x010d), top: B:39:0x0000 }] */
    /* JADX WARN: Code duplicated, block: B:35:0x0105 A[Catch: MalformedChallengeException -> 0x0086, TryCatch #0 {MalformedChallengeException -> 0x0086, blocks: (B:2:0x0000, B:4:0x0008, B:5:0x0024, B:7:0x002e, B:9:0x0037, B:10:0x0047, B:11:0x004a, B:13:0x0050, B:15:0x0056, B:17:0x005e, B:18:0x0076, B:20:0x0082, B:28:0x00b2, B:30:0x00ca, B:32:0x00dc, B:34:0x00ec, B:35:0x0105, B:36:0x010d), top: B:39:0x0000 }] */
    /* JADX WARN: Code duplicated, block: B:36:0x010d A[Catch: MalformedChallengeException -> 0x0086, TRY_LEAVE, TryCatch #0 {MalformedChallengeException -> 0x0086, blocks: (B:2:0x0000, B:4:0x0008, B:5:0x0024, B:7:0x002e, B:9:0x0037, B:10:0x0047, B:11:0x004a, B:13:0x0050, B:15:0x0056, B:17:0x005e, B:18:0x0076, B:20:0x0082, B:28:0x00b2, B:30:0x00ca, B:32:0x00dc, B:34:0x00ec, B:35:0x0105, B:36:0x010d), top: B:39:0x0000 }] */
    public boolean authenticate(HttpHost host, HttpResponse response, AuthenticationStrategy authStrategy, AuthState authState, HttpContext context) {
        Header challenge;
        Queue<AuthOption> authOptions;
        try {
            if (this.log.isDebugEnabled()) {
                this.log.debug(host.toHostString() + " requested authentication");
            }
            Map<String, Header> challenges = authStrategy.getChallenges(host, response, context);
            if (challenges.isEmpty()) {
                this.log.debug("Response contains no authentication challenges");
                return false;
            }
            AuthScheme authScheme = authState.getAuthScheme();
            switch (authState.getState()) {
                case CHALLENGED:
                case HANDSHAKE:
                    if (authScheme == null) {
                        this.log.debug("Auth scheme is null");
                        authStrategy.authFailed(host, null, context);
                        authState.reset();
                        authState.setState(AuthProtocolState.FAILURE);
                        return false;
                    }
                    if (authScheme != null) {
                        String id = authScheme.getSchemeName();
                        challenge = challenges.get(id.toLowerCase(Locale.US));
                        if (challenge != null) {
                            this.log.debug("Authorization challenge processed");
                            authScheme.processChallenge(challenge);
                            if (authScheme.isComplete()) {
                                this.log.debug("Authentication failed");
                                authStrategy.authFailed(host, authState.getAuthScheme(), context);
                                authState.reset();
                                authState.setState(AuthProtocolState.FAILURE);
                                return false;
                            }
                            authState.setState(AuthProtocolState.HANDSHAKE);
                            return true;
                        }
                        authState.reset();
                    }
                    authOptions = authStrategy.select(challenges, host, response, context);
                    if (authOptions == null && !authOptions.isEmpty()) {
                        if (this.log.isDebugEnabled()) {
                            this.log.debug("Selected authentication options: " + authOptions);
                        }
                        authState.setState(AuthProtocolState.CHALLENGED);
                        authState.update(authOptions);
                        return true;
                    }
                    return false;
                case SUCCESS:
                    authState.reset();
                    authOptions = authStrategy.select(challenges, host, response, context);
                    if (authOptions == null) {
                        break;
                    }
                    return false;
                case FAILURE:
                    return false;
                case UNCHALLENGED:
                    if (authScheme != null) {
                        String id2 = authScheme.getSchemeName();
                        challenge = challenges.get(id2.toLowerCase(Locale.US));
                        if (challenge != null) {
                            this.log.debug("Authorization challenge processed");
                            authScheme.processChallenge(challenge);
                            if (authScheme.isComplete()) {
                                this.log.debug("Authentication failed");
                                authStrategy.authFailed(host, authState.getAuthScheme(), context);
                                authState.reset();
                                authState.setState(AuthProtocolState.FAILURE);
                                return false;
                            }
                            authState.setState(AuthProtocolState.HANDSHAKE);
                            return true;
                        }
                        authState.reset();
                    }
                    authOptions = authStrategy.select(challenges, host, response, context);
                    if (authOptions == null) {
                        break;
                    }
                    return false;
                default:
                    authOptions = authStrategy.select(challenges, host, response, context);
                    if (authOptions == null) {
                        break;
                    }
                    return false;
            }
        } catch (MalformedChallengeException ex) {
            if (this.log.isWarnEnabled()) {
                this.log.warn("Malformed challenge: " + ex.getMessage());
            }
            authState.reset();
            return false;
        }
    }
}