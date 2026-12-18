package khandroid.ext.apache.http.conn.params;

import java.net.InetAddress;
import khandroid.ext.apache.http.HttpHost;
import khandroid.ext.apache.http.annotation.NotThreadSafe;
import khandroid.ext.apache.http.conn.routing.HttpRoute;
import khandroid.ext.apache.http.params.HttpAbstractParamBean;
import khandroid.ext.apache.http.params.HttpParams;

/* JADX INFO: loaded from: classes.dex */
@NotThreadSafe
public class ConnRouteParamBean extends HttpAbstractParamBean {
    public ConnRouteParamBean(HttpParams params) {
        super(params);
    }

    public void setDefaultProxy(HttpHost defaultProxy) {
        this.params.setParameter("http.route.default-proxy", defaultProxy);
    }

    public void setLocalAddress(InetAddress address) {
        this.params.setParameter("http.route.local-address", address);
    }

    public void setForcedRoute(HttpRoute route) {
        this.params.setParameter("http.route.forced-route", route);
    }
}