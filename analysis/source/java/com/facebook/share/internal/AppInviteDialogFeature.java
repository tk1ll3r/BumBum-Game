package com.facebook.share.internal;

import com.facebook.internal.DialogFeature;
import com.facebook.internal.NativeProtocol;

/* JADX INFO: loaded from: classes.dex */
public enum AppInviteDialogFeature implements DialogFeature {
    APP_INVITES_DIALOG(NativeProtocol.PROTOCOL_VERSION_20140701);

    private int minVersion;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static AppInviteDialogFeature[] valuesCustom() {
        AppInviteDialogFeature[] appInviteDialogFeatureArrValuesCustom = values();
        int length = appInviteDialogFeatureArrValuesCustom.length;
        AppInviteDialogFeature[] appInviteDialogFeatureArr = new AppInviteDialogFeature[length];
        System.arraycopy(appInviteDialogFeatureArrValuesCustom, 0, appInviteDialogFeatureArr, 0, length);
        return appInviteDialogFeatureArr;
    }

    AppInviteDialogFeature(int minVersion) {
        this.minVersion = minVersion;
    }

    @Override // com.facebook.internal.DialogFeature
    public String getAction() {
        return NativeProtocol.ACTION_APPINVITE_DIALOG;
    }

    @Override // com.facebook.internal.DialogFeature
    public int getMinVersion() {
        return this.minVersion;
    }
}