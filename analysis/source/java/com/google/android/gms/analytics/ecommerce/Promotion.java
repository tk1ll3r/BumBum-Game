package com.google.android.gms.analytics.ecommerce;

import com.facebook.share.internal.ShareConstants;
import com.google.android.gms.common.internal.zzv;
import com.google.android.gms.internal.zzki;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public class Promotion {
    public static final String ACTION_CLICK = "click";
    public static final String ACTION_VIEW = "view";
    Map<String, String> zzFn = new HashMap();

    void put(String name, String value) {
        zzv.zzb(name, "Name should be non-null");
        this.zzFn.put(name, value);
    }

    public Promotion setCreative(String value) {
        put("cr", value);
        return this;
    }

    public Promotion setId(String value) {
        put(ShareConstants.WEB_DIALOG_PARAM_ID, value);
        return this;
    }

    public Promotion setName(String value) {
        put("nm", value);
        return this;
    }

    public Promotion setPosition(String value) {
        put("ps", value);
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