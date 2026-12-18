package khandroid.ext.apache.http.impl.client;

import khandroid.ext.apache.http.HttpResponse;
import khandroid.ext.apache.http.annotation.Immutable;
import khandroid.ext.apache.http.client.ServiceUnavailableRetryStrategy;
import khandroid.ext.apache.http.impl.client.cache.CacheConfig;
import khandroid.ext.apache.http.protocol.HttpContext;

/* JADX INFO: loaded from: classes.dex */
@Immutable
public class DefaultServiceUnavailableRetryStrategy implements ServiceUnavailableRetryStrategy {
    private final int maxRetries;
    private final long retryInterval;

    public DefaultServiceUnavailableRetryStrategy(int maxRetries, int retryInterval) {
        if (maxRetries < 1) {
            throw new IllegalArgumentException("MaxRetries must be greater than 1");
        }
        if (retryInterval < 1) {
            throw new IllegalArgumentException("Retry interval must be greater than 1");
        }
        this.maxRetries = maxRetries;
        this.retryInterval = retryInterval;
    }

    public DefaultServiceUnavailableRetryStrategy() {
        this(1, CacheConfig.DEFAULT_MAX_CACHE_ENTRIES);
    }

    @Override // khandroid.ext.apache.http.client.ServiceUnavailableRetryStrategy
    public boolean retryRequest(HttpResponse response, int executionCount, HttpContext context) {
        return executionCount <= this.maxRetries && response.getStatusLine().getStatusCode() == 503;
    }

    @Override // khandroid.ext.apache.http.client.ServiceUnavailableRetryStrategy
    public long getRetryInterval() {
        return this.retryInterval;
    }
}