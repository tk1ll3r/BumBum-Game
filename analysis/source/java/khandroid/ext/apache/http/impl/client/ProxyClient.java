package khandroid.ext.apache.http.impl.client;

import java.io.IOException;
import java.net.Socket;
import javax.net.ssl.SSLSession;
import khandroid.ext.apache.http.ConnectionReuseStrategy;
import khandroid.ext.apache.http.HttpEntity;
import khandroid.ext.apache.http.HttpException;
import khandroid.ext.apache.http.HttpHost;
import khandroid.ext.apache.http.HttpRequest;
import khandroid.ext.apache.http.HttpRequestInterceptor;
import khandroid.ext.apache.http.HttpResponse;
import khandroid.ext.apache.http.ProtocolVersion;
import khandroid.ext.apache.http.auth.AuthSchemeRegistry;
import khandroid.ext.apache.http.auth.AuthScope;
import khandroid.ext.apache.http.auth.AuthState;
import khandroid.ext.apache.http.auth.Credentials;
import khandroid.ext.apache.http.client.params.HttpClientParams;
import khandroid.ext.apache.http.client.protocol.RequestClientConnControl;
import khandroid.ext.apache.http.client.protocol.RequestProxyAuthentication;
import khandroid.ext.apache.http.conn.HttpRoutedConnection;
import khandroid.ext.apache.http.conn.routing.HttpRoute;
import khandroid.ext.apache.http.entity.BufferedHttpEntity;
import khandroid.ext.apache.http.impl.DefaultConnectionReuseStrategy;
import khandroid.ext.apache.http.impl.DefaultHttpClientConnection;
import khandroid.ext.apache.http.impl.auth.BasicSchemeFactory;
import khandroid.ext.apache.http.impl.auth.DigestSchemeFactory;
import khandroid.ext.apache.http.impl.auth.NTLMSchemeFactory;
import khandroid.ext.apache.http.message.BasicHttpRequest;
import khandroid.ext.apache.http.params.BasicHttpParams;
import khandroid.ext.apache.http.params.HttpParams;
import khandroid.ext.apache.http.params.HttpProtocolParams;
import khandroid.ext.apache.http.protocol.BasicHttpContext;
import khandroid.ext.apache.http.protocol.HttpContext;
import khandroid.ext.apache.http.protocol.HttpProcessor;
import khandroid.ext.apache.http.protocol.HttpRequestExecutor;
import khandroid.ext.apache.http.protocol.ImmutableHttpProcessor;
import khandroid.ext.apache.http.protocol.RequestContent;
import khandroid.ext.apache.http.protocol.RequestTargetHost;
import khandroid.ext.apache.http.protocol.RequestUserAgent;
import khandroid.ext.apache.http.util.EntityUtils;

/* JADX INFO: loaded from: classes.dex */
public class ProxyClient {
    private final AuthSchemeRegistry authSchemeRegistry;
    private final HttpAuthenticator authenticator;
    private final HttpProcessor httpProcessor;
    private final HttpParams params;
    private final AuthState proxyAuthState;
    private final ProxyAuthenticationStrategy proxyAuthStrategy;
    private final HttpRequestExecutor requestExec;
    private final ConnectionReuseStrategy reuseStrategy;

    public ProxyClient(HttpParams params) {
        if (params == null) {
            throw new IllegalArgumentException("HTTP parameters may not be null");
        }
        this.httpProcessor = new ImmutableHttpProcessor(new HttpRequestInterceptor[]{new RequestContent(), new RequestTargetHost(), new RequestClientConnControl(), new RequestUserAgent(), new RequestProxyAuthentication()});
        this.requestExec = new HttpRequestExecutor();
        this.proxyAuthStrategy = new ProxyAuthenticationStrategy();
        this.authenticator = new HttpAuthenticator();
        this.proxyAuthState = new AuthState();
        this.authSchemeRegistry = new AuthSchemeRegistry();
        this.authSchemeRegistry.register("Basic", new BasicSchemeFactory());
        this.authSchemeRegistry.register("Digest", new DigestSchemeFactory());
        this.authSchemeRegistry.register("NTLM", new NTLMSchemeFactory());
        this.reuseStrategy = new DefaultConnectionReuseStrategy();
        this.params = params;
    }

    public ProxyClient() {
        this(new BasicHttpParams());
    }

    public HttpParams getParams() {
        return this.params;
    }

    public AuthSchemeRegistry getAuthSchemeRegistry() {
        return this.authSchemeRegistry;
    }

    public Socket tunnel(HttpHost proxy, HttpHost target, Credentials credentials) throws HttpException, IOException {
        ProxyConnection conn = new ProxyConnection(new HttpRoute(proxy));
        HttpContext context = new BasicHttpContext();
        while (true) {
            if (!conn.isOpen()) {
                Socket socket = new Socket(proxy.getHostName(), proxy.getPort());
                conn.bind(socket, this.params);
            }
            String host = target.getHostName();
            int port = target.getPort();
            if (port < 0) {
                port = 80;
            }
            StringBuilder buffer = new StringBuilder(host.length() + 6);
            buffer.append(host);
            buffer.append(':');
            buffer.append(Integer.toString(port));
            String authority = buffer.toString();
            ProtocolVersion ver = HttpProtocolParams.getVersion(this.params);
            HttpRequest connect = new BasicHttpRequest("CONNECT", authority, ver);
            connect.setParams(this.params);
            BasicCredentialsProvider credsProvider = new BasicCredentialsProvider();
            credsProvider.setCredentials(new AuthScope(proxy), credentials);
            context.setAttribute("http.target_host", target);
            context.setAttribute("http.proxy_host", proxy);
            context.setAttribute("http.connection", conn);
            context.setAttribute("http.request", connect);
            context.setAttribute("http.auth.proxy-scope", this.proxyAuthState);
            context.setAttribute("http.auth.credentials-provider", credsProvider);
            context.setAttribute("http.authscheme-registry", this.authSchemeRegistry);
            this.requestExec.preProcess(connect, this.httpProcessor, context);
            HttpResponse response = this.requestExec.execute(connect, conn, context);
            response.setParams(this.params);
            this.requestExec.postProcess(response, this.httpProcessor, context);
            int status = response.getStatusLine().getStatusCode();
            if (status < 200) {
                throw new HttpException("Unexpected response to CONNECT request: " + response.getStatusLine());
            }
            if (HttpClientParams.isAuthenticating(this.params)) {
                if (this.authenticator.isAuthenticationRequested(proxy, response, this.proxyAuthStrategy, this.proxyAuthState, context) && this.authenticator.authenticate(proxy, response, this.proxyAuthStrategy, this.proxyAuthState, context)) {
                    if (this.reuseStrategy.keepAlive(response, context)) {
                        EntityUtils.consume(response.getEntity());
                    } else {
                        conn.close();
                    }
                } else {
                    int status2 = response.getStatusLine().getStatusCode();
                    if (status2 > 299) {
                        HttpEntity entity = response.getEntity();
                        if (entity != null) {
                            response.setEntity(new BufferedHttpEntity(entity));
                        }
                        conn.close();
                        throw new TunnelRefusedException("CONNECT refused by proxy: " + response.getStatusLine(), response);
                    }
                    return conn.getSocket();
                }
            }
        }
    }

    static class ProxyConnection extends DefaultHttpClientConnection implements HttpRoutedConnection {
        private final HttpRoute route;

        ProxyConnection(HttpRoute route) {
            this.route = route;
        }

        @Override // khandroid.ext.apache.http.conn.HttpRoutedConnection
        public HttpRoute getRoute() {
            return this.route;
        }

        @Override // khandroid.ext.apache.http.conn.HttpRoutedConnection
        public boolean isSecure() {
            return false;
        }

        @Override // khandroid.ext.apache.http.conn.HttpRoutedConnection
        public SSLSession getSSLSession() {
            return null;
        }

        @Override // khandroid.ext.apache.http.impl.SocketHttpClientConnection
        public Socket getSocket() {
            return super.getSocket();
        }
    }
}