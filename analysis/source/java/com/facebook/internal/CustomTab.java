package com.facebook.internal;

import android.app.Activity;
import android.net.Uri;
import android.os.Bundle;

/* JADX INFO: loaded from: classes.dex */
public class CustomTab {
    private Uri uri;

    public CustomTab(String action, Bundle parameters) {
        this.uri = Utility.buildUri(ServerProtocol.getDialogAuthority(), String.valueOf(ServerProtocol.getAPIVersion()) + "/" + ServerProtocol.DIALOG_PATH + action, parameters == null ? new Bundle() : parameters);
    }

    public void openCustomTab(Activity activity, String packageName) {
    }
}