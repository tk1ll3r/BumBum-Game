package khandroid.ext.apache.http.pool;

import java.util.concurrent.Future;
import khandroid.ext.apache.http.concurrent.FutureCallback;

/* JADX INFO: loaded from: classes.dex */
public interface ConnPool<T, E> {
    Future<E> lease(T t, Object obj, FutureCallback<E> futureCallback);

    void release(E e, boolean z);
}