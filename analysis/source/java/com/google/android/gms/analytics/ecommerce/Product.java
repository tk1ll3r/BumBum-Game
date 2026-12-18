package com.google.android.gms.analytics.ecommerce;

import com.facebook.share.internal.ShareConstants;
import com.google.android.gms.analytics.zzc;
import com.google.android.gms.common.internal.zzv;
import com.google.android.gms.internal.zzki;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public class Product {
    Map<String, String> zzFn = new HashMap();

    void put(String name, String value) {
        zzv.zzb(name, "Name should be non-null");
        this.zzFn.put(name, value);
    }

    public Product setBrand(String value) {
        put("br", value);
        return this;
    }

    public Product setCategory(String value) {
        put("ca", value);
        return this;
    }

    public Product setCouponCode(String value) {
        put("cc", value);
        return this;
    }

    public Product setCustomDimension(int index, String value) {
        put(zzc.zzP(index), value);
        return this;
    }

    public Product setCustomMetric(int index, int value) {
        put(zzc.zzQ(index), Integer.toString(value));
        return this;
    }

    public Product setId(String value) {
        put(ShareConstants.WEB_DIALOG_PARAM_ID, value);
        return this;
    }

    public Product setName(String value) {
        put("nm", value);
        return this;
    }

    public Product setPosition(int value) {
        put("ps", Integer.toString(value));
        return this;
    }

    public Product setPrice(double value) {
        put("pr", Double.toString(value));
        return this;
    }

    public Product setQuantity(int value) {
        put("qt", Integer.toString(value));
        return this;
    }

    public Product setVariant(String value) {
        put("va", value);
        return this;
    }

    public String toString() {
        return zzki.zzC(this.zzFn);
    }

    public Map<String, String> zzaC(String str) {
        HashMap map = new HashMap();
        for (Map.Entry<String, String> entry : this.zzFn.entrySet()) {
            map.put(str + entry.getKey(), entry.getValue());
        }
        return map;
    }
}