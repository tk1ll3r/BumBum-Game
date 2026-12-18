package com.appsflyer;

import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public interface ReferrerListener {
    void onReferrerNotFound();

    void onReferrerReceived(Map<String, String> map);
}