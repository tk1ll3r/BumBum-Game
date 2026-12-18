package com.android.volley.toolbox;

/* JADX INFO: loaded from: classes.dex */
public interface Authenticator {
    String getAuthToken();

    void invalidateAuthToken(String str);
}