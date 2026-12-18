package com.google.android.gms.internal;

import java.util.LinkedHashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public class zzhp<K, V> {
    private int size;
    private final LinkedHashMap<K, V> zzUj;
    private int zzUk;
    private int zzUl;
    private int zzUm;
    private int zzUn;
    private int zzUo;
    private int zzUp;

    public zzhp(int i) {
        if (i <= 0) {
            throw new IllegalArgumentException("maxSize <= 0");
        }
        this.zzUk = i;
        this.zzUj = new LinkedHashMap<>(0, 0.75f, true);
    }

    private int zzc(K k, V v) {
        int iSizeOf = sizeOf(k, v);
        if (iSizeOf < 0) {
            throw new IllegalStateException("Negative size: " + k + "=" + v);
        }
        return iSizeOf;
    }

    protected V create(K key) {
        return null;
    }

    protected void entryRemoved(boolean evicted, K key, V oldValue, V newValue) {
    }

    public final void evictAll() {
        trimToSize(-1);
    }

    public final V get(K k) {
        V vPut;
        if (k == null) {
            throw new NullPointerException("key == null");
        }
        synchronized (this) {
            V v = this.zzUj.get(k);
            if (v != null) {
                this.zzUo++;
                return v;
            }
            this.zzUp++;
            V vCreate = create(k);
            if (vCreate == null) {
                return null;
            }
            synchronized (this) {
                this.zzUm++;
                vPut = this.zzUj.put(k, vCreate);
                if (vPut != null) {
                    this.zzUj.put(k, vPut);
                } else {
                    this.size += zzc(k, vCreate);
                }
            }
            if (vPut != null) {
                entryRemoved(false, k, vCreate, vPut);
                return vPut;
            }
            trimToSize(this.zzUk);
            return vCreate;
        }
    }

    public final V put(K key, V value) {
        V vPut;
        if (key == null || value == null) {
            throw new NullPointerException("key == null || value == null");
        }
        synchronized (this) {
            this.zzUl++;
            this.size += zzc(key, value);
            vPut = this.zzUj.put(key, value);
            if (vPut != null) {
                this.size -= zzc(key, vPut);
            }
        }
        if (vPut != null) {
            entryRemoved(false, key, vPut, value);
        }
        trimToSize(this.zzUk);
        return vPut;
    }

    public final synchronized int size() {
        return this.size;
    }

    protected int sizeOf(K key, V value) {
        return 1;
    }

    public final synchronized String toString() {
        String str;
        synchronized (this) {
            int i = this.zzUo + this.zzUp;
            str = String.format("LruCache[maxSize=%d,hits=%d,misses=%d,hitRate=%d%%]", Integer.valueOf(this.zzUk), Integer.valueOf(this.zzUo), Integer.valueOf(this.zzUp), Integer.valueOf(i != 0 ? (this.zzUo * 100) / i : 0));
        }
        return str;
    }

    public void trimToSize(int maxSize) {
        K key;
        V value;
        while (true) {
            synchronized (this) {
                if (this.size < 0 || (this.zzUj.isEmpty() && this.size != 0)) {
                    break;
                }
                if (this.size <= maxSize || this.zzUj.isEmpty()) {
                    return;
                }
                Map.Entry<K, V> next = this.zzUj.entrySet().iterator().next();
                key = next.getKey();
                value = next.getValue();
                this.zzUj.remove(key);
                this.size -= zzc(key, value);
                this.zzUn++;
            }
            entryRemoved(true, key, value, null);
        }
        throw new IllegalStateException(getClass().getName() + ".sizeOf() is reporting inconsistent results!");
    }
}