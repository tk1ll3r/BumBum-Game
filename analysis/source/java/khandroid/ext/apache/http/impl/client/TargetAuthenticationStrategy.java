package khandroid.ext.apache.http.impl.client;

import java.util.Map;
import java.util.Queue;
import khandroid.ext.apache.http.HttpHost;
import khandroid.ext.apache.http.HttpResponse;
import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.auth.AuthScheme;
import khandroid.ext.apache.http.auth.MalformedChallengeException;
import khandroid.ext.apache.http.protocol.HttpContext;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class TargetAuthenticationStrategy extends AuthenticationStrategyImpl {
    @Override // khandroid.ext.apache.http.impl.client.AuthenticationStrategyImpl, khandroid.ext.apache.http.client.AuthenticationStrategy
    public /* bridge */ /* synthetic */ void authFailed(HttpHost x0, AuthScheme x1, HttpContext x2) {
        super.authFailed(x0, x1, x2);
    }

    @Override // khandroid.ext.apache.http.impl.client.AuthenticationStrategyImpl, khandroid.ext.apache.http.client.AuthenticationStrategy
    public /* bridge */ /* synthetic */ void authSucceeded(HttpHost x0, AuthScheme x1, HttpContext x2) {
        super.authSucceeded(x0, x1, x2);
    }

    @Override // khandroid.ext.apache.http.impl.client.AuthenticationStrategyImpl, khandroid.ext.apache.http.client.AuthenticationStrategy
    public /* bridge */ /* synthetic */ Map getChallenges(HttpHost x0, HttpResponse x1, HttpContext x2) throws MalformedChallengeException {
        return super.getChallenges(x0, x1, x2);
    }

    @Override // khandroid.ext.apache.http.impl.client.AuthenticationStrategyImpl, khandroid.ext.apache.http.client.AuthenticationStrategy
    public /* bridge */ /* synthetic */ boolean isAuthenticationRequested(HttpHost x0, HttpResponse x1, HttpContext x2) {
        return super.isAuthenticationRequested(x0, x1, x2);
    }

    @Override // khandroid.ext.apache.http.impl.client.AuthenticationStrategyImpl, khandroid.ext.apache.http.client.AuthenticationStrategy
    public /* bridge */ /* synthetic */ Queue select(Map x0, HttpHost x1, HttpResponse x2, HttpContext x3) throws MalformedChallengeException {
        return super.select(x0, x1, x2, x3);
    }

    public TargetAuthenticationStrategy() {
        super(401, "WWW-Authenticate", "http.auth.target-scheme-pref");
    }
}