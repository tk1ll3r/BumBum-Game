package com.facebook.login;

import com.facebook.internal.NativeProtocol;

/* JADX INFO: loaded from: classes.dex */
public enum DefaultAudience {
    NONE(null),
    ONLY_ME(NativeProtocol.AUDIENCE_ME),
    FRIENDS(NativeProtocol.AUDIENCE_FRIENDS),
    EVERYONE(NativeProtocol.AUDIENCE_EVERYONE);

    private final String nativeProtocolAudience;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static DefaultAudience[] valuesCustom() {
        DefaultAudience[] defaultAudienceArrValuesCustom = values();
        int length = defaultAudienceArrValuesCustom.length;
        DefaultAudience[] defaultAudienceArr = new DefaultAudience[length];
        System.arraycopy(defaultAudienceArrValuesCustom, 0, defaultAudienceArr, 0, length);
        return defaultAudienceArr;
    }

    DefaultAudience(String protocol) {
        this.nativeProtocolAudience = protocol;
    }

    public String getNativeProtocolAudience() {
        return this.nativeProtocolAudience;
    }
}