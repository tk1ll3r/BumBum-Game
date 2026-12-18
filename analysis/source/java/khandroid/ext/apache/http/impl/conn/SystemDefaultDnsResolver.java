package khandroid.ext.apache.http.impl.conn;

import java.net.InetAddress;
import java.net.UnknownHostException;
import khandroid.ext.apache.http.conn.DnsResolver;

/* JADX INFO: loaded from: classes.dex */
public class SystemDefaultDnsResolver implements DnsResolver {
    @Override // khandroid.ext.apache.http.conn.DnsResolver
    public InetAddress[] resolve(String host) throws UnknownHostException {
        return InetAddress.getAllByName(host);
    }
}